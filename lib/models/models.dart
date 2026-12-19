import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

class PickedItem {
  const PickedItem({
    required this.uri,
    required this.name,
    required this.size,
    required this.mtime,
    required this.isDirectory,
    required this.mime,
  });

  final String uri;
  final String name;
  final int size;
  final int mtime;
  final bool isDirectory;
  final String mime;

  factory PickedItem.fromMap(Map<Object?, Object?> map) {
    return PickedItem(
      uri: map['uri'] as String? ?? '',
      name: map['name'] as String? ?? '未命名',
      size: (map['size'] as num?)?.toInt() ?? 0,
      mtime: (map['mtime'] as num?)?.toInt() ?? 0,
      isDirectory: map['isDirectory'] as bool? ?? false,
      mime: map['mime'] as String? ?? 'application/octet-stream',
    );
  }
}

class LevelPreset {
  const LevelPreset(this.level, this.icon);
  final int level;
  final IconData icon;
}

const List<LevelPreset> kLevelPresets = [
  LevelPreset(1, Symbols.bolt_rounded),
  LevelPreset(3, Symbols.speed_rounded),
  LevelPreset(9, Symbols.balance_rounded),
  LevelPreset(15, Symbols.compress_rounded),
  LevelPreset(19, Symbols.diamond_rounded),
  LevelPreset(22, Symbols.local_fire_department_rounded),
];

class StrategyOption {
  const StrategyOption(this.value);
  final int value;
}

const List<StrategyOption> kStrategies = [
  StrategyOption(0),
  StrategyOption(1),
  StrategyOption(2),
  StrategyOption(3),
  StrategyOption(4),
  StrategyOption(5),
  StrategyOption(6),
  StrategyOption(7),
  StrategyOption(8),
  StrategyOption(9),
];

class CompressOptions {
  const CompressOptions({
    this.level = 3,
    this.checksum = true,
    this.threads = 1,
    this.ldm = false,
    this.ldmWindowLog = 27,
    this.windowLog = 0,
    this.strategy = 0,
    this.hashLog = 0,
    this.chainLog = 0,
    this.searchLog = 0,
    this.minMatch = 0,
    this.targetLength = 0,
    this.includeHidden = true,
    this.dictionaryUri,
    this.dictionaryName,
  });

  final int level;
  final bool checksum;
  final int threads;
  final bool ldm;
  final int ldmWindowLog;
  final int windowLog; // 0 = auto
  final int strategy; // 0 = auto
  final int hashLog; // 0 = auto
  final int chainLog; // 0 = auto
  final int searchLog; // 0 = auto
  final int minMatch; // 0 = auto
  final int targetLength; // 0 = auto
  final bool includeHidden;
  final String? dictionaryUri;
  final String? dictionaryName;

  bool get hasDictionary => dictionaryUri != null && dictionaryUri!.isNotEmpty;
  bool get isExpertCustomized =>
      windowLog > 0 || strategy > 0 || hashLog > 0 || chainLog > 0 || searchLog > 0 || minMatch > 0 || targetLength > 0;
  bool get isHighLevel => level >= 19;

  CompressOptions copyWith({
    int? level,
    bool? checksum,
    int? threads,
    bool? ldm,
    int? ldmWindowLog,
    int? windowLog,
    int? strategy,
    int? hashLog,
    int? chainLog,
    int? searchLog,
    int? minMatch,
    int? targetLength,
    bool? includeHidden,
    String? dictionaryUri,
    String? dictionaryName,
    bool clearDictionary = false,
  }) {
    return CompressOptions(
      level: level ?? this.level,
      checksum: checksum ?? this.checksum,
      threads: threads ?? this.threads,
      ldm: ldm ?? this.ldm,
      ldmWindowLog: ldmWindowLog ?? this.ldmWindowLog,
      windowLog: windowLog ?? this.windowLog,
      strategy: strategy ?? this.strategy,
      hashLog: hashLog ?? this.hashLog,
      chainLog: chainLog ?? this.chainLog,
      searchLog: searchLog ?? this.searchLog,
      minMatch: minMatch ?? this.minMatch,
      targetLength: targetLength ?? this.targetLength,
      includeHidden: includeHidden ?? this.includeHidden,
      dictionaryUri: clearDictionary ? null : (dictionaryUri ?? this.dictionaryUri),
      dictionaryName: clearDictionary ? null : (dictionaryName ?? this.dictionaryName),
    );
  }

