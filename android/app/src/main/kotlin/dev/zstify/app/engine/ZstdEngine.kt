package dev.zstify.app.engine

import android.content.Context
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.provider.OpenableColumns
import androidx.documentfile.provider.DocumentFile
import com.github.luben.zstd.Zstd
import com.github.luben.zstd.ZstdInputStreamNoFinalizer
import com.github.luben.zstd.util.ZstdVersion
import java.io.ByteArrayOutputStream
import java.io.EOFException
import java.io.FilterInputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.nio.ByteBuffer
import java.nio.charset.Charset
import java.nio.charset.CodingErrorAction
import java.nio.charset.StandardCharsets
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

private data class FileMeta(val name: String, val size: Long, val mtime: Long, val isDirectory: Boolean)

private data class InputEntry(
    val path: String,
    val uriString: String,
    val isDir: Boolean,
    val size: Long,
    val mtime: Long,
)

private data class ChildMeta(
    val docId: String,
    val name: String,
    val isDir: Boolean,
    val size: Long,
    val mtime: Long,
)

private data class ExtractMeta(
    val uri: String,
    val name: String,
    val compressed: Long,
    val expected: Long,
    val contentKnown: Boolean,
)

private data class InputScan(
    val entries: List<InputEntry>,
    val totalBytes: Long,
    val fileCount: Int,
    val dirCount: Int,
    val inputCount: Int,
    val hasDirectory: Boolean,
    val inputNames: List<String>,
)

private class ProgressInputStream(
    input: InputStream,
    private val task: TaskContext,
    private val outputCount: () -> Long,
) : FilterInputStream(input) {
    override fun read(): Int {
        task.checkCancelled()
        val b = super.read()
        if (b >= 0) {
            task.addProcessed(1)
            task.setOutputBytes(outputCount())
        }
        return b
    }

    override fun read(b: ByteArray, off: Int, len: Int): Int {
        task.checkCancelled()
        val n = super.read(b, off, len)
        if (n > 0) {
            task.addProcessed(n.toLong())
            task.setOutputBytes(outputCount())
        }
        return n
    }
}

private class CountingInputStream(
    input: InputStream,
    private val task: TaskContext,
    private val label: String,
) : FilterInputStream(input) {
    override fun read(): Int {
        val b = super.read()
        if (b >= 0) task.addProcessed(1, label)
        return b
    }

    override fun read(b: ByteArray, off: Int, len: Int): Int {
        val n = super.read(b, off, len)
        if (n > 0) task.addProcessed(n.toLong(), label)
        return n
    }
}

/**
 * Polls a native engine's atomic progress counters from a background thread and
 * feeds them into [TaskContext]. The native compress/decompress calls block the
 * calling thread, so progress must be read concurrently; polling at ~60ms keeps
 * the UI smooth without the per-chunk JNI callbacks zstd-jni required.
 */
private class EngineBox { @Volatile var v: Long = 0L }

private class NativeProgressPoller(
    private val task: TaskContext,
    private val read: (LongArray) -> Unit,
    private val cancel: () -> Unit,
    private val isDone: () -> Boolean,
) {
    private val vals = LongArray(2)
    @Volatile private var stopped = false
    /** Bytes already completed by prior stages (multi-archive extraction). */
    @Volatile var progressOffset: Long = 0L
    /** When true report uncompressed output bytes instead of compressed input bytes. */
    @Volatile var useOutputBytes: Boolean = false
    private val thread = Thread({
        while (!stopped && !isDone()) {
            if (task.cancelled.get()) {
                try { cancel() } catch (_: Throwable) {}
            }
            try {
                read(vals)
                val processed = if (useOutputBytes) vals[1] else vals[0]
                task.updateNative(progressOffset + processed, vals[1])
            } catch (_: Throwable) {}
            try { Thread.sleep(60) } catch (_: InterruptedException) { break }
        }
    }, "zstify-progress").apply { isDaemon = true }

    fun start() { thread.start() }

    fun stop() {
        stopped = true
        thread.interrupt()
        // Join without a timeout: the native progress read only touches atomics
        // and returns immediately, and the caller destroys the native handle
        // right after stop(). Returning early here would let the poller read a
        // freed handle (use-after-free in native code).
        try { thread.join() } catch (_: Throwable) {}
    }
}

class ZstdEngine(private val context: Context) {

    fun zstdVersion(): String {
        return try {
            ZstdVersion.VERSION
        } catch (_: Throwable) {
            "1.6.0-2"
        }
    }

    // ---------------------------------------------------------------------
    // URI metadata / scanning
    // ---------------------------------------------------------------------

