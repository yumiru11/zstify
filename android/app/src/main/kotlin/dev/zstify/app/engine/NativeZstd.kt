package dev.zstify.app.engine

/**
 * JNI bridge to the bundled official zstd 1.6.0 library (see cpp/zstify_engine.cpp).
 *
 * All bulk I/O happens in native code directly on file descriptors, so no
 * per-chunk Java byte[] copies or zstd-jni stream wrappers are involved.
 */
object NativeZstd {
    const val ERR_CANCELLED = -1
    const val ERR_ZSTD = -2
    const val ERR_IO = -3
    const val ERR_TAR = -4
    const val ERR_ARGS = -5
    const val ERR_SINK = -6

    init {
        System.loadLibrary("zstify_engine")
    }

    interface Sink {
        /**
         * Called for every TAR entry.
         * kind: 0 = regular file, 1 = directory, 2 = other (symlink etc.)
         * Returns an output fd (>= 0) for regular files, -1 to skip, or -2 to
         * abort the extraction because of an internal error.
         */
        fun onEntry(path: ByteArray, size: Long, kind: Int, mtime: Long): Int

        /** Called after the data of a regular file entry has been written to [fd]. */
        fun onEntryDone(fd: Int, bytesWritten: Long, ok: Boolean)
    }

    external fun nativeCreateCompressor(
        outFd: Int,
        level: Int,
        checksum: Boolean,
        threads: Int,
        ldm: Boolean,
        ldmWindowLog: Int,
        windowLog: Int,
        strategy: Int,
        hashLog: Int,
        chainLog: Int,
        searchLog: Int,
        minMatch: Int,
        targetLength: Int,
        pledgedSize: Long,
        tarMode: Boolean,
        dict: ByteArray?,
    ): Long

    external fun nativeCompressorAddDir(handle: Long, path: ByteArray, mtime: Long): Int
    external fun nativeCompressorAddFile(handle: Long, path: ByteArray, size: Long, mtime: Long, inFd: Int): Int
    external fun nativeCompressorFinish(handle: Long): Long
    external fun nativeCompressorProgress(handle: Long, out: LongArray)
    external fun nativeCompressorCancel(handle: Long)
    external fun nativeCompressorError(handle: Long): String
    external fun nativeDestroyCompressor(handle: Long)

    external fun nativeCreateExtractor(inFd: Int, dict: ByteArray?): Long
    external fun nativeExtractToFd(handle: Long, outFd: Int, maxBytes: Long): Long
    external fun nativeExtractTar(handle: Long, sink: Sink): Long
    external fun nativeExtractorProgress(handle: Long, out: LongArray)
    external fun nativeExtractorCancel(handle: Long)
    external fun nativeExtractorError(handle: Long): String
    external fun nativeDestroyExtractor(handle: Long)
}