  Map<String, Object?> toMap() => {
        'level': level,
        'checksum': checksum,
        'threads': threads,
        'ldm': ldm,
        'ldmWindowLog': ldmWindowLog,
        'windowLog': windowLog,
        'strategy': strategy,
        'hashLog': hashLog,
        'chainLog': chainLog,
        'searchLog': searchLog,
        'minMatch': minMatch,
        'targetLength': targetLength,
        'includeHidden': includeHidden,
        'dictionaryUri': dictionaryUri,
      };
}

class ConflictOption {
  const ConflictOption(this.value, this.icon);
  final String value;
  final IconData icon;
}

const List<ConflictOption> kConflictOptions = [
  ConflictOption('rename', Symbols.drive_file_rename_outline_rounded),
  ConflictOption('overwrite', Symbols.sync_rounded),
  ConflictOption('skip', Symbols.skip_next_rounded),
];

class ExtractOptions {
  const ExtractOptions({
    this.conflict = 'rename',
    this.dictionaryUri,
    this.dictionaryName,
  });

  final String conflict;
  final String? dictionaryUri;
  final String? dictionaryName;

  bool get hasDictionary => dictionaryUri != null && dictionaryUri!.isNotEmpty;

  ExtractOptions copyWith({
    String? conflict,
    String? dictionaryUri,
    String? dictionaryName,
    bool clearDictionary = false,
  }) {
    return ExtractOptions(
      conflict: conflict ?? this.conflict,
      dictionaryUri: clearDictionary ? null : (dictionaryUri ?? this.dictionaryUri),
      dictionaryName: clearDictionary ? null : (dictionaryName ?? this.dictionaryName),
    );
  }

  Map<String, Object?> toMap() => {
        'conflict': conflict,
        'dictionaryUri': dictionaryUri,
      };
}

class FrameInfo {
  const FrameInfo({
    this.validMagic = false,
    this.contentSizeKnown = false,
    this.contentSize = -1,
    this.checksumFlag = false,
    this.dictId = 0,
    this.windowSize = -1,
    this.windowLog = 0,
    this.singleSegment = false,
    this.headerSize = 0,
  });

  final bool validMagic;
  final bool contentSizeKnown;
  final int contentSize;
  final bool checksumFlag;
  final int dictId;
  final int windowSize;
  final int windowLog;
  final bool singleSegment;
  final int headerSize;

  factory FrameInfo.fromMap(Map<Object?, Object?>? map) {
    if (map == null) return const FrameInfo();
    return FrameInfo(
      validMagic: map['validMagic'] as bool? ?? false,
      contentSizeKnown: map['contentSizeKnown'] as bool? ?? false,
      contentSize: (map['contentSize'] as num?)?.toInt() ?? -1,
      checksumFlag: map['checksumFlag'] as bool? ?? false,
      dictId: (map['dictId'] as num?)?.toInt() ?? 0,
      windowSize: (map['windowSize'] as num?)?.toInt() ?? -1,
      windowLog: (map['windowLog'] as num?)?.toInt() ?? 0,
      singleSegment: map['singleSegment'] as bool? ?? false,
      headerSize: (map['headerSize'] as num?)?.toInt() ?? 0,
    );
  }
}

class ArchiveEntryInfo {
  const ArchiveEntryInfo({
    required this.path,
    required this.size,
    required this.isDir,
    required this.mtime,
    required this.mode,
  });

  final String path;
  final int size;
  final bool isDir;
  final int mtime;
  final int mode;

  String get name {
    final trimmed = path.endsWith('/') ? path.substring(0, path.length - 1) : path;
    final idx = trimmed.lastIndexOf('/');
    return idx >= 0 ? trimmed.substring(idx + 1) : trimmed;
  }

  String get extension {
    final n = name.toLowerCase();
    final dot = n.lastIndexOf('.');
    return dot > 0 ? n.substring(dot + 1) : '';
  }

  factory ArchiveEntryInfo.fromMap(Map<Object?, Object?> map) => ArchiveEntryInfo(
        path: map['path'] as String? ?? '',
        size: (map['size'] as num?)?.toInt() ?? 0,
        isDir: map['isDir'] as bool? ?? false,
        mtime: (map['mtime'] as num?)?.toInt() ?? 0,
        mode: (map['mode'] as num?)?.toInt() ?? 0,
      );
}

class ArchiveInspection {
  const ArchiveInspection({
    required this.kind,
    required this.name,
    required this.archiveSize,
    required this.suggestedOutputName,
    required this.frame,
    required this.entries,
    required this.entryCount,
    required this.fileCount,
    required this.dirCount,
    required this.totalUncompressed,
    required this.truncated,
    required this.skippedUnsafe,
  });

