package dev.zstify.app

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.net.Uri
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.provider.OpenableColumns
import androidx.exifinterface.media.ExifInterface
import dev.zstify.app.engine.CancelledException
import dev.zstify.app.engine.DirectPaths
import dev.zstify.app.engine.EngineException
import dev.zstify.app.engine.TaskContext
import dev.zstify.app.engine.ZstdEngine
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class NativeBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val mainHandler = Handler(Looper.getMainLooper())
    private val engine = ZstdEngine(activity.applicationContext)
    private val executor = Executors.newSingleThreadExecutor()
    private val methodChannel = MethodChannel(messenger, CHANNEL).also {
        it.setMethodCallHandler(this)
    }
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL).also {
        it.setStreamHandler(this)
    }

    @Volatile
    private var eventSink: EventChannel.EventSink? = null

    @Volatile
    private var currentTask: TaskContext? = null
    private val taskActive = AtomicBoolean(false)

    private data class PendingPick(
        val kind: String,
        val result: MethodChannel.Result,
        val multiple: Boolean = false,
    )

    private var pendingPick: PendingPick? = null

    fun dispose() {
        try {
            methodChannel.setMethodCallHandler(null)
            eventChannel.setStreamHandler(null)
        } catch (_: Exception) {
        }
        currentTask?.cancel()
        executor.shutdownNow()
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    private fun emit(map: Map<String, Any?>) {
        mainHandler.post {
            try {
                eventSink?.success(map)
            } catch (_: Exception) {
            }
        }
    }

    private fun errorCode(t: Throwable): String = when (t) {
        is CancelledException -> "CANCELLED"
        is EngineException -> "ENGINE"
        else -> "UNKNOWN"
    }

    private fun errorMessage(t: Throwable): String = when (t) {
        is CancelledException -> "已取消"
        is EngineException -> t.message ?: "操作失败"
        else -> t.message ?: "操作失败"
    }

    private fun runAsync(result: MethodChannel.Result, work: () -> Any?) {
        executor.execute {
            try {
                val value = work()
                mainHandler.post { result.success(value) }
            } catch (t: Throwable) {
                mainHandler.post { result.error(errorCode(t), errorMessage(t), null) }
            }
        }
    }

    private fun runTask(
        taskId: String,
        operation: String,
        result: MethodChannel.Result,
        work: (TaskContext) -> Any?,
    ) {
        if (!taskActive.compareAndSet(false, true)) {
            result.error("BUSY", "已有任务正在进行，请等待完成或取消", null)
            return
        }
        val task = TaskContext(taskId, operation) { emit(it) }
        currentTask = task
        executor.execute {
            try {
                val value = work(task)
                mainHandler.post { result.success(value) }
            } catch (t: Throwable) {
                mainHandler.post { result.error(errorCode(t), errorMessage(t), null) }
            } finally {
                if (currentTask === task) currentTask = null
                taskActive.set(false)
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getZstdVersion" -> result.success(engine.zstdVersion())
            "hasAllFilesAccess" -> result.success(DirectPaths.hasAllFilesAccess())
            "requestAllFilesAccess" -> result.success(requestAllFilesAccess())
            "getDefaultOutputInfo" -> {
                val root = File(activity.getExternalFilesDir(null) ?: activity.filesDir, "Zstify").apply { mkdirs() }
                result.success(mapOf("path" to root.absolutePath, "displayName" to "应用目录/Zstify"))
            }
            "listDirectory" -> {
                val path = call.argument<String>("path")
                runAsync(result) { listDirectory(path) }
            }
            "getStorageRoots" -> runAsync(result) { storageRoots() }
            "pickFiles" -> {
                val multiple = call.argument<Boolean>("multiple") ?: false
                val mimeTypes = call.argument<List<String>>("mimeTypes")
                pickFiles(result, multiple, mimeTypes)
            }
            "pickDirectory" -> pickDirectory(result)
            "pickBackgroundImage" -> pickBackgroundImage(result)
            "compress" -> {
                val uris = call.argument<List<String>>("inputUris") ?: emptyList()
                val options = call.argument<Map<String, Any?>>("options")
                val tree = call.argument<String>("outputTreeUri")
                val outputName = call.argument<String>("outputName")
                val taskId = call.argument<String>("taskId") ?: "compress-${System.currentTimeMillis()}"
                runTask(taskId, "compress", result) { task ->
                    engine.compress(uris, options, tree, outputName, task)
                }
            }
            "extract" -> {
                val uris = call.argument<List<String>>("archiveUris") ?: emptyList()
                val options = call.argument<Map<String, Any?>>("options")
                val tree = call.argument<String>("outputTreeUri")
                val taskId = call.argument<String>("taskId") ?: "extract-${System.currentTimeMillis()}"
                runTask(taskId, "extract", result) { task ->
                    engine.extract(uris, options, tree, task)
                }
            }
            "cancelTask" -> {
                currentTask?.cancel()
                result.success(true)
            }
            "inspectArchive" -> {
                val uri = call.argument<String>("uri")
                if (uri == null) result.error("ARG", "缺少 uri", null)
                else runAsync(result) { engine.inspectArchive(uri) }
            }
            "previewEntry" -> {
                val uri = call.argument<String>("uri")
                val path = call.argument<String>("path")
                if (uri == null || path == null) result.error("ARG", "缺少参数", null)
                else runAsync(result) { engine.previewEntry(uri, path) }
            }
            "previewZstd" -> {
                val uri = call.argument<String>("uri")
                if (uri == null) result.error("ARG", "缺少 uri", null)
                else runAsync(result) { engine.previewZstd(uri) }
            }
            "shareFile" -> {
                val uri = call.argument<String>("uri")
                val mime = call.argument<String>("mime") ?: "application/octet-stream"
                val title = call.argument<String>("title") ?: "分享文件"
                if (uri == null) result.error("ARG", "缺少 uri", null)
                else result.success(shareFile(uri, mime, title))
            }
            "openFile" -> {
                val uri = call.argument<String>("uri")
                val mime = call.argument<String>("mime") ?: "application/octet-stream"
                if (uri == null) result.error("ARG", "缺少 uri", null)
                else result.success(openFile(uri, mime))
            }
            else -> result.notImplemented()
        }
    }

    private fun requestAllFilesAccess(): Boolean {
        if (DirectPaths.hasAllFilesAccess()) return true
        return try {
            val intent = Intent(
                Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION,
                Uri.parse("package:${activity.packageName}"),
            )
            activity.startActivity(intent)
            true
        } catch (_: Exception) {
            try {
                activity.startActivity(Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION))
                true
            } catch (_: Exception) {
                false
            }
        }
    }

    // ---------------------------------------------------------------------
    // In-app file browser (direct filesystem access)
    // ---------------------------------------------------------------------

    private fun listDirectory(path: String?): Map<String, Any?> {
        if (!DirectPaths.hasAllFilesAccess()) {
            throw EngineException("需要“所有文件访问权限”才能在应用内浏览文件")
        }
        val dir = if (path.isNullOrBlank()) {
            Environment.getExternalStorageDirectory()
        } else {
            File(path)
        }
        if (!dir.exists()) throw EngineException("文件夹不存在：${dir.absolutePath}")
        if (!dir.isDirectory) throw EngineException("不是有效的文件夹")
        val children = dir.listFiles() ?: throw EngineException("无法读取文件夹（权限不足）")
        val items = ArrayList<Map<String, Any?>>(children.size)
        for (f in children) {
            try {
                val isDir = f.isDirectory
                items.add(
                    mapOf(
                        "name" to f.name,
                        "path" to f.absolutePath,
                        "isDirectory" to isDir,
                        "size" to if (isDir) 0L else f.length(),
                        "mtime" to f.lastModified(),
                    ),
                )
            } catch (_: Exception) {
            }
        }
        items.sortWith(
            compareBy<Map<String, Any?>> { if (it["isDirectory"] == true) 0 else 1 }
                .thenBy { (it["name"] as String).lowercase() },
        )
        val parent = dir.parentFile?.takeIf { it.exists() && it.canRead() }?.absolutePath
        return mapOf(
            "path" to dir.absolutePath,
            "parent" to parent,
            "entries" to items,
        )
    }

    private fun storageRoots(): List<Map<String, Any?>> {
        val roots = ArrayList<Map<String, Any?>>()
        val seen = HashSet<String>()
        fun add(name: String, file: File?) {
            if (file == null) return
            val path = file.absolutePath
            if (!seen.add(path)) return
            if (file.exists() && file.isDirectory && file.canRead()) {
                roots.add(mapOf("name" to name, "path" to path))
            }
        }
        val primary = Environment.getExternalStorageDirectory()
        add("内部存储", primary)
        add("下载", File(primary, Environment.DIRECTORY_DOWNLOADS))
        add("文档", File(primary, Environment.DIRECTORY_DOCUMENTS))
        add("DCIM", File(primary, Environment.DIRECTORY_DCIM))
        add("应用目录", File(activity.getExternalFilesDir(null) ?: activity.filesDir, "Zstify"))
        // Removable volumes exposed under /storage/<uuid>.
        File("/storage").listFiles()?.forEach { vol ->
            if (vol.isDirectory && vol.canRead() && vol.absolutePath != primary.absolutePath) {
                add("存储卡 ${vol.name.takeLast(4)}", vol)
            }
        }
        return roots
    }

    // ---------------------------------------------------------------------
    // Document pickers
    // ---------------------------------------------------------------------

    private fun launchPicker(pending: PendingPick, intent: Intent, requestCode: Int) {
        if (pendingPick != null) {
            pending.result.error("BUSY", "文件选择器已打开", null)
            return
        }
        pendingPick = pending
        try {
            activity.startActivityForResult(intent, requestCode)
        } catch (e: Exception) {
            pendingPick = null
            pending.result.error("PICKER", "无法打开文件选择器：${e.message ?: ""}", null)
        }
    }

    private fun pickFiles(result: MethodChannel.Result, multiple: Boolean, mimeTypes: List<String>?) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            if (!mimeTypes.isNullOrEmpty()) {
                putExtra(Intent.EXTRA_MIME_TYPES, mimeTypes.toTypedArray())
            }
            putExtra(Intent.EXTRA_ALLOW_MULTIPLE, multiple)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
        }
        launchPicker(PendingPick("files", result, multiple), intent, REQ_FILES)
    }

    private fun pickDirectory(result: MethodChannel.Result) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION,
            )
        }
        launchPicker(PendingPick("tree", result), intent, REQ_TREE)
    }

    private fun pickBackgroundImage(result: MethodChannel.Result) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "image/*"
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
        }
        launchPicker(PendingPick("image", result), intent, REQ_IMAGE)
    }

    private fun takePermission(uri: Uri, data: Intent, needWrite: Boolean) {
        var flags = data.flags and (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
        if (flags == 0) flags = if (needWrite) {
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        } else {
            Intent.FLAG_GRANT_READ_URI_PERMISSION
        }
        try {
            activity.contentResolver.takePersistableUriPermission(uri, flags)
        } catch (_: Exception) {
            if (needWrite) {
                try {
                    activity.contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                } catch (_: Exception) {
                }
            }
        }
    }

    /** Returns true when the activity result was consumed by this bridge. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        val pending = pendingPick ?: return false
        val expectedCode = when (pending.kind) {
            "files" -> REQ_FILES
            "tree" -> REQ_TREE
            "image" -> REQ_IMAGE
            else -> return false
        }
        if (requestCode != expectedCode) return false
        pendingPick = null
        if (resultCode != Activity.RESULT_OK || data == null) {
            pending.result.success(null)
            return true
        }
        try {
            when (pending.kind) {
                "files" -> {
                    val uris = ArrayList<Uri>()
                    val clip = data.clipData
                    if (clip != null) {
                        for (i in 0 until clip.itemCount) {
                            clip.getItemAt(i).uri?.let { uris.add(it) }
                        }
                    } else {
                        data.data?.let { uris.add(it) }
                    }
                    if (!pending.multiple && uris.size > 1) {
                        val first = uris.subList(0, 1)
                        uris.clear()
                        uris.addAll(first)
                    }
                    val items = ArrayList<Map<String, Any?>>()
                    for (uri in uris) {
                        takePermission(uri, data, needWrite = false)
                        items.add(engine.describeUri(uri.toString()))
                    }
                    pending.result.success(items)
                }
                "tree" -> {
                    val uri = data.data
                    if (uri == null) {
                        pending.result.success(null)
                    } else {
                        takePermission(uri, data, needWrite = true)
                        pending.result.success(engine.describeUri(uri.toString()))
                    }
                }
                "image" -> {
                    val uri = data.data
                    if (uri == null) {
                        pending.result.success(null)
                    } else {
                        takePermission(uri, data, needWrite = false)
                        runAsync(pending.result) { processBackgroundImage(uri) }
                    }
                }
            }
        } catch (t: Throwable) {
            pending.result.error("PICK", t.message ?: "读取所选内容失败", null)
        }
        return true
    }

    private fun processBackgroundImage(uri: Uri): Map<String, Any?> {
        val resolver = activity.contentResolver
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) throw EngineException("无法解码所选图片")
        var sample = 1
        val maxSide = maxOf(bounds.outWidth, bounds.outHeight)
        while (maxSide / sample > 1920) sample *= 2
        val opts = BitmapFactory.Options().apply {
            inSampleSize = sample
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        var bitmap = resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, opts) }
            ?: throw EngineException("无法解码所选图片")
        var orientation = ExifInterface.ORIENTATION_NORMAL
        try {
            resolver.openInputStream(uri)?.use { stream ->
                orientation = ExifInterface(stream).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
            }
        } catch (_: Exception) {
        }
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.postScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.postRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.postRotate(270f)
                matrix.postScale(-1f, 1f)
            }
        }
        if (!matrix.isIdentity) {
            val rotated = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
            if (rotated != bitmap) {
                bitmap.recycle()
                bitmap = rotated
            }
        }
        val dir = activity.filesDir
        dir.listFiles()?.filter { it.name.startsWith("background_") && it.name.endsWith(".jpg") }?.forEach {
            try {
                it.delete()
            } catch (_: Exception) {
            }
        }
        val finalWidth = bitmap.width
        val finalHeight = bitmap.height
        val file = File(dir, "background_${System.currentTimeMillis()}.jpg")
        try {
            file.outputStream().use { out ->
                if (!bitmap.compress(Bitmap.CompressFormat.JPEG, 90, out)) throw EngineException("保存背景图失败")
            }
        } finally {
            bitmap.recycle()
        }
        return mapOf("path" to file.absolutePath, "width" to finalWidth, "height" to finalHeight)
    }

    // ---------------------------------------------------------------------
    // Share / open
    // ---------------------------------------------------------------------

    private fun shareFile(uriString: String, mime: String, title: String): Boolean {
        return try {
            val uri = Uri.parse(uriString)
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = mime.ifBlank { "application/octet-stream" }
                putExtra(Intent.EXTRA_STREAM, uri)
                clipData = ClipData.newUri(activity.contentResolver, "file", uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            activity.startActivity(Intent.createChooser(intent, title))
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun openFile(uriString: String, mime: String): Boolean {
        return try {
            val uri = Uri.parse(uriString)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, mime.ifBlank { "application/octet-stream" })
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            activity.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    companion object {
        private const val CHANNEL = "dev.zstify.app/native"
        private const val EVENT_CHANNEL = "dev.zstify.app/progress"
        private const val REQ_FILES = 4201
        private const val REQ_TREE = 4202
        private const val REQ_IMAGE = 4203
    }
}
