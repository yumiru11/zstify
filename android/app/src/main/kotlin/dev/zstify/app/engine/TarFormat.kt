package dev.zstify.app.engine

import java.io.ByteArrayOutputStream
import java.io.EOFException
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.nio.charset.StandardCharsets

/**
 * Minimal, dependency-free POSIX ustar / PAX tar writer & reader.
 * Pure JVM code so it can be unit-tested without Android.
 */
data class TarEntry(
    val path: String,
    val size: Long,
    val isDirectory: Boolean,
    val isRegularFile: Boolean,
    val isSymlink: Boolean,
    val mode: Int,
    val mtime: Long,
    val typeFlag: Char,
)

class TarFormatException(message: String) : IOException(message)

class TarWriter(private val out: OutputStream) {
    private var paxCounter = 0

    fun writeDirectory(path: String, mtimeSeconds: Long, mode: Int = 0x1ED) {
        val clean = normalizePath(path, directory = true)
        writeHeader(clean, size = 0, mtime = mtimeSeconds, mode = mode, typeFlag = '5')
    }

    fun writeFile(path: String, size: Long, mtimeSeconds: Long, mode: Int = 0x1A4, input: InputStream) {
        require(size >= 0) { "negative size" }
        val clean = normalizePath(path, directory = false)
        writeHeader(clean, size = size, mtime = mtimeSeconds, mode = mode, typeFlag = '0')
        var left = size
        val buffer = ByteArray(64 * 1024)
        while (left > 0) {
            val want = minOf(left, buffer.size.toLong()).toInt()
            val read = input.read(buffer, 0, want)
            if (read < 0) throw EOFException("输入文件在写入归档时提前结束：$clean")
            out.write(buffer, 0, read)
            left -= read
        }
        writePadding(size)
    }

    fun writeEnd() {
        out.write(ByteArray(1024))
        out.flush()
    }

    private fun writeHeader(path: String, size: Long, mtime: Long, mode: Int, typeFlag: Char) {
        val utf8 = path.toByteArray(StandardCharsets.UTF_8)
        val needsPaxPath = utf8.size > 100
        val needsPaxSize = size > 8_589_934_591L
        val safeMtime = if (mtime < 0) 0 else mtime
        val pax = StringBuilder()
        if (needsPaxPath) pax.append(paxRecord("path", path))
        if (needsPaxSize) pax.append(paxRecord("size", size.toString()))
        if (pax.isNotEmpty()) {
            val data = pax.toString().toByteArray(StandardCharsets.UTF_8)
            paxCounter += 1
            val paxName = "PaxHeaders.0/${paxCounter.toString().padStart(6, '0')}"
            writeRawHeader(
                name = paxName,
                size = data.size.toLong(),
                mtime = safeMtime,
                mode = 0x1A4,
                typeFlag = 'x',
            )
            out.write(data)
            writePadding(data.size.toLong())
        }
        val headerName = if (needsPaxPath) "PaxEntry/${paxCounter.toString().padStart(6, '0')}" else path
        val headerSize = if (needsPaxSize) 0L else size
        writeRawHeader(headerName, headerSize, safeMtime, mode, typeFlag)
    }

    private fun writeRawHeader(name: String, size: Long, mtime: Long, mode: Int, typeFlag: Char) {
        val header = ByteArray(512)
        val nameBytes = name.toByteArray(StandardCharsets.UTF_8)
        System.arraycopy(nameBytes, 0, header, 0, minOf(nameBytes.size, 100))
        putOctal(header, 100, 8, mode.toLong())
        putOctal(header, 108, 8, 0)
        putOctal(header, 116, 8, 0)
        putOctal(header, 124, 12, size)
        putOctal(header, 136, 12, mtime)
        for (i in 148 until 156) header[i] = ' '.code.toByte()
        header[156] = typeFlag.code.toByte()
        val magic = "ustar\u0000".toByteArray(StandardCharsets.US_ASCII)
        System.arraycopy(magic, 0, header, 257, 6)
        header[263] = '0'.code.toByte()
        header[264] = '0'.code.toByte()
        putOctal(header, 329, 8, 0)
        putOctal(header, 337, 8, 0)
        var sum = 0
        for (b in header) sum += (b.toInt() and 0xFF)
        val chk = sum.toString(8).padStart(6, '0').toByteArray(StandardCharsets.US_ASCII)
        System.arraycopy(chk, 0, header, 148, 6)
        header[154] = 0
        header[155] = ' '.code.toByte()
        out.write(header)
    }

    private fun putOctal(header: ByteArray, offset: Int, length: Int, value: Long) {
        val digits = length - 1
        var v = value.coerceAtLeast(0)
        val buf = ByteArray(length)
        for (i in digits - 1 downTo 0) {
            buf[i] = ('0'.code + (v and 7).toInt()).toByte()
            v = v ushr 3
        }
        buf[digits] = 0
        System.arraycopy(buf, 0, header, offset, length)
    }

    private fun writePadding(size: Long) {
        val pad = ((512 - (size % 512)) % 512).toInt()
        if (pad > 0) out.write(ByteArray(pad))
    }