  final String kind; // 'zst' | 'tar.zst'
  final String name;
  final int archiveSize;
  final String suggestedOutputName;
  final FrameInfo frame;
  final List<ArchiveEntryInfo> entries;
  final int entryCount;
  final int fileCount;
  final int dirCount;
  final int totalUncompressed;
  final bool truncated;
  final int skippedUnsafe;

  bool get isTar => kind == 'tar.zst';
  double get ratio => archiveSize > 0 && totalUncompressed > 0 ? totalUncompressed / archiveSize : 0;

  factory ArchiveInspection.fromMap(Map<Object?, Object?> map) {
    final rawEntries = (map['entries'] as List<Object?>? ?? const []);
    return ArchiveInspection(
      kind: map['kind'] as String? ?? 'zst',
      name: map['name'] as String? ?? '归档',
      archiveSize: (map['archiveSize'] as num?)?.toInt() ?? 0,
      suggestedOutputName: map['suggestedOutputName'] as String? ?? 'output',
      frame: FrameInfo.fromMap(map['frame'] as Map<Object?, Object?>?),
      entries: rawEntries
          .whereType<Map<Object?, Object?>>()
          .map(ArchiveEntryInfo.fromMap)
          .toList(growable: false),
      entryCount: (map['entryCount'] as num?)?.toInt() ?? 0,
      fileCount: (map['fileCount'] as num?)?.toInt() ?? 0,
      dirCount: (map['dirCount'] as num?)?.toInt() ?? 0,
      totalUncompressed: (map['totalUncompressed'] as num?)?.toInt() ?? -1,
      truncated: map['truncated'] as bool? ?? false,
      skippedUnsafe: (map['skippedUnsafe'] as num?)?.toInt() ?? 0,
    );
  }
}

class EntryPreview {
  const EntryPreview({
    required this.kind,
    required this.path,
    required this.size,
    this.text,
    this.bytes,
    this.hex,
    this.truncated = false,
  });

  final String kind; // text | image | binary | dir | too_large
  final String path;
  final int size;
  final String? text;
  final Uint8List? bytes;
  final String? hex;
  final bool truncated;

