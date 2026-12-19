package dev.zstify.app.engine

import kotlin.math.floor
import kotlin.math.ln

data class ZstdFrameInfo(
    val validMagic: Boolean = false,
    val contentSizeKnown: Boolean = false,
    val contentSize: Long = -1L,
    val checksumFlag: Boolean = false,
    val dictId: Long = 0L,
    val windowSize: Long = -1L,
    val windowLog: Int = 0,
    val singleSegment: Boolean = false,
    val headerSize: Int = 0,
)

/** Parser for the Zstandard frame header (RFC 8878). Pure JVM, no native calls. */
object ZstdFrameParser {
    private const val ZSTD_MAGIC = 0xFD2FB528L

    fun parse(data: ByteArray, length: Int = data.size): ZstdFrameInfo {
        var pos = 0
        val limit = minOf(length, data.size)
        // Skip any leading skippable frames (magic 0x184D2A50..0x184D2A5F).
        while (pos + 8 <= limit) {
            val magic = readLe32(data, pos)
            if (magic in 0x184D2A50L..0x184D2A5FL) {
                val skipSize = readLe32(data, pos + 4)
                if (skipSize < 0 || pos + 8 + skipSize > limit) return ZstdFrameInfo(validMagic = false)
                pos += 8 + skipSize.toInt()
                continue
            }
            break
        }
        if (pos + 5 > limit) return ZstdFrameInfo(validMagic = false)
        val magic = readLe32(data, pos)
        if (magic != ZSTD_MAGIC) return ZstdFrameInfo(validMagic = false)
        val start = pos
        pos += 4
        val fhd = data[pos].toInt() and 0xFF
        pos++
        val fcsFlag = (fhd ushr 6) and 0x3
        val singleSegment = ((fhd ushr 5) and 0x1) == 1
        val reserved = (fhd ushr 3) and 0x1
        val checksum = ((fhd ushr 2) and 0x1) == 1
        val dictFlag = fhd and 0x3
        if (reserved != 0) return ZstdFrameInfo(validMagic = false)

        var windowSize = -1L
        var windowLog = 0
        if (!singleSegment) {
            if (pos >= limit) return ZstdFrameInfo(validMagic = false)
            val wd = data[pos].toInt() and 0xFF
            pos++
            val exponent = wd ushr 3
            val mantissa = wd and 0x7
            val base = 1L shl (10 + exponent)
            windowSize = base + (base / 8) * mantissa
            windowLog = if (windowSize > 0) floor(ln(windowSize.toDouble()) / ln(2.0)).toInt() else 0
        }
        val dictSize = when (dictFlag) {
            0 -> 0
            1 -> 1
            2 -> 2
            else -> 4
        }
        if (pos + dictSize > limit) return ZstdFrameInfo(validMagic = false)
        var dictId = 0L
        for (i in 0 until dictSize) {
            dictId = dictId or ((data[pos + i].toLong() and 0xFF) shl (8 * i))
        }
        pos += dictSize

        val fcsSize = when (fcsFlag) {
            0 -> if (singleSegment) 1 else 0
            1 -> 2
            2 -> 4
            else -> 8
        }
        var contentSizeKnown = false
        var contentSize = -1L
        if (fcsSize > 0) {
            if (pos + fcsSize > limit) return ZstdFrameInfo(validMagic = false)
            var v = 0L
            for (i in 0 until fcsSize) {
                v = v or ((data[pos + i].toLong() and 0xFF) shl (8 * i))
            }
            if (fcsSize == 2) v += 256
            if (v < 0) v = Long.MAX_VALUE
            contentSize = v
            contentSizeKnown = true
            pos += fcsSize
        }
        if (singleSegment) {
            windowSize = contentSizeKnown.takeIf { it }?.let { contentSize } ?: -1L
        }
        return ZstdFrameInfo(
            validMagic = true,
            contentSizeKnown = contentSizeKnown,
            contentSize = contentSize,
            checksumFlag = checksum,
            dictId = dictId,
            windowSize = windowSize,
            windowLog = windowLog,
            singleSegment = singleSegment,
            headerSize = pos - start,
        )
    }

    private fun readLe32(data: ByteArray, offset: Int): Long {
        return (data[offset].toLong() and 0xFF) or
            ((data[offset + 1].toLong() and 0xFF) shl 8) or
            ((data[offset + 2].toLong() and 0xFF) shl 16) or
            ((data[offset + 3].toLong() and 0xFF) shl 24)
    }
}