    private fun normalizePath(path: String, directory: Boolean): String {
        var p = path.replace('\\', '/')
        while (p.startsWith("./")) p = p.substring(2)
        p = p.trimStart('/')
        if (p.isEmpty()) p = "."
        if (directory) {
            if (!p.endsWith("/")) p += "/"
        } else {
            p = p.trimEnd('/')
            if (p.isEmpty()) p = "unnamed"
        }
        return p
    }

    private fun paxRecord(key: String, value: String): String {
        val body = " $key=$value\n".toByteArray(StandardCharsets.UTF_8).size
        var total = body + 1
        while (true) {
            val candidate = body + total.toString().length
            if (candidate == total) break
            total = candidate
        }
        return "$total $key=$value\n"
    }
}

class TarReader(private val input: InputStream) {
    private val header = ByteArray(512)
    private var remaining = 0L
    private var padding = 0
    private var consumed = true
    private var finished = false
    private var paxPath: String? = null
    private var paxSize: Long? = null
    private var paxMtime: Long? = null
    private var gnuLongName: String? = null

    val entryDataRemaining: Long get() = remaining

    /**
     * Returns the next entry. Any unread data of the previous entry is skipped automatically.
     * Returns null at the end of the archive.
     */
    fun nextEntry(): TarEntry? {
        if (finished) return null
        if (!consumed) skipData()
        while (true) {
            val got = readUpTo(header, 0, 512)
            if (got == 0) {
                finished = true
                return null
            }
            if (got < 512) throw TarFormatException("tar 头部不完整")
            if (header.all { it == 0.toByte() }) {
                finished = true
                return null
            }
            verifyChecksum(header)
            var name = readString(header, 0, 100)
            val prefix = readString(header, 345, 155)
            if (prefix.isNotEmpty()) name = "$prefix/$name"
            val mode = readOctal(header, 100, 8).toInt()
            var size = readOctal(header, 124, 12)
            val mtime = readOctal(header, 136, 12)
            val typeFlag = (header[156].toInt() and 0xFF).toChar()

            if (typeFlag == 'x' || typeFlag == 'g' || typeFlag == 'L' || typeFlag == 'K') {
                if (size > 1024 * 1024) throw TarFormatException("tar 扩展头过大")
                val data = ByteArray(size.toInt())
                readFully(data, 0, data.size)
                skipPadding(size)
                when (typeFlag) {
                    'x' -> parsePax(data, global = false)
                    'g' -> parsePax(data, global = true)
                    'L' -> gnuLongName = String(data, StandardCharsets.UTF_8).trimEnd('\u0000', '\n')
                    'K' -> Unit
                }
                continue
            }

            val finalPath = paxPath ?: gnuLongName ?: name
            val finalSize = paxSize ?: size
            val finalMtime = paxMtime ?: mtime
            paxPath = null
            paxSize = null
            paxMtime = null
            gnuLongName = null

            val isDir = typeFlag == '5' || finalPath.endsWith("/")
            val isRegular = typeFlag == '0' || typeFlag == '\u0000' || typeFlag == '7'
            val isSymlink = typeFlag == '2' || typeFlag == '1'
            remaining = finalSize.coerceAtLeast(0)
            padding = ((512 - (remaining % 512)) % 512).toInt()
            consumed = false
            if (!isRegular && remaining > 0) {
                // directory/link entries normally have no payload; consume any stray payload before returning
                skipData()
            }
            return TarEntry(
                path = finalPath,
                size = finalSize,
                isDirectory = isDir,
                isRegularFile = isRegular && !isDir,
                isSymlink = isSymlink,
                mode = mode,
                mtime = finalMtime,
                typeFlag = typeFlag,
            )
        }
    }

    /** Copies up to [maxBytes] of the current entry to [out]. Returns bytes copied. */
    fun copyData(out: OutputStream, maxBytes: Long = Long.MAX_VALUE, onChunk: ((Long) -> Unit)? = null): Long {
        var copied = 0L
        val buffer = ByteArray(64 * 1024)
        while (remaining > 0 && copied < maxBytes) {
            val want = minOf(remaining, buffer.size.toLong(), maxBytes - copied).toInt()
            val read = input.read(buffer, 0, want)
            if (read < 0) throw TarFormatException("tar 数据不完整")
            out.write(buffer, 0, read)
            remaining -= read
            copied += read
            onChunk?.invoke(copied)
        }
        if (remaining == 0L) consumePadding()
        return copied
    }

    /** Reads up to [maxBytes] of the current entry into memory, skipping the rest. */
    fun readData(maxBytes: Long): ByteArray {
        val cap = minOf(maxBytes, remaining, 16L * 1024 * 1024).toInt()
        val out = ByteArrayOutputStream(maxOf(cap, 0))
        val buffer = ByteArray(32 * 1024)
        var left = cap.toLong()
        while (left > 0 && remaining > 0) {
            val want = minOf(left, remaining, buffer.size.toLong()).toInt()
            val read = input.read(buffer, 0, want)
            if (read < 0) throw TarFormatException("tar 数据不完整")
            out.write(buffer, 0, read)
            remaining -= read
            left -= read
        }
        if (remaining > 0 || padding > 0) skipData()
        return out.toByteArray()
    }

