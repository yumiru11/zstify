package dev.zstify.app.engine

import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import java.io.File

/**
 * Resolves ExternalStorageProvider document URIs to real filesystem paths.
 *
 * SAF round-trips (query / openFileDescriptor / createDocument) cost several
 * milliseconds each. Compressing a folder with thousands of files therefore
 * spends tens of seconds in binder calls before zstd even starts. With the
 * "All files access" permission (MANAGE_EXTERNAL_STORAGE) the same files can be
 * opened directly, which is what Termux's zstd does and is orders of magnitude
 * faster. Everything falls back to plain SAF when the permission is missing or
 * the provider is not the local storage provider.
 */
object DirectPaths {
    private const val EXT_AUTHORITY = "com.android.externalstorage.documents"

    fun hasAllFilesAccess(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && Environment.isExternalStorageManager()

    /**
     * True only for a plain tree URI (picked folder). A tree-scoped *document*
     * URI (built by buildDocumentUriUsingTree for a file inside a tree) also
     * reports isTreeUri == true, but its document id is the file, not the tree
     * root. Treating it as a tree root resolved every output file back to the
     * containing directory, which caused "open failed: EISDIR".
     */
    fun isDirectoryTreeUri(uri: Uri): Boolean {
        if (uri.scheme != "content") return false
        if (uri.pathSegments.contains("document")) return false
        return DocumentsContract.isTreeUri(uri)
    }

    /** Resolves the actual document id of any ExternalStorageProvider URI. */
    fun documentIdOf(uri: Uri): String? {
        return try {
            val segments = uri.pathSegments
            if (segments.contains("document")) {
                DocumentsContract.getDocumentId(uri)
            } else if (DocumentsContract.isTreeUri(uri)) {
                DocumentsContract.getTreeDocumentId(uri)
            } else {
                DocumentsContract.getDocumentId(uri)
            }
        } catch (_: Exception) {
            null
        }
    }

    /** Returns a readable filesystem path for [uri], or null to use SAF. */
    fun resolve(uri: Uri): String? {
        if (uri.scheme == "file") return uri.path
        if (!hasAllFilesAccess()) return null
        if (uri.scheme != "content" || uri.authority != EXT_AUTHORITY) return null
        val docId = documentIdOf(uri) ?: return null
        return docIdToPath(docId)
    }

    /** Maps a document id such as "primary:usr/lib" to "/storage/emulated/0/usr/lib". */
    fun docIdToPath(docId: String): String? {
        val idx = docId.indexOf(':')
        if (idx <= 0) return null
        val volume = docId.substring(0, idx)
        val rel = docId.substring(idx + 1).trim('/')
        val base = if (volume.equals("primary", ignoreCase = true)) {
            Environment.getExternalStorageDirectory().absolutePath
        } else {
            "/storage/$volume"
        }
        val path = if (rel.isEmpty()) base else "$base/$rel"
        return if (File(path).exists()) path else null
    }
}
