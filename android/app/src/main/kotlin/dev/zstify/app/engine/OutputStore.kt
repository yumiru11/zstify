package dev.zstify.app.engine

import android.content.Context
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.system.ErrnoException
import android.system.Os
import android.system.OsConstants
import androidx.core.content.FileProvider
import java.io.File
import java.io.FileInputStream
import java.io.InputStream

object MimeTypes {
    private val map = mapOf(
        "txt" to "text/plain", "md" to "text/markdown", "json" to "application/json",
        "xml" to "text/xml", "csv" to "text/csv", "log" to "text/plain",
        "html" to "text/html", "htm" to "text/html", "css" to "text/css",
        "js" to "application/javascript", "ts" to "application/typescript",
        "yaml" to "text/yaml", "yml" to "text/yaml", "ini" to "text/plain",
        "conf" to "text/plain", "toml" to "text/plain", "properties" to "text/plain",
        "jpg" to "image/jpeg", "jpeg" to "image/jpeg", "png" to "image/png",
        "webp" to "image/webp", "gif" to "image/gif", "bmp" to "image/bmp",
        "svg" to "image/svg+xml", "pdf" to "application/pdf",
        "zip" to "application/zip", "apk" to "application/vnd.android.package-archive",
        "mp3" to "audio/mpeg", "mp4" to "video/mp4", "m4a" to "audio/mp4",
        "wav" to "audio/wav", "ogg" to "audio/ogg", "flac" to "audio/flac",
        "zst" to "application/zstd", "zstd" to "application/zstd",
    )

    fun fromName(name: String): String {
        val ext = name.substringAfterLast('.', "").lowercase()
        return map[ext] ?: "application/octet-stream"
    }
}

fun openInput(context: Context, uriString: String): InputStream {
    val uri = Uri.parse(uriString)
    return try {
        val direct = DirectPaths.resolve(uri)
        if (direct != null) {
            FileInputStream(File(direct))
        } else {
            context.contentResolver.openInputStream(uri) ?: throw EngineException("无法打开文件")
        }
    } catch (e: EngineException) {
        throw e
    } catch (e: Exception) {
        throw EngineException("无法读取文件：${e.message ?: "权限不足或文件已移动"}")
    }
}

/**
 * Opens a read-only file descriptor for a URI. This is what the native engine
 * consumes directly, avoiding the per-chunk Java stream copies that zstd-jni
 * needed. `file:` URIs are opened through ParcelFileDescriptor; content URIs
 * are delegated to the content provider with truncate mode "r".
 */
fun openInputFd(context: Context, uriString: String): ParcelFileDescriptor {
    val uri = Uri.parse(uriString)
    return try {
        val direct = DirectPaths.resolve(uri)
        if (direct != null) {
            ParcelFileDescriptor.open(File(direct), ParcelFileDescriptor.MODE_READ_ONLY)
        } else {
            context.contentResolver.openFileDescriptor(uri, "r") ?: throw EngineException("无法打开文件")
        }
    } catch (e: EngineException) {
        throw e
    } catch (e: Exception) {
        throw EngineException("无法读取文件：${e.message ?: "权限不足或文件已移动"}")
    }
}

data class FileHandle(
    val name: String,
    val displayPath: String,
    val uriString: String,
    val pfd: ParcelFileDescriptor,
    val file: File?,
    private val delete: () -> Unit,
) {
    val fd: Int get() = pfd.fd

    fun closeQuietly() {
        try {
            pfd.close()
        } catch (_: Exception) {
        }
    }

    fun deleteBestEffort() {
        closeQuietly()
        try {
            delete()
        } catch (_: Exception) {
        }
    }
}

data class DirHandle(
    val name: String,
    val displayPath: String,
    val file: File?,
    val docId: String?,
    val createdByUs: Boolean,
    private val delete: () -> Unit,
) {
    fun deleteBestEffort() {
        try {
            delete()
        } catch (_: Exception) {
        }
    }
}

/**
 * Output handling for both the app's private directory and user selected SAF
 * trees.
 *
 * The SAF path keeps a per-directory cache of child document ids and talks to
 * [DocumentsContract] directly. The previous DocumentFile implementation
 * issued a full children query for every lookup and a metadata query for every
 * child name, which made extracting an archive with many files quadratic in
 * provider round-trips.
 */