    fun skipData() {
        if (consumed) return
        skipBytes(remaining)
        remaining = 0
        consumePadding()
    }

    fun close() {
        try {
            if (!consumed) skipData()
        } catch (_: Exception) {
        }
        try {
            input.close()
        } catch (_: Exception) {
        }
    }

    private fun consumePadding() {
        if (!consumed) {
            if (padding > 0) {
                skipBytes(padding.toLong())
                padding = 0
            }
            consumed = true
        }
    }

    private fun skipPadding(size: Long) {
        val pad = ((512 - (size % 512)) % 512).toInt()
        if (pad > 0) skipBytes(pad.toLong())
    }

    private fun skipBytes(count: Long) {
        var left = count
        val buffer = ByteArray(16 * 1024)
        while (left > 0) {
            val want = minOf(left, buffer.size.toLong()).toInt()
            val read = input.read(buffer, 0, want)
            if (read < 0) throw TarFormatException("tar 数据不完整")
            left -= read
        }
    }

    private fun readFully(target: ByteArray, offset: Int, length: Int) {
        val got = readUpTo(target, offset, length)
        if (got < length) throw TarFormatException("tar 数据不完整")
    }

    private fun readUpTo(target: ByteArray, offset: Int, length: Int): Int {
        var total = 0
        while (total < length) {
            val read = input.read(target, offset + total, length - total)
            if (read < 0) break
            if (read == 0) continue
            total += read
        }
        return total
    }

    private fun parsePax(data: ByteArray, global: Boolean) {
        var pos = 0
        while (pos < data.size) {
            var sp = pos
            while (sp < data.size && data[sp] != ' '.code.toByte()) sp++
            if (sp >= data.size) break
            val lenStr = String(data, pos, sp - pos, StandardCharsets.US_ASCII)
            val len = lenStr.toIntOrNull() ?: break
            if (len <= 0 || pos + len > data.size) break
            var end = pos + len
            if (end > pos && data[end - 1] == '\n'.code.toByte()) end--
            val record = String(data, sp + 1, end - (sp + 1), StandardCharsets.UTF_8)
            val eq = record.indexOf('=')
            if (eq > 0) {
                val key = record.substring(0, eq)
                val value = record.substring(eq + 1)
                when (key) {
                    "path" -> if (!global) paxPath = value
                    "size" -> value.toLongOrNull()?.let { if (!global) paxSize = it }
                    "mtime" -> value.toDoubleOrNull()?.let { if (!global) paxMtime = it.toLong() }
                }
            }
            pos += len
        }
    }

    private fun verifyChecksum(h: ByteArray) {
        val stored = readOctal(h, 148, 8)
        var unsigned = 0
        var signed = 0
        for (i in h.indices) {
            val b = if (i in 148..155) ' '.code.toByte() else h[i]
            unsigned += (b.toInt() and 0xFF)
            signed += b.toInt()
        }
        if (stored != unsigned.toLong() && stored != signed.toLong()) {
            throw TarFormatException("tar 头部校验和错误")
        }
    }

    private fun readString(h: ByteArray, offset: Int, length: Int): String {
        var end = offset
        val max = offset + length
        while (end < max && h[end] != 0.toByte()) end++
        return String(h, offset, end - offset, StandardCharsets.UTF_8).trimEnd('\u0000')
    }

    private fun readOctal(h: ByteArray, offset: Int, length: Int): Long {
        if ((h[offset].toInt() and 0x80) != 0) {
            // GNU base-256 encoding (positive values only)
            var value = 0L
            for (i in 1 until length) {
                value = (value shl 8) or (h[offset + i].toLong() and 0xFF)
            }
            return value
        }
        var start = offset
        val max = offset + length
        while (start < max && (h[start] == 0.toByte() || h[start] == ' '.code.toByte())) start++
        var end = start
        while (end < max && h[end] >= '0'.code.toByte() && h[end] <= '7'.code.toByte()) end++
        if (end == start) return 0
        var value = 0L
        for (i in start until end) {
            value = (value shl 3) + (h[i] - '0'.code.toByte())
        }
        return value
    }
}

/**
 * Turns an archive entry path into safe relative segments.
 * Returns null when the path attempts to escape the destination or is absolute.
 */
fun sanitizeTarPath(raw: String): List<String>? {
    var p = raw.replace('\\', '/')
    if (p.startsWith("/")) return null
    if (p.length >= 2 && p[1] == ':') return null
    val segments = ArrayList<String>()
    for (part in p.split('/')) {
        if (part.isEmpty() || part == ".") continue
        if (part == "..") {
            if (segments.isEmpty()) return null
            segments.removeAt(segments.size - 1)
            continue
        }
        if (part.indexOf('\u0000') >= 0) return null
        segments.add(part)
    }
    return segments
}