  factory EntryPreview.fromMap(Map<Object?, Object?> map) {
    final raw = map['bytes'];
    return EntryPreview(
      kind: map['kind'] as String? ?? 'binary',
      path: map['path'] as String? ?? '',
      size: (map['size'] as num?)?.toInt() ?? 0,
      text: map['text'] as String?,
      bytes: raw is Uint8List ? raw : (raw is List ? Uint8List.fromList(raw.cast<int>()) : null),
      hex: map['hex'] as String?,
      truncated: map['truncated'] as bool? ?? false,
    );
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.type,
    required this.name,
    required this.displayPath,
    required this.uri,
    required this.inputBytes,
    required this.outputBytes,
    required this.elapsedMs,
    required this.timestamp,
    required this.summary,
    this.ratio = 0,
    this.savedPercent = 0,
    this.archiveType,
    this.level,
    this.outputCount = 1,
    this.isDirectory = false,
    this.summaryVersion = 0,
    this.checksum = true,
    this.threads = 1,
    this.ldm = false,
    this.hasDict = false,
    this.conflict,
    this.filesExtracted = 0,
    this.skippedArchives = 0,
    this.skippedEntries = 0,
  });

  final String id;
  final String type; // compress | extract
  final String name;
  final String displayPath;
  final String uri;
  final int inputBytes;
  final int outputBytes;
  final int elapsedMs;
  final int timestamp;
  final String summary;
  final double ratio;
  final double savedPercent;
  final String? archiveType;
  final int? level;
  final int outputCount;
  final bool isDirectory;

  /// 0 = legacy record whose [summary] was stored as display text.
  /// 1 = structured fields below are present and the summary is localized
  /// when rendered.
  final int summaryVersion;
  final bool checksum;
  final int threads;
  final bool ldm;
  final bool hasDict;
  final String? conflict;
  final int filesExtracted;
  final int skippedArchives;
  final int skippedEntries;

  bool get isCompress => type == 'compress';
  double get effectiveRatio {
    if (ratio > 0) return ratio;
    if (inputBytes > 0 && outputBytes > 0) return outputBytes / inputBytes;
    return 0;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'type': type,
        'name': name,
        'displayPath': displayPath,
        'uri': uri,
        'inputBytes': inputBytes,
        'outputBytes': outputBytes,
        'elapsedMs': elapsedMs,
        'timestamp': timestamp,
        'summary': summary,
        'ratio': ratio,
        'savedPercent': savedPercent,
        'archiveType': archiveType,
        'level': level,
        'outputCount': outputCount,
        'isDirectory': isDirectory,
        'summaryVersion': summaryVersion,
        'checksum': checksum,
        'threads': threads,
        'ldm': ldm,
        'hasDict': hasDict,
        'conflict': conflict,
        'filesExtracted': filesExtracted,
        'skippedArchives': skippedArchives,
        'skippedEntries': skippedEntries,
      };

  factory HistoryEntry.fromJson(Map<String, Object?> json) => HistoryEntry(
        id: json['id'] as String? ?? '',
        type: json['type'] as String? ?? 'compress',
        name: json['name'] as String? ?? '',
        displayPath: json['displayPath'] as String? ?? '',
        uri: json['uri'] as String? ?? '',
        inputBytes: (json['inputBytes'] as num?)?.toInt() ?? 0,
        outputBytes: (json['outputBytes'] as num?)?.toInt() ?? 0,
        elapsedMs: (json['elapsedMs'] as num?)?.toInt() ?? 0,
        timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
        summary: json['summary'] as String? ?? '',
        ratio: (json['ratio'] as num?)?.toDouble() ?? 0,
        savedPercent: (json['savedPercent'] as num?)?.toDouble() ?? 0,
        archiveType: json['archiveType'] as String?,
        level: (json['level'] as num?)?.toInt(),
        outputCount: (json['outputCount'] as num?)?.toInt() ?? 1,
        isDirectory: json['isDirectory'] as bool? ?? false,
        summaryVersion: (json['summaryVersion'] as num?)?.toInt() ?? 0,
        checksum: json['checksum'] as bool? ?? true,
        threads: (json['threads'] as num?)?.toInt() ?? 1,
        ldm: json['ldm'] as bool? ?? false,
        hasDict: json['hasDict'] as bool? ?? false,
        conflict: json['conflict'] as String?,
        filesExtracted: (json['filesExtracted'] as num?)?.toInt() ?? 0,
        skippedArchives: (json['skippedArchives'] as num?)?.toInt() ?? 0,
        skippedEntries: (json['skippedEntries'] as num?)?.toInt() ?? 0,
      );
}

// ---------------------------------------------------------------------------
// Appearance options
// ---------------------------------------------------------------------------

enum ColorSource { monet, preset, dynamic }

class SeedPreset {
  const SeedPreset(this.color);
  final Color color;
}

const List<SeedPreset> kSeedPresets = [
  SeedPreset(Color(0xFF6750A4)),
  SeedPreset(Color(0xFFB3275B)),
  SeedPreset(Color(0xFFE05A47)),
  SeedPreset(Color(0xFFD98A00)),
  SeedPreset(Color(0xFF5E8C31)),
  SeedPreset(Color(0xFF00897B)),
  SeedPreset(Color(0xFF0B7FAB)),
  SeedPreset(Color(0xFF3F51B5)),
  SeedPreset(Color(0xFF7B4DBB)),
  SeedPreset(Color(0xFFC2185B)),
  SeedPreset(Color(0xFF8D6E63)),
  SeedPreset(Color(0xFF7C8A1E)),
];

class SchemeVariantOption {
  const SchemeVariantOption(this.variant);
  final DynamicSchemeVariant variant;
}

const List<SchemeVariantOption> kSchemeVariants = [
  SchemeVariantOption(DynamicSchemeVariant.tonalSpot),
  SchemeVariantOption(DynamicSchemeVariant.expressive),
  SchemeVariantOption(DynamicSchemeVariant.vibrant),
  SchemeVariantOption(DynamicSchemeVariant.content),
  SchemeVariantOption(DynamicSchemeVariant.fidelity),
  SchemeVariantOption(DynamicSchemeVariant.neutral),
  SchemeVariantOption(DynamicSchemeVariant.monochrome),
  SchemeVariantOption(DynamicSchemeVariant.rainbow),
  SchemeVariantOption(DynamicSchemeVariant.fruitSalad),
];

class ContrastOption {
  const ContrastOption(this.value);
  final double value;
}

const List<ContrastOption> kContrastOptions = [
  ContrastOption(0.0),
  ContrastOption(0.5),
  ContrastOption(1.0),
];