class OutputStore(private val context: Context, treeUriString: String?) {
    private val resolver = context.contentResolver
    private val treeUri: Uri? = if (!treeUriString.isNullOrBlank()) Uri.parse(treeUriString) else null
    private val fileTree: Boolean = treeUri?.scheme == "file"
    private val treeDocId: String? = if (treeUri != null && !fileTree) {
        if (!DocumentsContract.isTreeUri(treeUri)) throw EngineException("无法访问所选保存位置")
        try {
            DocumentsContract.getTreeDocumentId(treeUri)
        } catch (e: Exception) {
            throw EngineException("无法访问所选保存位置")
        }
    } else null
    /**
     * Directory backed by plain java.io.File. Either the app's own folder, a
     * folder picked in-app (file:// URI), or a user picked SAF tree that could
     * be resolved to a real path thanks to the All files access permission
     * (avoids a binder round-trip per output file).
     */
    private val rootDir: File? = when {
        treeUri == null -> File(context.getExternalFilesDir(null) ?: context.filesDir, "Zstify").apply { mkdirs() }
        fileTree -> treeUri.path?.let { File(it) }?.takeIf { it.isDirectory && it.canWrite() }
        else -> DirectPaths.resolve(treeUri)?.let { File(it) }?.takeIf { it.isDirectory && it.canWrite() }
    }
    /** True when writes must go through SAF (custom tree that is not directly accessible). */
    private val custom: Boolean = treeUri != null && rootDir == null
    private val rootDocId: String? = if (custom) treeDocId else null
    private val rootDisplayName: String = if (treeUri != null) resolveRootName() else "应用目录/Zstify"

    private data class DocNode(val docId: String, val name: String, val isDir: Boolean)

    private val childCache = HashMap<String, LinkedHashMap<String, DocNode>>()
    /** Maps a desired directory path to the directory actually used, avoiding repeat stats. */
    private val dirCache = HashMap<String, File>()

    init {
        if (custom) {
            // Probe the tree once so missing permissions fail early with a clear message.
            childrenOf(rootDocId!!)
        } else if (treeUri != null && rootDir == null) {
            throw EngineException("无法写入所选保存位置，请重新选择文件夹")
        }
        rootDir?.let { dirCache[it.absolutePath] = it }
    }

    private fun resolveRootName(): String {
        if (fileTree) return rootDir?.name?.ifBlank { "自定义文件夹" } ?: "自定义文件夹"
        return try {
            val uri = DocumentsContract.buildDocumentUriUsingTree(treeUri!!, treeDocId!!)
            resolver.query(uri, arrayOf(Document.COLUMN_DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst() && !c.isNull(0)) c.getString(0) else null
            }?.takeIf { it.isNotBlank() } ?: "自定义文件夹"
        } catch (_: Exception) {
            "自定义文件夹"
        }
    }

    private fun docUri(docId: String): Uri = DocumentsContract.buildDocumentUriUsingTree(treeUri!!, docId)

    private fun childrenOf(parentDocId: String): LinkedHashMap<String, DocNode> {
        return childCache.getOrPut(parentDocId) {
            val map = LinkedHashMap<String, DocNode>()
            val uri = DocumentsContract.buildChildDocumentsUriUsingTree(treeUri!!, parentDocId)
            val projection = arrayOf(
                Document.COLUMN_DOCUMENT_ID,
                Document.COLUMN_DISPLAY_NAME,
                Document.COLUMN_MIME_TYPE,
            )
            try {
                val cursor = resolver.query(uri, projection, null, null, null)
                    ?: throw EngineException("读取输出文件夹失败：权限不足")
                cursor.use { c ->
                    val idIdx = c.getColumnIndex(Document.COLUMN_DOCUMENT_ID)
                    val nameIdx = c.getColumnIndex(Document.COLUMN_DISPLAY_NAME)
                    val mimeIdx = c.getColumnIndex(Document.COLUMN_MIME_TYPE)
                    while (c.moveToNext()) {
                        if (idIdx < 0) continue
                        val id = c.getString(idIdx) ?: continue
                        val name = if (nameIdx >= 0 && !c.isNull(nameIdx)) {
                            c.getString(nameIdx)
                        } else {
                            id.substringAfterLast('/').substringAfterLast(':')
                        }
                        val isDir = mimeIdx >= 0 && !c.isNull(mimeIdx) && c.getString(mimeIdx) == Document.MIME_TYPE_DIR
                        map[name] = DocNode(id, name, isDir)
                    }
                }
            } catch (e: EngineException) {
                throw e
            } catch (e: Exception) {
                throw EngineException("读取输出文件夹失败：${e.message ?: "权限不足"}")
            }
            map
        }
    }

