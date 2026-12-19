#include <jni.h>

#define ZSTD_STATIC_LINKING_ONLY
#include <zstd.h>

#include <algorithm>
#include <atomic>
#include <cerrno>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

#include <unistd.h>

namespace {

constexpr jint ERR_OK = 0;
constexpr jint ERR_CANCELLED = -1;
constexpr jint ERR_ZSTD = -2;
constexpr jint ERR_IO = -3;
constexpr jint ERR_TAR = -4;
constexpr jint ERR_ARGS = -5;
constexpr jint ERR_SINK = -6;

constexpr size_t BUF_SIZE = 256 * 1024;
constexpr size_t TAR_BLOCK = 512;
constexpr long long MAX_PAX_SIZE = 1024 * 1024;
constexpr long long MAX_OCTAL_SIZE = 8589934591LL; // 8 GiB - 1

void setErr(char* dst, const char* msg) {
    if (dst) {
        std::snprintf(dst, 256, "%s", msg ? msg : "");
    }
}

ssize_t readSome(int fd, void* buf, size_t cap) {
    while (true) {
        ssize_t n = ::read(fd, buf, cap);
        if (n < 0 && errno == EINTR) continue;
        return n;
    }
}

bool writeAll(int fd, const void* data, size_t len) {
    const char* p = static_cast<const char*>(data);
    while (len > 0) {
        ssize_t n = ::write(fd, p, len);
        if (n < 0) {
            if (errno == EINTR) continue;
            return false;
        }
        if (n == 0) return false;
        p += n;
        len -= static_cast<size_t>(n);
    }
    return true;
}

// ---------------------------------------------------------------------------
// TAR helpers (POSIX ustar + PAX, compatible with TarFormat.kt)
// ---------------------------------------------------------------------------

std::string normalizeTarPath(const std::string& input, bool directory) {
    std::string p = input;
    for (char& c : p) {
        if (c == '\\') c = '/';
    }
    while (p.rfind("./", 0) == 0) p.erase(0, 2);
    size_t first = p.find_first_not_of('/');
    p = first == std::string::npos ? "" : p.substr(first);
    if (p.empty()) p = ".";
    if (directory) {
        if (p.back() != '/') p.push_back('/');
    } else {
        while (!p.empty() && p.back() == '/') p.pop_back();
        if (p.empty()) p = "unnamed";
    }
    return p;
}

std::string paxRecord(const std::string& key, const std::string& value) {
    std::string body = " " + key + "=" + value + "\n";
    long long total = static_cast<long long>(body.size()) + 1;
    while (true) {
        long long candidate = static_cast<long long>(body.size()) + static_cast<long long>(std::to_string(total).size());
        if (candidate == total) break;
        total = candidate;
    }
    return std::to_string(total) + body;
}

void putOctal(char* header, int offset, int length, long long value) {
    int digits = length - 1;
    unsigned long long v = value > 0 ? static_cast<unsigned long long>(value) : 0ULL;
    char buf[16];
    for (int i = 0; i < length; ++i) buf[i] = 0;
    for (int i = digits - 1; i >= 0; --i) {
        buf[i] = static_cast<char>('0' + (v & 7ULL));
        v >>= 3;
    }
    buf[digits] = 0;
    std::memcpy(header + offset, buf, static_cast<size_t>(length));
}

bool readOctal(const char* h, int offset, int length, long long* out) {
    if ((static_cast<unsigned char>(h[offset]) & 0x80) != 0) {
        unsigned long long value = 0;
        for (int i = 1; i < length; ++i) {
            value = (value << 8) | static_cast<unsigned char>(h[offset + i]);
        }
        *out = static_cast<long long>(value);
        return true;
    }
    int start = offset;
    int max = offset + length;
    while (start < max && (h[start] == 0 || h[start] == ' ')) start++;
    int end = start;
    while (end < max && h[end] >= '0' && h[end] <= '7') end++;
    if (end == start) {
        *out = 0;
        return true;
    }
    unsigned long long value = 0;
    for (int i = start; i < end; ++i) {
        value = (value << 3) + static_cast<unsigned long long>(h[i] - '0');
    }
    *out = static_cast<long long>(value);
    return true;
}

std::string readTarString(const char* h, int offset, int length) {
    int end = offset;
    int max = offset + length;
    while (end < max && h[end] != 0) end++;
    std::string s(h + offset, static_cast<size_t>(end - offset));
    while (!s.empty() && s.back() == '\0') s.pop_back();
    return s;
}

// ---------------------------------------------------------------------------
// Compressor
// ---------------------------------------------------------------------------

struct Compressor {
    int outFd = -1;
    ZSTD_CCtx* cctx = nullptr;
    std::vector<char> outBuf;
    std::vector<char> inBuf;
    std::atomic<long long> processed{0};
    std::atomic<long long> outputBytes{0};
    std::atomic<bool> cancel{false};
    bool tarMode = false;
    bool finished = false;
    int paxCounter = 0;
    char err[256] = {0};
};

int compFeed(Compressor* c, const void* data, size_t len) {
    ZSTD_inBuffer in = {data, len, 0};
    while (in.pos < in.size) {
        if (c->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        ZSTD_outBuffer out = {c->outBuf.data(), c->outBuf.size(), 0};
        size_t ret = ZSTD_compressStream2(c->cctx, &out, &in, ZSTD_e_continue);
        if (ZSTD_isError(ret)) {
            char msg[220];
            std::snprintf(msg, sizeof(msg), "feed: %s (ret=%zu in=%zu/%zu out=%zu)", ZSTD_getErrorName(ret), ret, in.pos, in.size, out.pos);
            setErr(c->err, msg);
            return ERR_ZSTD;
        }
        if (out.pos > 0) {
            if (!writeAll(c->outFd, c->outBuf.data(), out.pos)) {
                setErr(c->err, "写入输出文件失败");
                return ERR_IO;
            }
            c->outputBytes.fetch_add(static_cast<long long>(out.pos), std::memory_order_relaxed);
        }
        if (out.pos == 0 && in.pos < in.size && ret == 0) {
            // Zstd guarantees progress, but guard against a stuck stream.
            if (c->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        }
    }
    return ERR_OK;
}

int compWritePadding(Compressor* c, long long size) {
    int pad = static_cast<int>((TAR_BLOCK - (size % TAR_BLOCK)) % TAR_BLOCK);
    if (pad <= 0) return ERR_OK;
    static const char zeros[TAR_BLOCK] = {0};
    return compFeed(c, zeros, static_cast<size_t>(pad));
}

int compWriteRawHeader(Compressor* c, const std::string& name, long long size, long long mtime, int mode, char typeFlag) {
    char header[TAR_BLOCK];
    std::memset(header, 0, sizeof(header));
    size_t nameLen = std::min(name.size(), static_cast<size_t>(100));
    std::memcpy(header, name.data(), nameLen);
    putOctal(header, 100, 8, mode);
    putOctal(header, 108, 8, 0);
    putOctal(header, 116, 8, 0);
    putOctal(header, 124, 12, size);
    putOctal(header, 136, 12, mtime);
    for (int i = 148; i < 156; ++i) header[i] = ' ';
    header[156] = typeFlag;
    const char magic[6] = {'u', 's', 't', 'a', 'r', '\0'};
    std::memcpy(header + 257, magic, 6);
    header[263] = '0';
    header[264] = '0';
    putOctal(header, 329, 8, 0);
    putOctal(header, 337, 8, 0);
    unsigned long long sum = 0;
    for (size_t i = 0; i < TAR_BLOCK; ++i) sum += static_cast<unsigned char>(header[i]);
    char chk[8];
    std::snprintf(chk, sizeof(chk), "%06llo", sum & 0777777ULL);
    std::memcpy(header + 148, chk, 6);
    header[154] = 0;
    header[155] = ' ';
    return compFeed(c, header, TAR_BLOCK);
}

int compWriteHeader(Compressor* c, const std::string& rawPath, long long size, long long mtime, int mode, char typeFlag) {
    std::string path = normalizeTarPath(rawPath, typeFlag == '5');
    bool needsPaxPath = path.size() > 100;
    bool needsPaxSize = size > MAX_OCTAL_SIZE;
    std::string pax;
    if (needsPaxPath) pax += paxRecord("path", path);
    if (needsPaxSize) pax += paxRecord("size", std::to_string(size));
    if (!pax.empty()) {
        c->paxCounter += 1;
        char paxName[64];
        std::snprintf(paxName, sizeof(paxName), "PaxHeaders.0/%06d", c->paxCounter);
        int rc = compWriteRawHeader(c, paxName, static_cast<long long>(pax.size()), mtime, 0644, 'x');
        if (rc != ERR_OK) return rc;
        rc = compFeed(c, pax.data(), pax.size());
        if (rc != ERR_OK) return rc;
        rc = compWritePadding(c, static_cast<long long>(pax.size()));
        if (rc != ERR_OK) return rc;
    }
    std::string headerName;
    if (needsPaxPath) {
        char buf[64];
        std::snprintf(buf, sizeof(buf), "PaxEntry/%06d", c->paxCounter);
        headerName = buf;
    } else {
        headerName = path;
    }
    long long headerSize = needsPaxSize ? 0 : size;
    return compWriteRawHeader(c, headerName, headerSize, mtime, mode, typeFlag);
}

int compStreamFile(Compressor* c, long long size, int inFd) {
    long long left = size;
    while (left > 0) {
        if (c->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        size_t want = static_cast<size_t>(std::min<long long>(left, static_cast<long long>(c->inBuf.size())));
        ssize_t n = readSome(inFd, c->inBuf.data(), want);
        if (n < 0) {
            setErr(c->err, "读取输入文件失败");
            return ERR_IO;
        }
        if (n == 0) {
            setErr(c->err, "输入文件在写入归档时提前结束");
            return ERR_IO;
        }
        int rc = compFeed(c, c->inBuf.data(), static_cast<size_t>(n));
        if (rc != ERR_OK) return rc;
        c->processed.fetch_add(n, std::memory_order_relaxed);
        left -= n;
    }
    return ERR_OK;
}

int compEndFrame(Compressor* c) {
    if (c->finished) return ERR_OK;
    ZSTD_inBuffer empty = {nullptr, 0, 0};
    size_t ret = 1;
    while (ret != 0) {
        if (c->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        ZSTD_outBuffer out = {c->outBuf.data(), c->outBuf.size(), 0};
        ret = ZSTD_compressStream2(c->cctx, &out, &empty, ZSTD_e_end);
        if (ZSTD_isError(ret)) {
            char msg[220];
            std::snprintf(msg, sizeof(msg), "end: %s (ret=%zu out=%zu)", ZSTD_getErrorName(ret), ret, out.pos);
            setErr(c->err, msg);
            return ERR_ZSTD;
        }
        if (out.pos > 0) {
            if (!writeAll(c->outFd, c->outBuf.data(), out.pos)) {
                setErr(c->err, "写入输出文件失败");
                return ERR_IO;
            }
            c->outputBytes.fetch_add(static_cast<long long>(out.pos), std::memory_order_relaxed);
        }
    }
    c->finished = true;
    return ERR_OK;
}

// ---------------------------------------------------------------------------
// Extractor
// ---------------------------------------------------------------------------

struct Extractor {
    int inFd = -1;
    ZSTD_DCtx* dctx = nullptr;
    std::vector<char> inBuf;
    std::vector<char> ioBuf;
    ZSTD_inBuffer zin = {nullptr, 0, 0};
    std::atomic<long long> compressedRead{0};
    std::atomic<long long> outputBytes{0};
    std::atomic<bool> cancel{false};
    bool eofInput = false;
    bool frameFinished = false;
    bool anyFrame = false;
    char err[256] = {0};
};

// Returns ERR_OK and sets *outLen (0 means clean EOF), or a negative error code.
int readDecomp(Extractor* e, char* dst, size_t cap, size_t* outLen) {
    *outLen = 0;
    if (cap == 0) return ERR_OK;
    ZSTD_outBuffer out = {dst, cap, 0};
    while (out.pos == 0) {
        if (e->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        if (e->zin.pos == e->zin.size) {
            if (e->eofInput) {
                if (e->frameFinished) return ERR_OK;
                setErr(e->err, "压缩数据不完整");
                return ERR_ZSTD;
            }
            ssize_t n = readSome(e->inFd, e->inBuf.data(), e->inBuf.size());
            if (n < 0) {
                setErr(e->err, "读取压缩文件失败");
                return ERR_IO;
            }
            if (n == 0) {
                e->eofInput = true;
                if (!e->anyFrame) {
                    setErr(e->err, "压缩文件为空或已截断");
                    return ERR_ZSTD;
                }
                if (e->frameFinished) return ERR_OK;
                setErr(e->err, "压缩数据不完整");
                return ERR_ZSTD;
            }
            e->compressedRead.fetch_add(n, std::memory_order_relaxed);
            e->zin = {e->inBuf.data(), static_cast<size_t>(n), 0};
        }
        ZSTD_inBuffer in = e->zin;
        size_t ret = ZSTD_decompressStream(e->dctx, &out, &in);
        e->zin = in;
        if (ZSTD_isError(ret)) {
            setErr(e->err, ZSTD_getErrorName(ret));
            return ERR_ZSTD;
        }
        if (ret == 0) {
            e->frameFinished = true;
            e->anyFrame = true;
            if (out.pos > 0) break;
            if (e->eofInput && e->zin.pos == e->zin.size) return ERR_OK;
            continue;
        } else {
            e->frameFinished = false;
            e->anyFrame = true;
        }
        if (out.pos > 0) break;
        if (e->eofInput && e->zin.pos == e->zin.size) {
            setErr(e->err, "压缩数据不完整");
            return ERR_ZSTD;
        }
    }
    *outLen = out.pos;
    if (out.pos > 0) {
        e->outputBytes.fetch_add(static_cast<long long>(out.pos), std::memory_order_relaxed);
    }
    return ERR_OK;
}

int readExact(Extractor* e, char* dst, size_t len, size_t* totalRead) {
    size_t gotTotal = 0;
    while (gotTotal < len) {
        size_t got = 0;
        int rc = readDecomp(e, dst + gotTotal, len - gotTotal, &got);
        if (rc != ERR_OK) return rc;
        if (got == 0) break;
        gotTotal += got;
    }
    if (totalRead) *totalRead = gotTotal;
    return ERR_OK;
}

int skipBytes(Extractor* e, long long count) {
    long long left = count;
    while (left > 0) {
        if (e->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        size_t want = static_cast<size_t>(std::min<long long>(left, static_cast<long long>(e->ioBuf.size())));
        size_t got = 0;
        int rc = readDecomp(e, e->ioBuf.data(), want, &got);
        if (rc != ERR_OK) return rc;
        if (got == 0) {
            setErr(e->err, "tar 数据不完整");
            return ERR_TAR;
        }
        left -= got;
    }
    return ERR_OK;
}

int drainStream(Extractor* e) {
    while (true) {
        if (e->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        size_t got = 0;
        int rc = readDecomp(e, e->ioBuf.data(), e->ioBuf.size(), &got);
        if (rc != ERR_OK) return rc;
        if (got == 0) return ERR_OK;
    }
}

struct SinkCtx {
    JNIEnv* env = nullptr;
    jobject sink = nullptr;
    jmethodID openEntry = nullptr;
    jmethodID entryDone = nullptr;
    bool failed = false;
};

int callOpenEntry(SinkCtx* s, const std::string& path, long long size, int kind, long long mtime, jint* outFd) {
    jbyteArray arr = s->env->NewByteArray(static_cast<jsize>(path.size()));
    if (!arr) return ERR_SINK;
    if (!path.empty()) {
        s->env->SetByteArrayRegion(arr, 0, static_cast<jsize>(path.size()), reinterpret_cast<const jbyte*>(path.data()));
    }
    jint fd = s->env->CallIntMethod(s->sink, s->openEntry, arr, static_cast<jlong>(size), static_cast<jint>(kind), static_cast<jlong>(mtime));
    s->env->DeleteLocalRef(arr);
    if (s->env->ExceptionCheck()) {
        s->env->ExceptionClear();
        s->failed = true;
        return ERR_SINK;
    }
    if (fd == -2) {
        s->failed = true;
        return ERR_SINK;
    }
    *outFd = fd;
    return ERR_OK;
}

void callEntryDone(SinkCtx* s, int fd, long long bytes, bool ok) {
    if (fd < 0) return;
    s->env->CallVoidMethod(s->sink, s->entryDone, static_cast<jint>(fd), static_cast<jlong>(bytes), static_cast<jboolean>(ok));
    if (s->env->ExceptionCheck()) {
        s->env->ExceptionClear();
        s->failed = true;
    }
}

int extractToFdImpl(Extractor* e, int outFd, long long maxBytes) {
    long long total = 0;
    while (true) {
        if (e->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        size_t want = e->ioBuf.size();
        if (maxBytes >= 0) {
            if (total >= maxBytes) break;
            want = static_cast<size_t>(std::min<long long>(static_cast<long long>(want), maxBytes - total));
        }
        size_t got = 0;
        int rc = readDecomp(e, e->ioBuf.data(), want, &got);
        if (rc != ERR_OK) return rc;
        if (got == 0) break;
        if (!writeAll(outFd, e->ioBuf.data(), got)) {
            setErr(e->err, "写入输出文件失败");
            return ERR_IO;
        }
        total += static_cast<long long>(got);
    }
    return ERR_OK;
}

bool parsePaxRecord(const std::string& data, std::string& paxPath, long long& paxSize, bool& hasSize, long long& paxMtime, bool& hasMtime) {
    size_t pos = 0;
    while (pos < data.size()) {
        size_t sp = pos;
        while (sp < data.size() && data[sp] != ' ') sp++;
        if (sp >= data.size()) break;
        std::string lenStr = data.substr(pos, sp - pos);
        long long len = 0;
        try {
            len = std::stoll(lenStr);
        } catch (...) {
            break;
        }
        if (len <= 0 || pos + static_cast<size_t>(len) > data.size()) break;
        size_t end = pos + static_cast<size_t>(len);
        if (end > pos && data[end - 1] == '\n') end--;
        std::string record = data.substr(sp + 1, end - (sp + 1));
        size_t eq = record.find('=');
        if (eq != std::string::npos) {
            std::string key = record.substr(0, eq);
            std::string value = record.substr(eq + 1);
            if (key == "path") {
                paxPath = value;
            } else if (key == "size") {
                try {
                    paxSize = std::stoll(value);
                    hasSize = true;
                } catch (...) {
                }
            } else if (key == "mtime") {
                try {
                    paxMtime = static_cast<long long>(std::stod(value));
                    hasMtime = true;
                } catch (...) {
                }
            }
        }
        pos += static_cast<size_t>(len);
    }
    return true;
}

int verifyTarChecksum(const char* h) {
    long long stored = 0;
    readOctal(h, 148, 8, &stored);
    long long unsignedSum = 0;
    long long signedSum = 0;
    for (int i = 0; i < 512; ++i) {
        char b = (i >= 148 && i < 156) ? ' ' : h[i];
        unsignedSum += static_cast<unsigned char>(b);
        signedSum += static_cast<signed char>(b);
    }
    if (stored != unsignedSum && stored != signedSum) {
        return ERR_TAR;
    }
    return ERR_OK;
}

int extractTarImpl(Extractor* e, SinkCtx* sink) {
    char header[TAR_BLOCK];
    std::string paxPath;
    std::string gnuLongName;
    long long paxSize = 0;
    bool hasPaxSize = false;
    long long paxMtime = 0;
    bool hasPaxMtime = false;

    while (true) {
        if (e->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
        size_t got = 0;
        int rc = readExact(e, header, TAR_BLOCK, &got);
        if (rc != ERR_OK) return rc;
        if (got == 0) break;
        if (got < TAR_BLOCK) {
            setErr(e->err, "tar 头部不完整");
            return ERR_TAR;
        }
        bool allZero = true;
        for (size_t i = 0; i < TAR_BLOCK; ++i) {
            if (header[i] != 0) {
                allZero = false;
                break;
            }
        }
        if (allZero) break;
        if (verifyTarChecksum(header) != ERR_OK) {
            setErr(e->err, "tar 头部校验和错误");
            return ERR_TAR;
        }
        std::string name = readTarString(header, 0, 100);
        std::string prefix = readTarString(header, 345, 155);
        if (!prefix.empty()) name = prefix + "/" + name;
        long long mode = 0;
        long long size = 0;
        long long mtime = 0;
        readOctal(header, 100, 8, &mode);
        readOctal(header, 124, 12, &size);
        readOctal(header, 136, 12, &mtime);
        char typeFlag = header[156];

        if (typeFlag == 'x' || typeFlag == 'g' || typeFlag == 'L' || typeFlag == 'K') {
            if (size < 0 || size > MAX_PAX_SIZE) {
                setErr(e->err, "tar 扩展头过大");
                return ERR_TAR;
            }
            std::string data(static_cast<size_t>(size), '\0');
            if (size > 0) {
                size_t pgot = 0;
                rc = readExact(e, data.data(), static_cast<size_t>(size), &pgot);
                if (rc != ERR_OK) return rc;
                if (pgot < static_cast<size_t>(size)) {
                    setErr(e->err, "tar 扩展头不完整");
                    return ERR_TAR;
                }
            }
            long long pad = (TAR_BLOCK - (size % TAR_BLOCK)) % TAR_BLOCK;
            if (pad > 0) {
                rc = skipBytes(e, pad);
                if (rc != ERR_OK) return rc;
            }
            if (typeFlag == 'x') {
                parsePaxRecord(data, paxPath, paxSize, hasPaxSize, paxMtime, hasPaxMtime);
            } else if (typeFlag == 'L') {
                while (!data.empty() && (data.back() == '\0' || data.back() == '\n')) data.pop_back();
                gnuLongName = data;
            }
            continue;
        }

        std::string finalPath = !paxPath.empty() ? paxPath : (!gnuLongName.empty() ? gnuLongName : name);
        long long finalSize = hasPaxSize ? paxSize : size;
        long long finalMtime = hasPaxMtime ? paxMtime : mtime;
        paxPath.clear();
        gnuLongName.clear();
        hasPaxSize = false;
        hasPaxMtime = false;
        if (finalSize < 0) finalSize = 0;

        bool isDir = typeFlag == '5' || (!finalPath.empty() && finalPath.back() == '/');
        bool isRegular = typeFlag == '0' || typeFlag == '\0' || typeFlag == '7';
        long long remaining = finalSize;
        long long padding = (TAR_BLOCK - (remaining % TAR_BLOCK)) % TAR_BLOCK;

        if (isDir) {
            jint fd = -1;
            rc = callOpenEntry(sink, finalPath, 0, 1, finalMtime, &fd);
            if (rc != ERR_OK) return rc;
            if (remaining > 0) {
                rc = skipBytes(e, remaining + padding);
                if (rc != ERR_OK) return rc;
            }
            continue;
        }

        if (isRegular) {
            jint fd = -1;
            rc = callOpenEntry(sink, finalPath, finalSize, 0, finalMtime, &fd);
            if (rc != ERR_OK) return rc;
            if (fd >= 0) {
                long long written = 0;
                bool ok = true;
                while (remaining > 0) {
                    if (e->cancel.load(std::memory_order_relaxed)) {
                        callEntryDone(sink, fd, written, false);
                        return ERR_CANCELLED;
                    }
                    size_t want = static_cast<size_t>(std::min<long long>(remaining, static_cast<long long>(e->ioBuf.size())));
                    size_t chunk = 0;
                    rc = readDecomp(e, e->ioBuf.data(), want, &chunk);
                    if (rc != ERR_OK) {
                        callEntryDone(sink, fd, written, false);
                        return rc;
                    }
                    if (chunk == 0) {
                        setErr(e->err, "tar 数据不完整");
                        callEntryDone(sink, fd, written, false);
                        return ERR_TAR;
                    }
                    if (!writeAll(fd, e->ioBuf.data(), chunk)) {
                        setErr(e->err, "写入解压文件失败");
                        callEntryDone(sink, fd, written, false);
                        return ERR_IO;
                    }
                    remaining -= static_cast<long long>(chunk);
                    written += static_cast<long long>(chunk);
                }
                if (padding > 0) {
                    rc = skipBytes(e, padding);
                    if (rc != ERR_OK) {
                        callEntryDone(sink, fd, written, false);
                        return rc;
                    }
                }
                callEntryDone(sink, fd, written, ok);
                if (sink->failed) return ERR_SINK;
            } else {
                if (remaining > 0) {
                    rc = skipBytes(e, remaining);
                    if (rc != ERR_OK) return rc;
                }
                if (padding > 0) {
                    rc = skipBytes(e, padding);
                    if (rc != ERR_OK) return rc;
                }
            }
            continue;
        }

        // Symlink, hardlink, device, etc.: let the sink count it as skipped.
        jint fd = -1;
        rc = callOpenEntry(sink, finalPath, finalSize, 2, finalMtime, &fd);
        if (rc != ERR_OK) return rc;
        if (remaining > 0) {
            rc = skipBytes(e, remaining);
            if (rc != ERR_OK) return rc;
        }
        if (padding > 0) {
            rc = skipBytes(e, padding);
            if (rc != ERR_OK) return rc;
        }
    }

    // Drain the rest of the zstd frame so the checksum is validated and the
    // progress can reach 100% even though tar ends with zero blocks.
    return drainStream(e);
}

// ---------------------------------------------------------------------------
// JNI helpers
// ---------------------------------------------------------------------------

std::vector<char> bytesFromJArray(JNIEnv* env, jbyteArray arr) {
    std::vector<char> out;
    if (!arr) return out;
    jsize len = env->GetArrayLength(arr);
    if (len <= 0) return out;
    out.resize(static_cast<size_t>(len));
    env->GetByteArrayRegion(arr, 0, len, reinterpret_cast<jbyte*>(out.data()));
    return out;
}

jstring errorString(JNIEnv* env, const char* msg) {
    return env->NewStringUTF(msg ? msg : "");
}

} // namespace

extern "C" {

JNIEXPORT jlong JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCreateCompressor(
    JNIEnv* env, jclass,
    jint outFd, jint level, jboolean checksum, jint threads,
    jboolean ldm, jint ldmWindowLog, jint windowLog, jint strategy,
    jint hashLog, jint chainLog, jint searchLog, jint minMatch, jint targetLength,
    jlong pledgedSize, jboolean tarMode, jbyteArray dictArr) {
    auto* c = new Compressor();
    c->outFd = outFd;
    c->tarMode = tarMode == JNI_TRUE;
    c->outBuf.resize(BUF_SIZE);
    c->inBuf.resize(BUF_SIZE);
    c->cctx = ZSTD_createCCtx();
    if (!c->cctx) {
        setErr(c->err, "无法创建压缩上下文");
        return reinterpret_cast<jlong>(c);
    }
    auto apply = [&](ZSTD_cParameter p, int v) -> bool {
        size_t r = ZSTD_CCtx_setParameter(c->cctx, p, v);
        if (ZSTD_isError(r)) {
            setErr(c->err, ZSTD_getErrorName(r));
            return false;
        }
        return true;
    };
    bool ok = true;
    ok = ok && apply(ZSTD_c_compressionLevel, level);
    ok = ok && apply(ZSTD_c_checksumFlag, checksum ? 1 : 0);
    if (ok && threads > 1) ok = apply(ZSTD_c_nbWorkers, threads);
    if (ok && ldm) {
        ok = apply(ZSTD_c_enableLongDistanceMatching, 1);
        if (ok) ok = apply(ZSTD_c_windowLog, ldmWindowLog);
    }
    if (ok && windowLog > 0) ok = apply(ZSTD_c_windowLog, windowLog);
    if (ok && strategy > 0) ok = apply(ZSTD_c_strategy, strategy);
    if (ok && hashLog > 0) ok = apply(ZSTD_c_hashLog, hashLog);
    if (ok && chainLog > 0) ok = apply(ZSTD_c_chainLog, chainLog);
    if (ok && searchLog > 0) ok = apply(ZSTD_c_searchLog, searchLog);
    if (ok && minMatch > 0) ok = apply(ZSTD_c_minMatch, minMatch);
    if (ok && targetLength > 0) ok = apply(ZSTD_c_targetLength, targetLength);
    if (ok && pledgedSize > 0) {
        size_t r = ZSTD_CCtx_setPledgedSrcSize(c->cctx, static_cast<unsigned long long>(pledgedSize));
        if (ZSTD_isError(r)) {
            setErr(c->err, ZSTD_getErrorName(r));
            ok = false;
        }
    }
    if (ok) {
        std::vector<char> dict = bytesFromJArray(env, dictArr);
        if (!dict.empty()) {
            size_t r = ZSTD_CCtx_loadDictionary(c->cctx, dict.data(), dict.size());
            if (ZSTD_isError(r)) {
                setErr(c->err, ZSTD_getErrorName(r));
                ok = false;
            }
        }
    }
    if (!ok) {
        // Keep the handle so the caller can read the error, but mark it failed.
        ZSTD_freeCCtx(c->cctx);
        c->cctx = nullptr;
    }
    return reinterpret_cast<jlong>(c);
}

JNIEXPORT jint JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCompressorAddDir(
    JNIEnv* env, jclass, jlong handle, jbyteArray pathArr, jlong mtime) {
    auto* c = reinterpret_cast<Compressor*>(handle);
    if (!c || !c->cctx) return ERR_ARGS;
    if (c->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
    std::vector<char> pathBytes = bytesFromJArray(env, pathArr);
    std::string path(pathBytes.begin(), pathBytes.end());
    int rc = compWriteHeader(c, path, 0, mtime, 0755, '5');
    return rc == ERR_OK ? ERR_OK : rc;
}

JNIEXPORT jint JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCompressorAddFile(
    JNIEnv* env, jclass, jlong handle, jbyteArray pathArr, jlong size, jlong mtime, jint inFd) {
    auto* c = reinterpret_cast<Compressor*>(handle);
    if (!c || !c->cctx) return ERR_ARGS;
    if (size < 0) return ERR_ARGS;
    if (c->cancel.load(std::memory_order_relaxed)) return ERR_CANCELLED;
    std::vector<char> pathBytes = bytesFromJArray(env, pathArr);
    std::string path(pathBytes.begin(), pathBytes.end());
    int rc = ERR_OK;
    if (c->tarMode) {
        rc = compWriteHeader(c, path, size, mtime, 0644, '0');
        if (rc != ERR_OK) return rc;
    }
    rc = compStreamFile(c, size, inFd);
    if (rc != ERR_OK) return rc;
    if (c->tarMode) {
        rc = compWritePadding(c, size);
        if (rc != ERR_OK) return rc;
    }
    return ERR_OK;
}

JNIEXPORT jlong JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCompressorFinish(JNIEnv*, jclass, jlong handle) {
    auto* c = reinterpret_cast<Compressor*>(handle);
    if (!c || !c->cctx) return ERR_ARGS;
    int rc = ERR_OK;
    if (c->tarMode) {
        static const char zeros[1024] = {0};
        rc = compFeed(c, zeros, 1024);
    }
    if (rc == ERR_OK) rc = compEndFrame(c);
    if (rc != ERR_OK) return rc;
    return c->outputBytes.load(std::memory_order_relaxed);
}

JNIEXPORT void JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCompressorProgress(JNIEnv* env, jclass, jlong handle, jlongArray out) {
    auto* c = reinterpret_cast<Compressor*>(handle);
    if (!c || !out) return;
    jlong vals[2] = {
        c->processed.load(std::memory_order_relaxed),
        c->outputBytes.load(std::memory_order_relaxed),
    };
    env->SetLongArrayRegion(out, 0, 2, vals);
}

JNIEXPORT void JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCompressorCancel(JNIEnv*, jclass, jlong handle) {
    auto* c = reinterpret_cast<Compressor*>(handle);
    if (c) c->cancel.store(true, std::memory_order_relaxed);
}

JNIEXPORT jstring JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCompressorError(JNIEnv* env, jclass, jlong handle) {
    auto* c = reinterpret_cast<Compressor*>(handle);
    return errorString(env, c ? c->err : "invalid handle");
}

JNIEXPORT void JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeDestroyCompressor(JNIEnv*, jclass, jlong handle) {
    auto* c = reinterpret_cast<Compressor*>(handle);
    if (!c) return;
    if (c->cctx) ZSTD_freeCCtx(c->cctx);
    delete c;
}

JNIEXPORT jlong JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeCreateExtractor(JNIEnv* env, jclass, jint inFd, jbyteArray dictArr) {
    auto* e = new Extractor();
    e->inFd = inFd;
    e->inBuf.resize(BUF_SIZE);
    e->ioBuf.resize(BUF_SIZE);
    e->dctx = ZSTD_createDCtx();
    if (!e->dctx) {
        setErr(e->err, "无法创建解压上下文");
        return reinterpret_cast<jlong>(e);
    }
    std::vector<char> dict = bytesFromJArray(env, dictArr);
    if (!dict.empty()) {
        size_t r = ZSTD_DCtx_loadDictionary(e->dctx, dict.data(), dict.size());
        if (ZSTD_isError(r)) {
            setErr(e->err, ZSTD_getErrorName(r));
            ZSTD_freeDCtx(e->dctx);
            e->dctx = nullptr;
        }
    }
    return reinterpret_cast<jlong>(e);
}

JNIEXPORT jlong JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeExtractToFd(JNIEnv*, jclass, jlong handle, jint outFd, jlong maxBytes) {
    auto* e = reinterpret_cast<Extractor*>(handle);
    if (!e || !e->dctx) return ERR_ARGS;
    int rc = extractToFdImpl(e, outFd, maxBytes);
    if (rc != ERR_OK) return rc;
    return e->outputBytes.load(std::memory_order_relaxed);
}

JNIEXPORT jlong JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeExtractTar(JNIEnv* env, jclass, jlong handle, jobject sink) {
    auto* e = reinterpret_cast<Extractor*>(handle);
    if (!e || !e->dctx || !sink) return ERR_ARGS;
    SinkCtx ctx;
    ctx.env = env;
    ctx.sink = sink;
    jclass cls = env->GetObjectClass(sink);
    if (!cls) return ERR_SINK;
    ctx.openEntry = env->GetMethodID(cls, "onEntry", "([BJIJ)I");
    ctx.entryDone = env->GetMethodID(cls, "onEntryDone", "(IJZ)V");
    env->DeleteLocalRef(cls);
    if (!ctx.openEntry || !ctx.entryDone) {
        if (env->ExceptionCheck()) env->ExceptionClear();
        return ERR_SINK;
    }
    int rc = extractTarImpl(e, &ctx);
    if (ctx.failed && rc == ERR_OK) rc = ERR_SINK;
    return rc;
}

JNIEXPORT void JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeExtractorProgress(JNIEnv* env, jclass, jlong handle, jlongArray out) {
    auto* e = reinterpret_cast<Extractor*>(handle);
    if (!e || !out) return;
    jlong vals[2] = {
        e->compressedRead.load(std::memory_order_relaxed),
        e->outputBytes.load(std::memory_order_relaxed),
    };
    env->SetLongArrayRegion(out, 0, 2, vals);
}

JNIEXPORT void JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeExtractorCancel(JNIEnv*, jclass, jlong handle) {
    auto* e = reinterpret_cast<Extractor*>(handle);
    if (e) e->cancel.store(true, std::memory_order_relaxed);
}

JNIEXPORT jstring JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeExtractorError(JNIEnv* env, jclass, jlong handle) {
    auto* e = reinterpret_cast<Extractor*>(handle);
    return errorString(env, e ? e->err : "invalid handle");
}

JNIEXPORT void JNICALL
Java_dev_zstify_app_engine_NativeZstd_nativeDestroyExtractor(JNIEnv*, jclass, jlong handle) {
    auto* e = reinterpret_cast<Extractor*>(handle);
    if (!e) return;
    if (e->dctx) ZSTD_freeDCtx(e->dctx);
    delete e;
}

} // extern "C"
