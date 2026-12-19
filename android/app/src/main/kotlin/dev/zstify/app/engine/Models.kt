package dev.zstify.app.engine

import java.util.concurrent.atomic.AtomicBoolean

class EngineException(message: String) : Exception(message)
class CancelledException : Exception("已取消")

data class CompressOptions(
    val level: Int = 3,
    val checksum: Boolean = true,
    val threads: Int = 1,
    val ldm: Boolean = false,
    val ldmWindowLog: Int = 27,
    val windowLog: Int = 0,
    val strategy: Int = 0,
    val hashLog: Int = 0,
    val chainLog: Int = 0,
    val searchLog: Int = 0,
    val minMatch: Int = 0,
    val targetLength: Int = 0,
    val includeHidden: Boolean = true,
    val dictionaryUri: String? = null,
) {
    companion object {
        fun fromMap(map: Map<String, Any?>?): CompressOptions {
            if (map == null) return CompressOptions()
            fun int(key: String, def: Int): Int = (map[key] as? Number)?.toInt() ?: def
            fun bool(key: String, def: Boolean): Boolean = map[key] as? Boolean ?: def
            return CompressOptions(
                level = int("level", 3).coerceIn(1, 22),
                checksum = bool("checksum", true),
                threads = int("threads", 1).coerceIn(1, 8),
                ldm = bool("ldm", false),
                ldmWindowLog = int("ldmWindowLog", 27).coerceIn(20, 27),
                windowLog = int("windowLog", 0).let { if (it in 10..27) it else 0 },
                strategy = int("strategy", 0).let { if (it in 1..9) it else 0 },
                hashLog = int("hashLog", 0).let { if (it in 6..30) it else 0 },
                chainLog = int("chainLog", 0).let { if (it in 6..30) it else 0 },
                searchLog = int("searchLog", 0).let { if (it in 1..30) it else 0 },
                minMatch = int("minMatch", 0).let { if (it in 3..7) it else 0 },
                targetLength = int("targetLength", 0).let { if (it in 1..131072) it else 0 },
                includeHidden = bool("includeHidden", true),
                dictionaryUri = (map["dictionaryUri"] as? String)?.takeIf { it.isNotBlank() },
            )
        }
    }
}

data class ExtractOptions(
    val conflict: String = "rename",
    val dictionaryUri: String? = null,
) {
    companion object {
        fun fromMap(map: Map<String, Any?>?): ExtractOptions {
            val conflict = (map?.get("conflict") as? String)?.takeIf { it in setOf("rename", "overwrite", "skip") } ?: "rename"
            return ExtractOptions(
                conflict = conflict,
                dictionaryUri = (map?.get("dictionaryUri") as? String)?.takeIf { it.isNotBlank() },
            )
        }
    }
}

/** Tracks progress and cancellation for one long-running native operation. */
class TaskContext(
    val taskId: String,
    val operation: String,
    private val sink: (Map<String, Any?>) -> Unit,
) {
    val cancelled = AtomicBoolean(false)
    @Volatile
    private var totalBytes = 0L
    private var processedBytes = 0L
    @Volatile
    private var outputBytes = 0L
    @Volatile
    private var currentName = ""
    private var startNanos = System.nanoTime()
    private var lastEmitNanos = 0L

    fun begin(total: Long) {
        totalBytes = total.coerceAtLeast(0)
        processedBytes = 0
        outputBytes = 0
        startNanos = System.nanoTime()
        lastEmitNanos = 0
    }

    fun setCurrentName(name: String) {
        currentName = name
    }

    fun addProcessed(delta: Long, name: String? = null) {
        processedBytes += delta
        if (name != null) currentName = name
        emitThrottled(false)
    }

    fun setOutputBytes(value: Long) {
        outputBytes = value
    }

    /** Adds bytes discovered after the initial scan (for example unknown-size files). */
    @Synchronized
    fun addTotal(delta: Long) {
        if (delta > 0) totalBytes += delta
    }

    /** Called from the native progress poller thread. */
    @Synchronized
    fun updateNative(processed: Long, output: Long) {
        if (processed > processedBytes) processedBytes = processed
        outputBytes = output
        emitThrottled(false)
    }

    /** Marks all input as consumed before the final flush / close phase. */
    @Synchronized
    fun finishInput() {
        if (totalBytes > 0) processedBytes = totalBytes
    }

    @Synchronized
    fun emit(phase: String, force: Boolean = true) {
        if (!force) return
        emitInternal(phase)
    }

    @Synchronized
    fun emitIndeterminate(phase: String) {
        sink(
            mapOf(
                "taskId" to taskId,
                "operation" to operation,
                "phase" to phase,
                "processedBytes" to processedBytes,
                "totalBytes" to totalBytes,
                "percent" to null,
                "speedBps" to 0.0,
                "etaMs" to null,
                "currentName" to currentName,
                "outputBytes" to outputBytes,
            ),
        )
        lastEmitNanos = System.nanoTime()
    }

    fun checkCancelled() {
        if (cancelled.get()) throw CancelledException()
    }

    fun cancel() {
        cancelled.set(true)
    }

    @Synchronized
    private fun emitThrottled(force: Boolean) {
        val now = System.nanoTime()
        if (force || now - lastEmitNanos >= 90_000_000L) {
            emitInternal("running")
            lastEmitNanos = now
        }
    }

    private fun emitInternal(phase: String) {
        val elapsedSec = ((System.nanoTime() - startNanos).coerceAtLeast(1L)) / 1_000_000_000.0
        val speed = if (elapsedSec > 0) processedBytes / elapsedSec else 0.0
        val percent = if (totalBytes > 0) (processedBytes.toDouble() / totalBytes.toDouble()).coerceIn(0.0, 1.0) else null
        val etaMs = if (speed > 1.0 && totalBytes > processedBytes) ((totalBytes - processedBytes) / speed * 1000.0).toLong() else null
        sink(
            mapOf(
                "taskId" to taskId,
                "operation" to operation,
                "phase" to phase,
                "processedBytes" to processedBytes,
                "totalBytes" to totalBytes,
                "percent" to percent,
                "speedBps" to speed,
                "etaMs" to etaMs,
                "currentName" to currentName,
                "outputBytes" to outputBytes,
            ),
        )
    }
}