    private fun createDoc(parentDocId: String, name: String, isDir: Boolean): DocNode {
        val mime = if (isDir) Document.MIME_TYPE_DIR else MimeTypes.fromName(name)
        val created = try {
            DocumentsContract.createDocument(resolver, docUri(parentDocId), mime, name)
        } catch (e: Exception) {
            throw EngineException("无法创建${if (isDir) "目录" else "文件"}：$name（${e.message ?: "权限不足"}）")
        } ?: throw EngineException("无法创建${if (isDir) "目录" else "文件"}：$name")
        val id = try {
            DocumentsContract.getDocumentId(created)
        } catch (e: Exception) {
            throw EngineException("无法创建${if (isDir) "目录" else "文件"}：$name")
        }
        val node = DocNode(id, name, isDir)
        childrenOf(parentDocId)[name] = node
        return node
    }

    private fun deleteDoc(node: DocNode) {
        try {
            DocumentsContract.deleteDocument(resolver, docUri(node.docId))
        } catch (_: Exception) {
        }
    }

    private fun openDocOutput(docId: String): ParcelFileDescriptor {
        val uri = docUri(docId)
        var last: Exception? = null
        for (mode in arrayOf("wt", "w")) {
            try {
                val pfd = resolver.openFileDescriptor(uri, mode)
                if (pfd != null) return pfd
            } catch (e: Exception) {
                last = e
            }
        }
        throw EngineException("无法写入文件：${last?.message ?: "权限不足"}")
    }

    private fun openFileOutput(file: File): ParcelFileDescriptor {
        return try {
            ParcelFileDescriptor.open(
                file,
                ParcelFileDescriptor.MODE_WRITE_ONLY or ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_TRUNCATE,
            )
        } catch (e: Exception) {
            throw EngineException("无法写入文件：${e.message ?: "存储空间不足或权限不足"}")
        }
    }

    private fun uniqueCandidate(base: String, index: Int): String {
        val dot = base.lastIndexOf('.')
        return if (dot > 0) "${base.substring(0, dot)} ($index)${base.substring(dot)}" else "$base ($index)"
    }

    /** Opens a brand-new file with O_CREAT|O_EXCL; returns null when the path already exists. */
    private fun wrapOsFd(fd: java.io.FileDescriptor): ParcelFileDescriptor {
        return try {
            ParcelFileDescriptor.dup(fd)
        } finally {
            try {
                Os.close(fd)
            } catch (_: Exception) {
            }
        }
    }

    private fun tryOpenExclusive(file: File): ParcelFileDescriptor? {
        return try {
            val fd = Os.open(
                file.absolutePath,
                OsConstants.O_WRONLY or OsConstants.O_CREAT or OsConstants.O_EXCL,
                438,
            )
            wrapOsFd(fd)
        } catch (e: ErrnoException) {
            if (e.errno == OsConstants.EEXIST) null
            else throw EngineException("无法写入文件：${e.message ?: "存储空间不足或权限不足"}")
        }
    }

    private fun openTruncate(file: File): ParcelFileDescriptor? {
        return try {
            val fd = Os.open(
                file.absolutePath,
                OsConstants.O_WRONLY or OsConstants.O_CREAT or OsConstants.O_TRUNC,
                438,
            )
            wrapOsFd(fd)
        } catch (e: ErrnoException) {
            if (e.errno == OsConstants.EISDIR || e.errno == OsConstants.EEXIST) null
            else throw EngineException("无法写入文件：${e.message ?: "存储空间不足或权限不足"}")
        }
    }