    private fun queryFileMeta(uri: Uri): FileMeta {
        val direct = DirectPaths.resolve(uri)
        if (direct != null) {
            val f = java.io.File(direct)
            if (f.exists()) {
                return FileMeta(f.name.ifBlank { "file" }, if (f.isDirectory) 0L else f.length(), f.lastModified(), f.isDirectory)
            }
        }
        var name: String? = null
        var size = -1L
        var mtime = 0L
        fun readMeta(projection: Array<String>) {
            context.contentResolver.query(uri, projection, null, null, null)?.use { c ->
                if (c.moveToFirst()) {
                    val nameIdx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    val sizeIdx = c.getColumnIndex(OpenableColumns.SIZE)
                    val mtimeIdx = c.getColumnIndex(android.provider.DocumentsContract.Document.COLUMN_LAST_MODIFIED)
                    if (nameIdx >= 0 && !c.isNull(nameIdx)) name = c.getString(nameIdx)
                    if (sizeIdx >= 0 && !c.isNull(sizeIdx)) size = c.getLong(sizeIdx)
                    if (mtimeIdx >= 0 && !c.isNull(mtimeIdx)) mtime = c.getLong(mtimeIdx)
                }
            }
        }
        try {
            readMeta(
                arrayOf(
                    OpenableColumns.DISPLAY_NAME,
                    OpenableColumns.SIZE,
                    android.provider.DocumentsContract.Document.COLUMN_LAST_MODIFIED,
                ),
            )
        } catch (_: Exception) {
            try {
                readMeta(arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE))
            } catch (_: Exception) {
            }
        }
        val fallbackName = uri.lastPathSegment?.substringAfterLast('/')?.substringAfterLast(':') ?: "file"
        return FileMeta(name?.takeIf { it.isNotBlank() } ?: fallbackName, size.coerceAtLeast(0), mtime, false)
    }

    fun describeUri(uriString: String): Map<String, Any?> {
        val uri = Uri.parse(uriString)
        if (DirectPaths.isDirectoryTreeUri(uri)) {
            val direct = DirectPaths.resolve(uri)?.let { java.io.File(it) }?.takeIf { it.isDirectory }
            if (direct != null) {
                return mapOf(
                    "uri" to uriString,
                    "name" to direct.name.ifBlank { "文件夹" },
                    "size" to 0L,
                    "mtime" to direct.lastModified(),
                    "isDirectory" to true,
                    "mime" to "vnd.android.document/directory",
                )
            }
            val doc = DocumentFile.fromTreeUri(context, uri)
            return mapOf(
                "uri" to uriString,
                "name" to (doc?.name ?: "文件夹"),
                "size" to 0L,
                "mtime" to (doc?.lastModified() ?: 0L),
                "isDirectory" to true,
                "mime" to "vnd.android.document/directory",
            )
        }
        val meta = queryFileMeta(uri)
        val mime = try {
            context.contentResolver.getType(uri) ?: MimeTypes.fromName(meta.name)
        } catch (_: Exception) {
            MimeTypes.fromName(meta.name)
        }
        return mapOf(
            "uri" to uriString,
            "name" to meta.name,
            "size" to meta.size,
            "mtime" to meta.mtime,
            "isDirectory" to meta.isDirectory,
            "mime" to mime,
        )
    }

    private fun collectInputs(
        inputUris: List<String>,
        includeHidden: Boolean,
        onScan: ((Int) -> Unit)? = null,
        checkCancelled: (() -> Unit)? = null,
    ): InputScan {
        if (inputUris.isEmpty()) throw EngineException("还没有选择任何文件")
        val entries = ArrayList<InputEntry>()
        var totalBytes = 0L
        var fileCount = 0
        var dirCount = 0
        var hasDirectory = false
        val inputNames = ArrayList<String>()
        val singleDirectory = inputUris.size == 1 && run {
            val u = Uri.parse(inputUris[0])
            DirectPaths.isDirectoryTreeUri(u) ||
                (DirectPaths.resolve(u)?.let { java.io.File(it).isDirectory } == true)
        }

        if (singleDirectory) {
            val uri = Uri.parse(inputUris[0])
            val directRoot = DirectPaths.resolve(uri)?.let { java.io.File(it) }?.takeIf { it.isDirectory }
            if (directRoot != null) {
                inputNames.add(directRoot.name.ifBlank { "文件夹" })
                hasDirectory = true
                walkDirectTree(directRoot, "", includeHidden, entries, { dirCount++ }, onScan, checkCancelled)
                fileCount = entries.size - dirCount
                if (entries.isEmpty()) {
                    entries.add(InputEntry("", Uri.fromFile(directRoot).toString(), true, 0, directRoot.lastModified()))
                    dirCount = 1
                    fileCount = 0
                }
                totalBytes = entries.filter { !it.isDir }.sumOf { it.size }
                return InputScan(entries, totalBytes, fileCount, dirCount, 1, true, inputNames)
            }
            if (!DirectPaths.isDirectoryTreeUri(uri)) throw EngineException("所选项目不是有效的文件夹")
            val root = DocumentFile.fromTreeUri(context, uri) ?: throw EngineException("无法访问所选文件夹，请重新选择")
            if (!root.exists() || !root.isDirectory) throw EngineException("所选项目不是有效的文件夹")
            val rootName = root.name?.takeIf { it.isNotBlank() } ?: "文件夹"
            inputNames.add(rootName)
            hasDirectory = true
            walkTreeUri(uri, "", includeHidden, entries, { dirCount++ }, onScan, checkCancelled)
            fileCount = entries.size - dirCount
            if (entries.isEmpty()) {
                entries.add(InputEntry("", root.uri.toString(), true, 0, root.lastModified()))
                dirCount = 1
                fileCount = 0
            }
            totalBytes = entries.filter { !it.isDir }.sumOf { it.size }
            return InputScan(entries, totalBytes, fileCount, dirCount, 1, true, inputNames)
        }

        val usedTopNames = HashSet<String>()
        for (uriString in inputUris) {
            val uri = Uri.parse(uriString)
            val directDir = DirectPaths.resolve(uri)?.let { java.io.File(it) }?.takeIf { it.isDirectory }
            if (DirectPaths.isDirectoryTreeUri(uri)) {
                val directRoot = directDir
                if (directRoot != null) {
                    hasDirectory = true
                    val topName = uniqueTopName(directRoot.name.ifBlank { "文件夹" }, usedTopNames)
                    inputNames.add(topName)
                    entries.add(InputEntry(topName, Uri.fromFile(directRoot).toString(), true, 0, directRoot.lastModified()))
                    dirCount++
                    walkDirectTree(directRoot, topName, includeHidden, entries, { dirCount++ }, onScan, checkCancelled)
                    continue
                }
                val root = DocumentFile.fromTreeUri(context, uri) ?: throw EngineException("无法访问所选文件夹，请重新选择")
                if (!root.exists() || !root.isDirectory) throw EngineException("所选项目不是有效的文件夹")
                hasDirectory = true
                val rawName = root.name?.takeIf { it.isNotBlank() } ?: "文件夹"
                val topName = uniqueTopName(rawName, usedTopNames)
                inputNames.add(topName)
                entries.add(InputEntry(topName, root.uri.toString(), true, 0, root.lastModified()))
                dirCount++
                walkTreeUri(uri, topName, includeHidden, entries, { dirCount++ }, onScan, checkCancelled)
            } else if (directDir != null) {
                // Directory picked through the in-app browser (file:// URI).
                hasDirectory = true
                val topName = uniqueTopName(directDir.name.ifBlank { "文件夹" }, usedTopNames)
                inputNames.add(topName)
                entries.add(InputEntry(topName, Uri.fromFile(directDir).toString(), true, 0, directDir.lastModified()))
                dirCount++
                walkDirectTree(directDir, topName, includeHidden, entries, { dirCount++ }, onScan, checkCancelled)
            } else {
                val meta = queryFileMeta(uri)
                val topName = uniqueTopName(meta.name, usedTopNames)
                inputNames.add(topName)
                entries.add(InputEntry(topName, uriString, false, meta.size, meta.mtime))
                fileCount++
                totalBytes += meta.size
            }
        }
        fileCount = entries.count { !it.isDir }
        dirCount = entries.count { it.isDir }
        totalBytes = entries.filter { !it.isDir }.sumOf { it.size }
        return InputScan(entries, totalBytes, fileCount, dirCount, inputUris.size, hasDirectory, inputNames)
    }

    /**
     * Walks a real directory with java.io.File. This is the fast path used when
     * the tree URI can be resolved to a filesystem path (All files access):
     * no binder round-trips per directory or per file.
     */
    private fun walkDirectTree(
        root: java.io.File,
        prefix: String,
        includeHidden: Boolean,
        out: MutableList<InputEntry>,
        onDir: () -> Unit,
        onScan: ((Int) -> Unit)?,
        checkCancelled: (() -> Unit)?,
    ) {
        val children = root.listFiles() ?: return
        children.sortWith(compareBy<java.io.File> { if (it.isDirectory) 0 else 1 }.thenBy { it.name })
        for (child in children) {
            checkCancelled?.invoke()
            if (!includeHidden && child.name.startsWith(".")) continue
            val path = if (prefix.isEmpty()) child.name else "$prefix/${child.name}"
            val uri = Uri.fromFile(child).toString()
            if (child.isDirectory) {
                onDir()
                out.add(InputEntry(path, uri, true, 0, child.lastModified()))
                walkDirectTree(child, path, includeHidden, out, onDir, onScan, checkCancelled)
            } else {
                out.add(InputEntry(path, uri, false, child.length(), child.lastModified()))
                onScan?.invoke(out.size)
            }
        }
    }

    /**
     * Walks a document tree with one ContentResolver query per directory.
     * DocumentFile.length()/lastModified() issue a separate query per entry,
     * which makes large folders extremely slow.
     */
    private fun walkTreeUri(
        treeUri: Uri,
        prefix: String,
        includeHidden: Boolean,
        out: MutableList<InputEntry>,
        onDir: () -> Unit,
        onScan: ((Int) -> Unit)?,
        checkCancelled: (() -> Unit)?,
    ) {
        val rootDocId = try {
            DocumentsContract.getTreeDocumentId(treeUri)
        } catch (_: Exception) {
            null
        } ?: throw EngineException("无法访问所选文件夹，请重新选择")
        walkTree(treeUri, rootDocId, prefix, includeHidden, out, onDir, onScan, checkCancelled)
    }

    private fun walkTree(
        treeUri: Uri,
        parentDocId: String,
        prefix: String,
        includeHidden: Boolean,
        out: MutableList<InputEntry>,
        onDir: () -> Unit,
        onScan: ((Int) -> Unit)?,
        checkCancelled: (() -> Unit)?,
    ) {
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, parentDocId)
        val projection = arrayOf(
            Document.COLUMN_DOCUMENT_ID,
            Document.COLUMN_DISPLAY_NAME,
            Document.COLUMN_MIME_TYPE,
            Document.COLUMN_SIZE,
            Document.COLUMN_LAST_MODIFIED,
        )
        val children = ArrayList<ChildMeta>()
        try {
            context.contentResolver.query(childrenUri, projection, null, null, null)?.use { c ->
                val idIdx = c.getColumnIndex(Document.COLUMN_DOCUMENT_ID)
                val nameIdx = c.getColumnIndex(Document.COLUMN_DISPLAY_NAME)
                val mimeIdx = c.getColumnIndex(Document.COLUMN_MIME_TYPE)
                val sizeIdx = c.getColumnIndex(Document.COLUMN_SIZE)
                val mtimeIdx = c.getColumnIndex(Document.COLUMN_LAST_MODIFIED)
                while (c.moveToNext()) {
                    if (idIdx < 0) continue
                    val docId = c.getString(idIdx) ?: continue
                    val name = if (nameIdx >= 0 && !c.isNull(nameIdx)) {
                        c.getString(nameIdx)
                    } else {
                        docId.substringAfterLast('/').substringAfterLast(':')
                    }
                    val mime = if (mimeIdx >= 0 && !c.isNull(mimeIdx)) c.getString(mimeIdx) else null
                    val isDir = mime == Document.MIME_TYPE_DIR
                    val size = if (!isDir && sizeIdx >= 0 && !c.isNull(sizeIdx)) c.getLong(sizeIdx) else 0L
                    val mtime = if (mtimeIdx >= 0 && !c.isNull(mtimeIdx)) c.getLong(mtimeIdx) else 0L
                    children.add(ChildMeta(docId, name, isDir, size, mtime))
                }
            } ?: throw EngineException("读取文件夹失败：权限不足")
        } catch (e: EngineException) {
            throw e
        } catch (e: Exception) {
            throw EngineException("读取文件夹失败：${e.message ?: "权限不足"}")
        }
        children.sortWith(compareBy<ChildMeta> { if (it.isDir) 0 else 1 }.thenBy { it.name })
        for (child in children) {
            checkCancelled?.invoke()
            if (!includeHidden && child.name.startsWith(".")) continue
            val path = if (prefix.isEmpty()) child.name else "$prefix/${child.name}"
            val childUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, child.docId).toString()
            if (child.isDir) {
                onDir()
                out.add(InputEntry(path, childUri, true, 0, child.mtime))
                walkTree(treeUri, child.docId, path, includeHidden, out, onDir, onScan, checkCancelled)
            } else {
                out.add(InputEntry(path, childUri, false, child.size.coerceAtLeast(0), child.mtime))
                onScan?.invoke(out.size)
            }
        }
    }

    private fun uniqueTopName(name: String, used: MutableSet<String>): String {
        if (used.add(name)) return name
        val dot = name.lastIndexOf('.')
        val stem = if (dot > 0) name.substring(0, dot) else name
        val ext = if (dot > 0) name.substring(dot) else ""
        var i = 1
        while (true) {
            val candidate = "$stem ($i)$ext"
            if (used.add(candidate)) return candidate
            i++
        }
    }

    private fun defaultOutputName(scan: InputScan, tarMode: Boolean): String {
        val stamp = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(Date())
        if (!tarMode) {
            val n = scan.inputNames.firstOrNull() ?: "file"
            return "$n.zst"
        }
        if (scan.inputCount == 1 && scan.hasDirectory) {
            val n = scan.inputNames.firstOrNull() ?: "archive"
            return "$n.tar.zst"
        }
        return "Zstify_$stamp.tar.zst"
    }

    private fun stripArchiveExtension(name: String): String {
        val lower = name.lowercase(Locale.US)
        for (suffix in listOf(".tar.zst", ".tzst", ".tar.zstd")) {
            if (lower.endsWith(suffix) && name.length > suffix.length) return name.substring(0, name.length - suffix.length)
        }
        return name
    }

    private fun stripZstExtension(name: String): String? {
        val lower = name.lowercase(Locale.US)
        for (suffix in listOf(".zst", ".zstd")) {
            if (lower.endsWith(suffix) && name.length > suffix.length) return name.substring(0, name.length - suffix.length)
        }
        return null
    }

    private fun normalizeOutputName(base: String, tarMode: Boolean): String {
        var name = OutputStore.sanitizeFileName(base)
        val lower = name.lowercase(Locale.US)
        if (tarMode) {
            if (lower.endsWith(".tar.zst") || lower.endsWith(".tzst")) return name
            if (lower.endsWith(".zst") || lower.endsWith(".zstd")) {
                name = name.substring(0, name.lastIndexOf('.'))
            }
            return "$name.tar.zst"
        } else {
            if (lower.endsWith(".zst") || lower.endsWith(".zstd")) return name
            return "$name.zst"
        }
    }

    private fun isTarName(name: String): Boolean {
        val lower = name.lowercase(Locale.US)
        return lower.endsWith(".tar.zst") || lower.endsWith(".tzst") || lower.endsWith(".tar.zstd")
    }

    private fun readDictionary(uriString: String?): ByteArray? {
        if (uriString.isNullOrBlank()) return null
        val input = openInput(context, uriString)
        try {
            val out = ByteArrayOutputStream()
            val buf = ByteArray(32 * 1024)
            var total = 0L
            while (true) {
                val n = input.read(buf)
                if (n < 0) break
                total += n
                if (total > 16L * 1024 * 1024) throw EngineException("字典文件过大（上限 16 MB）")
                out.write(buf, 0, n)
            }
            val bytes = out.toByteArray()
            if (bytes.isEmpty()) throw EngineException("字典文件为空")
            return bytes
        } finally {
            try {
                input.close()
            } catch (_: Exception) {
            }
        }
    }

    // ---------------------------------------------------------------------
    // zstd streams
    // ---------------------------------------------------------------------

    private fun openZstdIn(uriString: String, dict: ByteArray?, task: TaskContext, label: String): ZstdInputStreamNoFinalizer {
        val raw = openInput(context, uriString)
        val counted = CountingInputStream(raw, task, label)
        return try {
            val z = ZstdInputStreamNoFinalizer(counted)
            if (dict != null) z.setDict(dict)
            z
        } catch (e: Exception) {
            try {
                counted.close()
            } catch (_: Exception) {
            }
            throw EngineException("无法初始化解压器：${e.message ?: "未知错误"}")
        }
    }

    private fun validateZstdMagic(uriString: String) {
        val input = openInput(context, uriString)
        try {
            val head = ByteArray(4)
            var got = 0
            while (got < 4) {
                val n = input.read(head, got, 4 - got)
                if (n < 0) break
                got += n
            }
            if (got < 4 || (head[0].toInt() and 0xFF) != 0x28 || (head[1].toInt() and 0xFF) != 0xB5 ||
                (head[2].toInt() and 0xFF) != 0x2F || (head[3].toInt() and 0xFF) != 0xFD
            ) {
                throw EngineException("这不是有效的 Zstandard 文件（缺少 zstd 魔数）")
            }
        } finally {
            try {
                input.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun readFrameInfo(uriString: String): ZstdFrameInfo {
        val input = openInput(context, uriString)
        try {
            val buf = ByteArray(256)
            var got = 0
            while (got < buf.size) {
                val n = input.read(buf, got, buf.size - got)
                if (n < 0) break
                got += n
            }
            return ZstdFrameParser.parse(buf, got)
        } finally {
            try {
                input.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun frameToMap(info: ZstdFrameInfo): Map<String, Any?> = mapOf(
        "validMagic" to info.validMagic,
        "contentSizeKnown" to info.contentSizeKnown,
        "contentSize" to info.contentSize,
        "checksumFlag" to info.checksumFlag,
        "dictId" to info.dictId,
        "windowSize" to info.windowSize,
        "windowLog" to info.windowLog,
        "singleSegment" to info.singleSegment,
        "headerSize" to info.headerSize,
    )

    // ---------------------------------------------------------------------
    // Compression
    // ---------------------------------------------------------------------

    private fun tarPadding(size: Long): Long = (512L - (size % 512L)) % 512L

    private fun paxRecordSize(key: String, value: String): Long {
        val body = " $key=$value\n".toByteArray(StandardCharsets.UTF_8).size.toLong()
        var total = body + 1
        while (true) {
            val candidate = body + total.toString().length
            if (candidate == total) break
            total = candidate
        }
        return total
    }

    private fun normalizeTarPath(input: String, directory: Boolean): String {
        var p = input.replace('\\', '/')
        while (p.startsWith("./")) p = p.substring(2)
        val first = p.indexOfFirst { it != '/' }
        p = if (first < 0) "" else p.substring(first)
        if (p.isEmpty()) p = "."
        if (directory) {
            if (!p.endsWith("/")) p += "/"
        } else {
            p = p.trimEnd('/')
            if (p.isEmpty()) p = "unnamed"
        }
        return p
    }

    /** Exact number of TAR bytes the native writer emits for one entry. */
    private fun tarEntryBytes(path: String, size: Long, isDir: Boolean): Long {
        val p = normalizeTarPath(path, isDir)
        val needsPaxPath = p.toByteArray(StandardCharsets.UTF_8).size > 100
        val needsPaxSize = size > 8589934591L
        var total = 0L
        if (needsPaxPath || needsPaxSize) {
            var pax = 0L
            if (needsPaxPath) pax += paxRecordSize("path", p)
            if (needsPaxSize) pax += paxRecordSize("size", size.toString())
            total += 512L + pax + tarPadding(pax)
        }
        total += 512L
        if (!isDir) total += size + tarPadding(size)
        return total
    }

    private fun tarArchiveBytes(entries: List<InputEntry>): Long {
        var total = 1024L // trailing zero blocks written in nativeCompressorFinish
        for (e in entries) {
            val path = if (e.path.isEmpty()) "./" else e.path
            total += tarEntryBytes(path, if (e.isDir) 0L else e.size, e.isDir)
        }
        return total
    }

    fun compress(
        inputUris: List<String>,
        optionsMap: Map<String, Any?>?,
        outputTreeUri: String?,
        outputName: String?,
        task: TaskContext,
    ): Map<String, Any?> {
        val options = CompressOptions.fromMap(optionsMap)
        task.emitIndeterminate("scanning")
        val start = System.nanoTime()
        var lastScanEmit = 0L
        val scan = collectInputs(
            inputUris,
            options.includeHidden,
            onScan = { count ->
                val now = System.nanoTime()
                if (now - lastScanEmit >= 150_000_000L) {
                    lastScanEmit = now
                    task.setCurrentName("已发现 $count 个文件")
                    task.emitIndeterminate("scanning")
                }
            },
            checkCancelled = { task.checkCancelled() },
        )
        if (scan.entries.isEmpty() && !scan.hasDirectory) throw EngineException("没有可压缩的内容")
        val tarMode = !(scan.inputCount == 1 && !scan.hasDirectory)
        val rawBase = outputName?.trim()?.takeIf { it.isNotEmpty() } ?: defaultOutputName(scan, tarMode)
        val finalName = normalizeOutputName(rawBase, tarMode)
        val dict = readDictionary(options.dictionaryUri)
        val store = OutputStore(context, outputTreeUri)
        val handle = store.createUniqueFile(finalName)
        task.setCurrentName(handle.name)
        task.begin(scan.totalBytes)
        task.emit("running")

        // Unknown-size files are discovered during scanning; make sure the
        // progress denominator includes them so the bar never stalls at 99%.
        val box = EngineBox()
        var done = false
        val poller = NativeProgressPoller(
            task,
            read = { out -> NativeZstd.nativeCompressorProgress(box.v, out) },
            cancel = { if (box.v != 0L) NativeZstd.nativeCompressorCancel(box.v) },
            isDone = { done },
        )
        poller.start()
        var success = false
        try {
            // Pledging the exact source size makes zstd write the frame content
            // size into the header, which gives previews the uncompressed size
            // and lets extraction show byte-accurate progress. Skip it when any
            // file has an unknown size (spooled later), otherwise zstd would
            // reject the mismatched pledged size.
            fun mayHaveUnknownSize(e: InputEntry): Boolean =
                !e.isDir && e.size <= 0L && DirectPaths.resolve(Uri.parse(e.uriString)) == null
            val hasUnknownSize = scan.entries.any { mayHaveUnknownSize(it) }
            val pledged = when {
                hasUnknownSize -> 0L
                tarMode -> tarArchiveBytes(scan.entries)
                else -> scan.entries.firstOrNull()?.size ?: 0L
            }
            box.v = NativeZstd.nativeCreateCompressor(
                handle.fd,
                options.level,
                options.checksum,
                options.threads,
                options.ldm,
                options.ldmWindowLog,
                options.windowLog,
                options.strategy,
                options.hashLog,
                options.chainLog,
                options.searchLog,
                options.minMatch,
                options.targetLength,
                pledged,
                tarMode,
                dict,
            )
            checkNativeError(NativeZstd.nativeCompressorError(box.v))
            for (entry in scan.entries) {
                task.checkCancelled()
                val path = if (entry.path.isEmpty()) "./" else entry.path
                val mtime = if (entry.mtime > 0) entry.mtime / 1000 else System.currentTimeMillis() / 1000
                val pathBytes = path.toByteArray(StandardCharsets.UTF_8)
                if (entry.isDir) {
                    val rc = NativeZstd.nativeCompressorAddDir(box.v, pathBytes, mtime)
                    if (rc < 0) throw nativeRcError(rc, NativeZstd.nativeCompressorError(box.v))
                } else {
                    // Some document providers report size 0 for files whose
                    // length is unknown. Spool those to learn the real size,
                    // otherwise the native TAR header would record 0 bytes and
                    // silently drop the data.
                    // Real files opened directly (file:// or resolvable tree
                    // paths) report a trustworthy length, including 0 for
                    // empty files, so only spool provider URIs that lie.
                    val spool = if (mayHaveUnknownSize(entry)) spoolUnknownSize(entry, task) else null
                    try {
                        val fdSource = spool?.first ?: openInputFd(context, entry.uriString)
                        try {
                            val realSize = spool?.second ?: entry.size
                            val rc = NativeZstd.nativeCompressorAddFile(box.v, pathBytes, realSize, mtime, fdSource.fd)
                            if (rc < 0) throw nativeRcError(rc, NativeZstd.nativeCompressorError(box.v))
                            if (spool != null) task.addTotal(spool.second)
                        } finally {
                            if (spool == null) try { fdSource.close() } catch (_: Throwable) {}
                        }
                    } finally {
                        try { spool?.first?.close() } catch (_: Throwable) {}
                        spool?.third?.delete()
                    }
                }
            }
            // All input has been consumed; the remaining work is the final
            // frame flush. Force the bar to 100% before that short phase so it
            // never appears stuck at 99%.
            task.finishInput()
            task.emit("finalizing")
            val outputBytes = NativeZstd.nativeCompressorFinish(box.v)
            if (outputBytes < 0) throw nativeRcError(outputBytes.toInt(), NativeZstd.nativeCompressorError(box.v))
            done = true
            poller.stop()
            handle.closeQuietly()
            task.setOutputBytes(outputBytes)
            success = true
            val inputBytes = scan.totalBytes
            val elapsedMs = ((System.nanoTime() - start) / 1_000_000L).coerceAtLeast(1L)
            return mapOf(
                "name" to handle.name,
                "outputUri" to handle.uriString,
                "displayPath" to handle.displayPath,
                "inputBytes" to inputBytes,
                "outputBytes" to outputBytes,
                "savedBytes" to (inputBytes - outputBytes),
                "savedPercent" to if (inputBytes > 0) (inputBytes - outputBytes).toDouble() / inputBytes * 100.0 else 0.0,
                "ratio" to if (outputBytes > 0) inputBytes.toDouble() / outputBytes.toDouble() else 0.0,
                "elapsedMs" to elapsedMs,
                "speedBps" to if (elapsedMs > 0) inputBytes.toDouble() / (elapsedMs / 1000.0) else 0.0,
                "entryCount" to scan.entries.size,
                "fileCount" to scan.fileCount,
                "dirCount" to scan.dirCount,
                "archiveType" to if (tarMode) "tar.zst" else "zst",
                "level" to options.level,
                "threads" to options.threads,
                "checksum" to options.checksum,
                "ldm" to options.ldm,
                "windowLog" to options.windowLog,
                "strategy" to options.strategy,
                "hasDictionary" to (dict != null),
                "engine" to "native-libzstd",
            )
        } catch (e: Throwable) {
            done = true
            if (!success) handle.deleteBestEffort()
            throw mapThrowable(e)
        } finally {
            done = true
            poller.stop()
            if (box.v != 0L) NativeZstd.nativeDestroyCompressor(box.v)
        }
    }

    /** Spools a size-unknown input to a cache file and returns (fd, size, file). */
    private fun spoolUnknownSize(
        entry: InputEntry,
        task: TaskContext,
    ): Triple<ParcelFileDescriptor, Long, java.io.File> {
        val tmp = java.io.File.createTempFile("zstify_spool", ".tmp", context.cacheDir)
        var total = 0L
        try {
            openInput(context, entry.uriString).use { input ->
                tmp.outputStream().use { out ->
                    val buf = ByteArray(128 * 1024)
                    while (true) {
                        task.checkCancelled()
                        val n = input.read(buf)
                        if (n < 0) break
                        out.write(buf, 0, n)
                        total += n
                    }
                }
            }
            val fd = ParcelFileDescriptor.open(tmp, ParcelFileDescriptor.MODE_READ_ONLY)
            return Triple(fd, total, tmp)
        } catch (e: Throwable) {
            tmp.delete()
            throw e
        }
    }

    private fun checkNativeError(msg: String) {
        if (msg.isNotBlank()) throw EngineException(msg)
    }

    private fun nativeRcError(rc: Int, msg: String): Throwable {
        return when (rc) {
            NativeZstd.ERR_CANCELLED -> CancelledException()
            NativeZstd.ERR_ZSTD -> EngineException("Zstandard 处理失败：${msg.ifBlank { "未知错误" }}")
            NativeZstd.ERR_IO -> EngineException("读写失败：${msg.ifBlank { "请检查存储空间" }}")
            NativeZstd.ERR_TAR -> EngineException("归档格式错误：${msg.ifBlank { "数据已损坏" }}")
            else -> EngineException(msg.ifBlank { "处理失败（$rc）" })
        }
    }

    // ---------------------------------------------------------------------
    // Extraction
    // ---------------------------------------------------------------------

    fun extract(
        archiveUris: List<String>,
        optionsMap: Map<String, Any?>?,
        outputTreeUri: String?,
        task: TaskContext,
    ): Map<String, Any?> {
        if (archiveUris.isEmpty()) throw EngineException("还没有选择归档文件")
        val options = ExtractOptions.fromMap(optionsMap)
        val policy = options.conflict
        val dict = readDictionary(options.dictionaryUri)
        val start = System.nanoTime()
        task.emitIndeterminate("scanning")
        val metas = archiveUris.map { uri ->
            val m = describeUri(uri)
            val compressed = (m["size"] as Number).toLong()
            val frame = try {
                readFrameInfo(uri)
            } catch (_: Exception) {
                ZstdFrameInfo()
            }
            val known = frame.contentSizeKnown && frame.contentSize > 0
            ExtractMeta(
                uri = uri,
                name = m["name"] as String,
                compressed = compressed,
                expected = if (known) frame.contentSize else compressed,
                contentKnown = known,
            )
        }
        val totalCompressed = metas.sumOf { it.compressed }
        val totalExpected = metas.sumOf { it.expected }
        val store = OutputStore(context, outputTreeUri)
        val outputs = ArrayList<Map<String, Any?>>()
        val cleanup = ArrayList<() -> Unit>()
        val openHandles = HashMap<Int, FileHandle>()
        var filesExtracted = 0
        var bytesExtracted = 0L
        var archivesExtracted = 0
        var skippedArchives = 0
        var skippedEntries = 0
        var success = false

        val box = EngineBox()
        var done = false
        val poller = NativeProgressPoller(
            task,
            read = { out -> synchronized(box) { if (box.v != 0L) NativeZstd.nativeExtractorProgress(box.v, out) } },
            cancel = { synchronized(box) { if (box.v != 0L) NativeZstd.nativeExtractorCancel(box.v) } },
            isDone = { done },
        )
        var doneExpected = 0L
        task.begin(totalExpected)
        poller.start()
        task.emit("running")
        try {
            for (meta in metas) {
                val uriString = meta.uri
                val name = meta.name
                val compSize = meta.compressed
                task.checkCancelled()
                task.setCurrentName(name)
                poller.progressOffset = doneExpected
                poller.useOutputBytes = meta.contentKnown
                openInputFd(context, uriString).use { inPfd ->
                    box.v = NativeZstd.nativeCreateExtractor(inPfd.fd, dict)
                    checkNativeError(NativeZstd.nativeExtractorError(box.v))
                    if (isTarName(name)) {
                        val base = stripArchiveExtension(name)
                        val root = store.prepareRootDir(base, policy)
                        if (root == null) {
                            skippedArchives++
                            doneExpected += meta.expected
                            synchronized(box) { NativeZstd.nativeDestroyExtractor(box.v); box.v = 0L }
                            continue
                        }
                        if (root.createdByUs) cleanup.add { root.deleteBestEffort() }
                        var archiveFiles = 0
                        var archiveBytes = 0L
                        val sink = object : NativeZstd.Sink {
                            override fun onEntry(path: ByteArray, size: Long, kind: Int, mtime: Long): Int {
                                val raw = String(path, StandardCharsets.UTF_8)
                                val segments = sanitizeTarPath(raw)
                                if (segments == null || segments.isEmpty()) {
                                    skippedEntries++
                                    return -1
                                }
                                if (kind == 1) {
                                    try { store.ensureDirsInDir(root, segments, policy) } catch (_: Throwable) {}
                                    return -1
                                }
                                if (kind == 2) {
                                    skippedEntries++
                                    return -1
                                }
                                val handle = store.prepareFileInDir(root, segments, policy)
                                if (handle == null) {
                                    skippedEntries++
                                    return -1
                                }
                                openHandles[handle.fd] = handle
                                return handle.fd
                            }
                            override fun onEntryDone(fd: Int, bytesWritten: Long, ok: Boolean) {
                                val handle = openHandles.remove(fd) ?: return
                                if (ok) {
                                    try { handle.closeQuietly() } catch (_: Throwable) {}
                                    archiveFiles++
                                    archiveBytes += bytesWritten
                                    filesExtracted++
                                    bytesExtracted += bytesWritten
                                } else {
                                    handle.deleteBestEffort()
                                }
                            }
                        }
                        val rc = NativeZstd.nativeExtractTar(box.v, sink)
                        if (rc != 0L) throw nativeRcError(rc.toInt(), NativeZstd.nativeExtractorError(box.v))
                        for (h in openHandles.values) h.closeQuietly()
                        openHandles.clear()
                        archivesExtracted++
                        outputs.add(
                            mapOf(
                                "name" to root.name,
                                "displayPath" to root.displayPath,
                                "isDirectory" to true,
                                "uri" to "",
                                "files" to archiveFiles,
                                "bytes" to archiveBytes,
                            ),
                        )
                    } else {
                        validateZstdMagic(uriString)
                        val outName = stripZstExtension(name) ?: "$name.out"
                        val handle = store.prepareRootFile(outName, policy)
                        if (handle == null) {
                            skippedArchives++
                            doneExpected += meta.expected
                            synchronized(box) { NativeZstd.nativeDestroyExtractor(box.v); box.v = 0L }
                            continue
                        }
                        cleanup.add { handle.deleteBestEffort() }
                        val copied = NativeZstd.nativeExtractToFd(box.v, handle.fd, -1)
                        if (copied < 0) throw nativeRcError(copied.toInt(), NativeZstd.nativeExtractorError(box.v))
                        handle.closeQuietly()
                        filesExtracted++
                        bytesExtracted += copied
                        archivesExtracted++
                        outputs.add(
                            mapOf(
                                "name" to handle.name,
                                "displayPath" to handle.displayPath,
                                "isDirectory" to false,
                                "uri" to handle.uriString,
                                "files" to 1,
                                "bytes" to copied,
                            ),
                        )
                    }
                    doneExpected += meta.expected
                    synchronized(box) { NativeZstd.nativeDestroyExtractor(box.v); box.v = 0L }
                }
            }
            success = true
            val elapsedMs = ((System.nanoTime() - start) / 1_000_000L).coerceAtLeast(1L)
            return mapOf(
                "outputs" to outputs,
                "filesExtracted" to filesExtracted,
                "bytesExtracted" to bytesExtracted,
                "archivesExtracted" to archivesExtracted,
                "skippedArchives" to skippedArchives,
                "skippedEntries" to skippedEntries,
                "compressedBytes" to totalCompressed,
                "elapsedMs" to elapsedMs,
                "engine" to "native-libzstd",
            )
        } catch (e: Throwable) {
            if (!success) {
                for (h in openHandles.values) {
                    try { h.deleteBestEffort() } catch (_: Throwable) {}
                }
                openHandles.clear()
                for (action in cleanup.asReversed()) {
                    try { action() } catch (_: Throwable) {}
                }
            }
            throw mapThrowable(e)
        } finally {
            done = true
            poller.stop()
            synchronized(box) { if (box.v != 0L) NativeZstd.nativeDestroyExtractor(box.v); box.v = 0L }
        }
    }

    // ---------------------------------------------------------------------
    // Inspection & preview
    // ---------------------------------------------------------------------

    fun inspectArchive(uriString: String): Map<String, Any?> {
        val meta = describeUri(uriString)
        val name = meta["name"] as String
        val archiveSize = (meta["size"] as Number).toLong()
        val tarMode = isTarName(name)
        validateZstdMagic(uriString)
        val frame = readFrameInfo(uriString)
        if (!tarMode) {
            val stripped = stripZstExtension(name)
            return mapOf(
                "kind" to "zst",
                "name" to name,
                "archiveSize" to archiveSize,
                "suggestedOutputName" to (stripped ?: "$name.out"),
                "frame" to frameToMap(frame),
                "entries" to emptyList<Map<String, Any?>>(),
                "entryCount" to 0,
                "fileCount" to 0,
                "dirCount" to 0,
                "totalUncompressed" to (if (frame.contentSizeKnown) frame.contentSize else -1L),
                "truncated" to false,
                "skippedUnsafe" to 0,
            )
        }
        val entries = ArrayList<Map<String, Any?>>()
        var fileCount = 0
        var dirCount = 0
        var totalUncompressed = 0L
        var truncated = false
        var skippedUnsafe = 0
        val zis = openZstdIn(uriString, null, TaskContext("inspect", "inspect") {}, name)
        val reader = TarReader(zis)
        try {
            while (true) {
                val entry = reader.nextEntry() ?: break
                if (entries.size >= MAX_PREVIEW_ENTRIES) {
                    truncated = true
                    break
                }
                val segments = sanitizeTarPath(entry.path)
                if (segments == null) {
                    skippedUnsafe++
                    continue
                }
                val displayPath = if (segments.isEmpty()) "/" else segments.joinToString("/") + if (entry.isDirectory) "/" else ""
                if (entry.isDirectory) dirCount++ else if (entry.isRegularFile) {
                    fileCount++
                    totalUncompressed += entry.size
                } else {
                    skippedUnsafe++
                    continue
                }
                entries.add(
                    mapOf(
                        "path" to displayPath,
                        "size" to entry.size,
                        "isDir" to entry.isDirectory,
                        "mtime" to entry.mtime,
                        "mode" to entry.mode,
                    ),
                )
            }
        } catch (e: Throwable) {
            throw mapThrowable(e)
        } finally {
            try {
                reader.close()
            } catch (_: Exception) {
            }
        }
        return mapOf(
            "kind" to "tar.zst",
            "name" to name,
            "archiveSize" to archiveSize,
            "suggestedOutputName" to stripArchiveExtension(name),
            "frame" to frameToMap(frame),
            "entries" to entries,
            "entryCount" to entries.size,
            "fileCount" to fileCount,
            "dirCount" to dirCount,
            "totalUncompressed" to totalUncompressed,
            "truncated" to truncated,
            "skippedUnsafe" to skippedUnsafe,
        )
    }

    fun previewEntry(uriString: String, entryPath: String): Map<String, Any?> {
        val zis = openZstdIn(uriString, null, TaskContext("preview", "preview") {}, "preview")
        val reader = TarReader(zis)
        try {
            while (true) {
                val entry = reader.nextEntry() ?: break
                val segments = sanitizeTarPath(entry.path)
                if (segments == null) continue
                val normalized = segments.joinToString("/")
                val wanted = entryPath.trimEnd('/')
                if (normalized != wanted) continue
                if (entry.isDirectory) {
                    return mapOf("kind" to "dir", "path" to normalized, "size" to 0L)
                }
                if (!entry.isRegularFile) {
                    return mapOf("kind" to "binary", "path" to normalized, "size" to entry.size, "hex" to "")
                }
                val lower = normalized.lowercase(Locale.US)
                val isImage = IMAGE_EXTENSIONS.any { lower.endsWith(it) }
                if (isImage) {
                    if (entry.size > MAX_IMAGE_PREVIEW) {
                        return mapOf("kind" to "too_large", "path" to normalized, "size" to entry.size)
                    }
                    val bytes = reader.readData(minOf(entry.size, MAX_IMAGE_PREVIEW))
                    return mapOf(
                        "kind" to "image",
                        "path" to normalized,
                        "size" to entry.size,
                        "bytes" to bytes,
                        "truncated" to (bytes.size.toLong() < entry.size),
                    )
                }
                val head = reader.readData(minOf(entry.size, MAX_TEXT_PREVIEW.toLong()))
                val text = detectText(head)
                if (text != null) {
                    return mapOf(
                        "kind" to "text",
                        "path" to normalized,
                        "size" to entry.size,
                        "text" to text,
                        "truncated" to (head.size.toLong() < entry.size),
                    )
                }
                return mapOf(
                    "kind" to "binary",
                    "path" to normalized,
                    "size" to entry.size,
                    "hex" to hexPreview(head, 128),
                    "truncated" to (head.size.toLong() < entry.size),
                )
            }
            throw EngineException("归档中找不到该条目：$entryPath")
        } catch (e: Throwable) {
            throw mapThrowable(e)
        } finally {
            try {
                reader.close()
            } catch (_: Exception) {
            }
        }
    }

    fun previewZstd(uriString: String): Map<String, Any?> {
        validateZstdMagic(uriString)
        val frame = readFrameInfo(uriString)
        val task = TaskContext("preview", "preview") {}
        val zis = openZstdIn(uriString, null, task, "preview")
        val data: ByteArray
        var complete = false
        try {
            val out = ByteArrayOutputStream()
            val buf = ByteArray(64 * 1024)
            var total = 0L
            while (true) {
                val n = zis.read(buf)
                if (n < 0) {
                    complete = true
                    break
                }
                if (total + n > MAX_IMAGE_PREVIEW) {
                    out.write(buf, 0, (MAX_IMAGE_PREVIEW - total).toInt())
                    total = MAX_IMAGE_PREVIEW
                    break
                }
                out.write(buf, 0, n)
                total += n
            }
            data = out.toByteArray()
        } catch (e: Throwable) {
            throw mapThrowable(e)
        } finally {
            try {
                zis.close()
            } catch (_: Exception) {
            }
        }
        if (isImageMagic(data)) {
            if (complete) {
                return mapOf("kind" to "image", "size" to data.size.toLong(), "bytes" to data, "frame" to frameToMap(frame), "truncated" to false)
            }
            return mapOf(
                "kind" to "too_large",
                "size" to (if (frame.contentSizeKnown) frame.contentSize else data.size.toLong()),
                "frame" to frameToMap(frame),
                "truncated" to true,
            )
        }
        val head = data.copyOfRange(0, minOf(data.size, MAX_TEXT_PREVIEW))
        val text = detectText(head)
        if (text != null) {
            return mapOf(
                "kind" to "text",
                "size" to (if (frame.contentSizeKnown) frame.contentSize else data.size.toLong()),
                "text" to text,
                "truncated" to (!complete || data.size > head.size),
                "frame" to frameToMap(frame),
            )
        }
        return mapOf(
            "kind" to "binary",
            "size" to (if (frame.contentSizeKnown) frame.contentSize else data.size.toLong()),
            "hex" to hexPreview(head, 256),
            "truncated" to (!complete || data.size > head.size),
            "frame" to frameToMap(frame),
        )
    }

    private fun detectText(bytes: ByteArray): String? {
        if (bytes.isEmpty()) return ""
        // Trim a possibly incomplete multi-byte sequence at the end of a truncated preview.
        for (trim in 0..3) {
            val len = bytes.size - trim
            if (len <= 0) break
            val candidate = if (trim == 0) bytes else bytes.copyOfRange(0, len)
            val decoded = decodeStrict(candidate, StandardCharsets.UTF_8)
                ?: decodeStrict(candidate, Charset.forName("GB18030"))
                ?: continue
            if (looksLikeText(decoded)) return decoded
        }
        return null
    }

    private fun decodeStrict(bytes: ByteArray, charset: Charset): String? {
        return try {
            val decoder = charset.newDecoder()
                .onMalformedInput(CodingErrorAction.REPORT)
                .onUnmappableCharacter(CodingErrorAction.REPORT)
            decoder.decode(ByteBuffer.wrap(bytes)).toString()
        } catch (_: Exception) {
            null
        }
    }

    private fun looksLikeText(text: String): Boolean {
        if (text.isEmpty()) return true
        var bad = 0
        var total = 0
        for (ch in text) {
            total++
            val code = ch.code
            if (code == 0) return false
            if (Character.isISOControl(ch) && ch != '\n' && ch != '\r' && ch != '\t') bad++
            else if (code in 0xE000..0xF8FF) bad++
        }
        return total == 0 || bad.toDouble() / total.toDouble() < 0.08
    }

    private fun isImageMagic(bytes: ByteArray): Boolean {
        if (bytes.size < 4) return false
        val b0 = bytes[0].toInt() and 0xFF
        val b1 = bytes[1].toInt() and 0xFF
        val b2 = bytes[2].toInt() and 0xFF
        val b3 = bytes[3].toInt() and 0xFF
        if (b0 == 0x89 && b1 == 0x50 && b2 == 0x4E && b3 == 0x47) return true // PNG
        if (b0 == 0xFF && b1 == 0xD8 && b2 == 0xFF) return true // JPEG
        if (b0 == 0x47 && b1 == 0x49 && b2 == 0x46) return true // GIF
        if (b0 == 0x42 && b1 == 0x4D) return true // BMP
        if (bytes.size >= 12 && b0 == 0x52 && b1 == 0x49 && b2 == 0x46 && b3 == 0x46 &&
            bytes[8] == 'W'.code.toByte() && bytes[9] == 'E'.code.toByte() && bytes[10] == 'B'.code.toByte() && bytes[11] == 'P'.code.toByte()
        ) return true
        return false
    }

    private fun hexPreview(bytes: ByteArray, maxBytes: Int): String {
        val n = minOf(bytes.size, maxBytes)
        val sb = StringBuilder(n * 3)
        for (i in 0 until n) {
            if (i > 0) sb.append(' ')
            val v = bytes[i].toInt() and 0xFF
            sb.append(HEX[v ushr 4]).append(HEX[v and 0x0F])
        }
        return sb.toString()
    }

    private fun mapThrowable(e: Throwable): Throwable {
        return when (e) {
            is CancelledException, is EngineException -> e
            is OutOfMemoryError -> EngineException("内存不足：请降低压缩等级、线程数或窗口日志后重试")
            is IOException -> {
                val raw = e.message ?: ""
                val lower = raw.lowercase(Locale.US)
                when {
                    lower.contains("checksum") -> EngineException("内容校验和不匹配，归档可能已损坏")
                    lower.contains("dictionary") -> EngineException("字典不匹配或缺失，请选择正确的字典")
                    lower.contains("truncated") || lower.contains("corruption") || lower.contains("unsupported") || lower.contains("unknown frame") ->
                        EngineException("Zstandard 数据无效或已损坏")
                    else -> EngineException(raw.ifBlank { "读写失败，请检查存储空间与权限" })
                }
            }
            else -> EngineException(e.message ?: "操作失败")
        }
    }

    companion object {
        private const val MAX_PREVIEW_ENTRIES = 5000
        private const val MAX_TEXT_PREVIEW = 64 * 1024
        private const val MAX_IMAGE_PREVIEW = 8 * 1024 * 1024L
        private val IMAGE_EXTENSIONS = listOf(".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp")
        private const val HEX = "0123456789ABCDEF"
        private val ByteArrayInputStreamEmpty = java.io.ByteArrayInputStream(ByteArray(0))
    }
}
