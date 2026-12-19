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
  const LevelPreset(this.label, this.level, this.description, this.icon);
  final String label;
  final int level;
  final String description;
  final IconData icon;
}

const List<LevelPreset> kLevelPresets = [
  LevelPreset('极速', 1, '速度优先', Symbols.bolt_rounded),
  LevelPreset('快速', 3, '日常首选', Symbols.speed_rounded),
  LevelPreset('均衡', 9, '体积与速度平衡', Symbols.balance_rounded),
  LevelPreset('高压缩', 15, '更小体积', Symbols.compress_rounded),
  LevelPreset('极致', 19, '较慢，换更小体积', Symbols.diamond_rounded),
  LevelPreset('疯狂', 22, '追求压缩极限', Symbols.local_fire_department_rounded),
];

class StrategyOption {
  const StrategyOption(this.value, this.label, this.description);
  final int value;
  final String label;
  final String description;
}

const List<StrategyOption> kStrategies = [
  StrategyOption(0, '自动', '由压缩等级决定，推荐'),
  StrategyOption(1, '快速 fast', '速度最快，压缩率较低'),
  StrategyOption(2, '双快速 dfast', '快速且压缩率略好'),
  StrategyOption(3, '贪心 greedy', '逐块寻找较优匹配'),
  StrategyOption(4, '惰性 lazy', '向前多看一步'),
  StrategyOption(5, '惰性 2 lazy2', '向前多看两步'),
  StrategyOption(6, '惰性二叉树 btlazy2', '二叉树搜索 + 惰性匹配'),
  StrategyOption(7, '最优二叉树 btopt', '以最优解析为目标'),
  StrategyOption(8, '超优二叉树 btultra', '更深搜索，速度更慢'),
  StrategyOption(9, '极致二叉树 btultra2', '最强搜索，速度最慢'),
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

  /// Label aligned with the preset stops in [kLevelPresets].
  String get levelLabel {
    if (level <= 2) return '极速';
    if (level <= 4) return '快速';
    if (level <= 9) return '均衡';
    if (level <= 15) return '高压缩';
    if (level <= 19) return '极致';
    return '疯狂';
  }

  String get strategyLabel => kStrategies.firstWhere((s) => s.value == strategy, orElse: () => kStrategies.first).label;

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
  const ConflictOption(this.value, this.label, this.description, this.icon);
  final String value;
  final String label;
  final String description;
  final IconData icon;
}

const List<ConflictOption> kConflictOptions = [
  ConflictOption('rename', '自动重命名', '保留两份文件，新文件追加序号', Symbols.drive_file_rename_outline_rounded),
  ConflictOption('overwrite', '覆盖', '用解压结果替换同名文件', Symbols.sync_rounded),
  ConflictOption('skip', '跳过', '保留已有文件，不写入同名项', Symbols.skip_next_rounded),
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

  ConflictOption get conflictOption =>
      kConflictOptions.firstWhere((o) => o.value == conflict, orElse: () => kConflictOptions.first);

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
      );
}

// ---------------------------------------------------------------------------
// Appearance options
// ---------------------------------------------------------------------------

enum ColorSource { monet, preset, dynamic }

class SeedPreset {
  const SeedPreset(this.name, this.color, this.description);
  final String name;
  final Color color;
  final String description;
}

const List<SeedPreset> kSeedPresets = [
  SeedPreset('靛紫', Color(0xFF6750A4), 'Material 基线'),
  SeedPreset('莓果', Color(0xFFB3275B), '浓郁热烈'),
  SeedPreset('珊瑚', Color(0xFFE05A47), '温暖明亮'),
  SeedPreset('琥珀', Color(0xFFD98A00), '阳光饱满'),
  SeedPreset('苔绿', Color(0xFF5E8C31), '自然清新'),
  SeedPreset('松石', Color(0xFF00897B), '冷静通透'),
  SeedPreset('海蓝', Color(0xFF0B7FAB), '清澈舒展'),
  SeedPreset('群青', Color(0xFF3F51B5), '沉稳理性'),
  SeedPreset('紫罗兰', Color(0xFF7B4DBB), '梦幻活泼'),
  SeedPreset('玫瑰', Color(0xFFC2185B), '柔和鲜明'),
  SeedPreset('摩卡', Color(0xFF8D6E63), '温润质朴'),
  SeedPreset('橄榄', Color(0xFF7C8A1E), '复古生机'),
];

class SchemeVariantOption {
  const SchemeVariantOption(this.variant, this.label, this.description);
  final DynamicSchemeVariant variant;
  final String label;
  final String description;
}

const List<SchemeVariantOption> kSchemeVariants = [
  SchemeVariantOption(DynamicSchemeVariant.tonalSpot, '色调', '经典 Material You 柔和配色'),
  SchemeVariantOption(DynamicSchemeVariant.expressive, '表现力', '色相偏移，活泼有趣'),
  SchemeVariantOption(DynamicSchemeVariant.vibrant, '活力', '高彩度，鲜明大胆'),
  SchemeVariantOption(DynamicSchemeVariant.content, '内容', '贴近种子色本身'),
  SchemeVariantOption(DynamicSchemeVariant.fidelity, '保真', '高彩度并保留种子色'),
  SchemeVariantOption(DynamicSchemeVariant.neutral, '中性', '近乎灰调，克制安静'),
  SchemeVariantOption(DynamicSchemeVariant.monochrome, '单色', '纯灰度，极简'),
  SchemeVariantOption(DynamicSchemeVariant.rainbow, '彩虹', '跳跃的玩味配色'),
  SchemeVariantOption(DynamicSchemeVariant.fruitSalad, '果萃', '清爽的撞色组合'),
];

class ContrastOption {
  const ContrastOption(this.value, this.label);
  final double value;
  final String label;
}

const List<ContrastOption> kContrastOptions = [
  ContrastOption(0.0, '标准'),
  ContrastOption(0.5, '中等'),
  ContrastOption(1.0, '高'),
];

extension ColorSourceLabel on ColorSource {
  String get label => switch (this) {
        ColorSource.monet => '背景取色',
        ColorSource.preset => '预设色',
        ColorSource.dynamic => '系统动态',
      };

  String get description => switch (this) {
        ColorSource.monet => 'Monet 算法从背景图提取主题色',
        ColorSource.preset => '从精选的 Material 种子色中选择',
        ColorSource.dynamic => '跟随 Android 12+ 壁纸动态取色',
      };
}