    private data class DirectFile(val file: File, val pfd: ParcelFileDescriptor)

    /**
     * Creates a file in a real directory with the requested conflict policy.
     * Uses O_EXCL / O_TRUNC directly so the common path costs a single open()
     * syscall instead of stat + open; on Android's FUSE layer for shared
     * storage every avoided metadata syscall matters when extracting thousands
     * of files.
     */
    private fun createDirectFile(parent: File, fileName: String, policy: String): DirectFile? {
        when (policy) {
            "skip" -> {
                val target = File(parent, fileName)
                if (target.exists()) return null
                val pfd = tryOpenExclusive(target) ?: return null
                return DirectFile(target, pfd)
            }
            "overwrite" -> {
                val target = File(parent, fileName)
                val pfd = openTruncate(target)
                if (pfd != null) return DirectFile(target, pfd)
                var i = 1
                while (true) {
                    val f = File(parent, uniqueCandidate(fileName, i))
                    val p = tryOpenExclusive(f)
                    if (p != null) return DirectFile(f, p)
                    i++
                }
            }
            else -> {
                var i = 0
                while (true) {
                    val name = if (i == 0) fileName else uniqueCandidate(fileName, i)
                    val f = File(parent, name)
                    val p = tryOpenExclusive(f)
                    if (p != null) return DirectFile(f, p)
                    i++
                    if (i > 100000) throw EngineException("无法创建文件：$fileName")
                }
            }
        }
    }

    /** Ensures a directory chain exists using a cache so repeat files cost zero syscalls. */
    private fun ensureDirectDirChain(root: File, dirs: List<String>, policy: String): File {
        var parent = root
        for (raw in dirs) {
            val d = sanitizeFileName(raw)
            val child = File(parent, d)
            val key = child.absolutePath
            val cached = dirCache[key]
            if (cached != null) {
                parent = cached
                continue
            }
            var target = child
            if (target.exists()) {
                if (target.isDirectory) {
                    dirCache[key] = target
                    parent = target
                    continue
                }
                if (policy == "overwrite") {
                    target.delete()
                } else {
                    val alt = uniqueName(d, true) { File(parent, it).exists() }
                    target = File(parent, alt)
                }
            }
            if (!target.exists() && !target.mkdirs() && !target.isDirectory) {
                throw EngineException("无法创建目录：${target.name}")
            }
            dirCache[key] = target
            parent = target
        }
        return parent
    }

    private fun fileProviderUri(file: File): String {
        return try {
            FileProvider.getUriForFile(context, "${context.packageName}.fileprovider", file).toString()
        } catch (_: Exception) {
            Uri.fromFile(file).toString()
        }
    }

    /**
     * Content URI for a file written directly under a user picked tree: build the
     * tree-scoped document URI from its relative path so other apps can read it
     * (a file:// URI would be rejected on Android 7+).
     */
    private fun fileUri(file: File): String {
        val root = rootDir
        val tree = treeUri
        val treeId = treeDocId
        if (root != null && tree != null && treeId != null && !fileTree) {
            try {
                val rel = file.absolutePath.removePrefix(root.absolutePath).trimStart('/')
                val docId = when {
                    rel.isEmpty() -> treeId
                    treeId.endsWith(":") -> treeId + rel
                    else -> "$treeId/$rel"
                }
                return DocumentsContract.buildDocumentUriUsingTree(tree, docId).toString()
            } catch (_: Exception) {
            }
        }
        return fileProviderUri(file)
    }

    private fun display(rel: String): String = if (rel.isEmpty()) rootDisplayName else "$rootDisplayName/$rel"

    private fun uniqueName(baseName: String, isDirectory: Boolean, exists: (String) -> Boolean): String {
        if (!exists(baseName)) return baseName
        val dot = if (isDirectory) -1 else baseName.lastIndexOf('.')
        val stem = if (dot > 0) baseName.substring(0, dot) else baseName
        val ext = if (dot > 0) baseName.substring(dot) else ""
        var i = 1
        while (true) {
            val candidate = "$stem ($i)$ext"
            if (!exists(candidate)) return candidate
            i++
        }
    }

    /** Creates a brand-new, uniquely named file directly in the output root. */
    fun createUniqueFile(fileName: String): FileHandle {
        val safe = sanitizeFileName(fileName)
        if (custom) {
            val root = rootDocId!!
            val names = childrenOf(root)
            val unique = uniqueName(safe, false) { names.containsKey(it) }
            val node = createDoc(root, unique, false)
            val pfd = openDocOutput(node.docId)
            return FileHandle(
                name = node.name,
                displayPath = display(node.name),
                uriString = docUri(node.docId).toString(),
                pfd = pfd,
                file = null,
                delete = { deleteDoc(node) },
            )
        } else {
            val root = rootDir!!
            val created = createDirectFile(root, safe, "rename")
                ?: throw EngineException("无法创建文件：$safe")
            val file = created.file
            return FileHandle(
                name = file.name,
                displayPath = display(file.name),
                uriString = fileUri(file),
                pfd = created.pfd,
                file = file,
                delete = { file.delete() },
            )
        }
    }

    /**
     * Creates or reuses a top-level directory for an extracted archive according to [policy].
     * Returns null when the archive should be skipped.
     */
    fun prepareRootDir(baseName: String, policy: String): DirHandle? {
        val safe = sanitizeFileName(baseName).ifBlank { "archive" }
        if (custom) {
            val root = rootDocId!!
            val names = childrenOf(root)
            val existing = names[safe]
            var name = safe
            var node: DocNode?
            var created = true
            if (existing != null) {
                when (policy) {
                    "skip" -> return null
                    "overwrite" -> {
                        if (existing.isDir) {
                            node = existing
                            created = false
                        } else {
                            deleteDoc(existing)
                            names.remove(safe)
                            name = uniqueName(safe, true) { names.containsKey(it) }
                            node = createDoc(root, name, true)
                        }
                    }
                    else -> {
                        name = uniqueName(safe, true) { names.containsKey(it) }
                        node = createDoc(root, name, true)
                    }
                }
            } else {
                node = createDoc(root, safe, true)
            }
            return DirHandle(
                name = node.name,
                displayPath = display(node.name),
                file = null,
                docId = node.docId,
                createdByUs = created,
                delete = { deleteDoc(node) },
            )
        } else {
            val root = rootDir!!
            val target = File(root, safe)
            var name = safe
            var created = true
            if (target.exists()) {
                when (policy) {
                    "skip" -> return null
                    "overwrite" -> {
                        if (target.isDirectory) {
                            created = false
                        } else {
                            target.delete()
                            name = uniqueName(safe, true) { File(root, it).exists() }
                        }
                    }
                    else -> {
                        name = uniqueName(safe, true) { File(root, it).exists() }
                    }
                }
            }
            val dir = File(root, name)
            if (!dir.exists() && !dir.mkdirs()) throw EngineException("无法创建目录：$name")
            dirCache[dir.absolutePath] = dir
            return DirHandle(
                name = name,
                displayPath = display(name),
                file = dir,
                docId = null,
                createdByUs = created,
                delete = { if (dir.exists()) dir.deleteRecursively() },
            )
        }
    }

    /**
     * Creates a file directly in the output root (used for plain .zst decompression).
     * Returns null when the file should be skipped.
     */
    fun prepareRootFile(fileName: String, policy: String): FileHandle? {
        val safe = sanitizeFileName(fileName)
        if (custom) {
            val root = rootDocId!!
            val names = childrenOf(root)
            val existing = names[safe]
            var name = safe
            var node: DocNode?
            if (existing != null) {
                when (policy) {
                    "skip" -> return null
                    "overwrite" -> {
                        if (existing.isDir) {
                            name = uniqueName(safe, false) { names.containsKey(it) }
                            node = createDoc(root, name, false)
                        } else {
                            node = existing
                        }
                    }
                    else -> {
                        name = uniqueName(safe, false) { names.containsKey(it) }
                        node = createDoc(root, name, false)
                    }
                }
            } else {
                node = createDoc(root, safe, false)
            }
            val pfd = openDocOutput(node.docId)
            return FileHandle(
                name = node.name,
                displayPath = display(node.name),
                uriString = docUri(node.docId).toString(),
                pfd = pfd,
                file = null,
                delete = { deleteDoc(node) },
            )
        } else {
            val root = rootDir!!
            val created = createDirectFile(root, safe, policy) ?: return null
            val file = created.file
            return FileHandle(
                name = file.name,
                displayPath = display(file.name),
                uriString = fileUri(file),
                pfd = created.pfd,
                file = file,
                delete = { file.delete() },
            )
        }
    }

    /** Resolves (and creates as needed) a directory path below the root. */
    private fun resolveDirPath(rootDocId: String, dirs: List<String>, policy: String): String {
        var parent = rootDocId
        for (raw in dirs) {
            val d = sanitizeFileName(raw)
            val names = childrenOf(parent)
            var node = names[d]
            if (node == null) {
                node = createDoc(parent, d, true)
            } else if (!node.isDir) {
                if (policy == "overwrite") {
                    deleteDoc(node)
                    names.remove(d)
                    node = createDoc(parent, d, true)
                } else {
                    val alt = uniqueName(d, true) { names.containsKey(it) }
                    node = createDoc(parent, alt, true)
                }
            }
            parent = node.docId
        }
        return parent
    }

    /** Creates every directory in [segments] below [root] (used for explicit tar directory entries). */
    fun ensureDirsInDir(root: DirHandle, segments: List<String>, policy: String) {
        if (segments.isEmpty()) return
        if (custom) {
            resolveDirPath(root.docId!!, segments, policy)
        } else {
            ensureDirectDirChain(root.file!!, segments, policy)
        }
    }

    /**
     * Creates a file at [segments] (relative path) inside [root], creating parent directories.
     * Returns null when skipped due to conflict policy.
     */
    fun prepareFileInDir(root: DirHandle, segments: List<String>, policy: String): FileHandle? {
        if (segments.isEmpty()) return null
        val fileName = sanitizeFileName(segments.last())
        val dirs = segments.dropLast(1).map { sanitizeFileName(it) }
        if (custom) {
            val parentDocId = resolveDirPath(root.docId!!, dirs, policy)
            val names = childrenOf(parentDocId)
            val existing = names[fileName]
            var name = fileName
            var node: DocNode?
            if (existing != null) {
                when (policy) {
                    "skip" -> return null
                    "overwrite" -> {
                        if (existing.isDir) {
                            name = uniqueName(fileName, false) { names.containsKey(it) }
                            node = createDoc(parentDocId, name, false)
                        } else {
                            node = existing
                        }
                    }
                    else -> {
                        name = uniqueName(fileName, false) { names.containsKey(it) }
                        node = createDoc(parentDocId, name, false)
                    }
                }
            } else {
                node = createDoc(parentDocId, fileName, false)
            }
            val pfd = openDocOutput(node.docId)
            return FileHandle(
                name = node.name,
                displayPath = display(relativeDisplay(root.name, dirs, node.name)),
                uriString = docUri(node.docId).toString(),
                pfd = pfd,
                file = null,
                delete = { deleteDoc(node) },
            )
        } else {
            val parent = ensureDirectDirChain(root.file!!, dirs, policy)
            val created = createDirectFile(parent, fileName, policy) ?: return null
            val file = created.file
            val rel = (dirs + file.name).joinToString("/")
            return FileHandle(
                name = file.name,
                displayPath = display("${root.name}/$rel"),
                uriString = fileUri(file),
                pfd = created.pfd,
                file = file,
                delete = { file.delete() },
            )
        }
    }

    private fun relativeDisplay(rootName: String, dirs: List<String>, fileName: String): String {
        return (listOf(rootName) + dirs + fileName).joinToString("/")
    }

    companion object {
        fun sanitizeFileName(name: String): String {
            var s = name.replace('/', '_').replace('\\', '_').replace('\u0000', '_').trim()
            if (s == "." || s == "..") s = "_"
            if (s.length > 180) {
                val dot = s.lastIndexOf('.')
                s = if (dot > 0 && s.length - dot <= 16) {
                    s.substring(0, 180 - (s.length - dot)) + s.substring(dot)
                } else {
                    s.substring(0, 180)
                }
            }
            return s.ifBlank { "unnamed" }
        }
    }
}
