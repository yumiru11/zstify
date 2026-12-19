import 'package:material_ui/material_ui.dart' show DynamicSchemeVariant;

import '../models/models.dart';
import 'gen/app_localizations.dart';

/// Maps option identifiers and stored history records to localized labels.
extension L10nLabels on AppLocalizations {
  // -------------------------------------------------------------------------
  // Compression levels
  // -------------------------------------------------------------------------

  String levelName(int level) {
    if (level <= 2) return levelBolt;
    if (level <= 4) return levelFast;
    if (level <= 9) return levelBalanced;
    if (level <= 15) return levelHigh;
    if (level <= 19) return levelExtreme;
    return levelInsane;
  }

  String levelPresetName(int level) => switch (level) {
        1 => levelBolt,
        3 => levelFast,
        9 => levelBalanced,
        15 => levelHigh,
        19 => levelExtreme,
        _ => levelInsane,
      };

  String levelPresetDesc(int level) => switch (level) {
        1 => levelBoltDesc,
        3 => levelFastDesc,
        9 => levelBalancedDesc,
        15 => levelHighDesc,
        19 => levelExtremeDesc,
        _ => levelInsaneDesc,
      };

  // -------------------------------------------------------------------------
  // Strategies
  // -------------------------------------------------------------------------

  String strategyName(int value) => switch (value) {
        0 => strategyAuto,
        1 => strategyFast,
        2 => strategyDfast,
        3 => strategyGreedy,
        4 => strategyLazy,
        5 => strategyLazy2,
        6 => strategyBtlazy2,
        7 => strategyBtopt,
        8 => strategyBtultra,
        _ => strategyBtultra2,
      };

  String strategyDesc(int value) => switch (value) {
        0 => strategyAutoDesc,
        1 => strategyFastDesc,
        2 => strategyDfastDesc,
        3 => strategyGreedyDesc,
        4 => strategyLazyDesc,
        5 => strategyLazy2Desc,
        6 => strategyBtlazy2Desc,
        7 => strategyBtoptDesc,
        8 => strategyBtultraDesc,
        _ => strategyBtultra2Desc,
      };

  // -------------------------------------------------------------------------
  // Extraction conflict policy
  // -------------------------------------------------------------------------

  String conflictName(String value) => switch (value) {
        'overwrite' => conflictOverwrite,
        'skip' => conflictSkip,
        _ => conflictRename,
      };

  String conflictDesc(String value) => switch (value) {
        'overwrite' => conflictOverwriteDesc,
        'skip' => conflictSkipDesc,
        _ => conflictRenameDesc,
      };

  // -------------------------------------------------------------------------
  // Appearance
  // -------------------------------------------------------------------------

  String seedName(int index) => switch (index) {
        0 => seedIndigo,
        1 => seedBerry,
        2 => seedCoral,
        3 => seedAmber,
        4 => seedMoss,
        5 => seedTeal,
        6 => seedOcean,
        7 => seedUltramarine,
        8 => seedViolet,
        9 => seedRose,
        10 => seedMocha,
        _ => seedOlive,
      };

  String variantName(DynamicSchemeVariant variant) => switch (variant) {
        DynamicSchemeVariant.tonalSpot => variantTonalSpot,
        DynamicSchemeVariant.expressive => variantExpressive,
        DynamicSchemeVariant.vibrant => variantVibrant,
        DynamicSchemeVariant.content => variantContent,
        DynamicSchemeVariant.fidelity => variantFidelity,
        DynamicSchemeVariant.neutral => variantNeutral,
        DynamicSchemeVariant.monochrome => variantMonochrome,
        DynamicSchemeVariant.rainbow => variantRainbow,
        DynamicSchemeVariant.fruitSalad => variantFruitSalad,
      };

  String variantDesc(DynamicSchemeVariant variant) => switch (variant) {
        DynamicSchemeVariant.tonalSpot => variantTonalSpotDesc,
        DynamicSchemeVariant.expressive => variantExpressiveDesc,
        DynamicSchemeVariant.vibrant => variantVibrantDesc,
        DynamicSchemeVariant.content => variantContentDesc,
        DynamicSchemeVariant.fidelity => variantFidelityDesc,
        DynamicSchemeVariant.neutral => variantNeutralDesc,
        DynamicSchemeVariant.monochrome => variantMonochromeDesc,
        DynamicSchemeVariant.rainbow => variantRainbowDesc,
        DynamicSchemeVariant.fruitSalad => variantFruitSaladDesc,
      };

  String contrastName(double value) {
    if (value >= 0.75) return contrastHigh;
    if (value >= 0.25) return contrastMedium;
    return contrastStandard;
  }

  String colorSourceName(ColorSource source) => switch (source) {
        ColorSource.monet => colorSourceMonet,
        ColorSource.preset => colorSourcePreset,
        ColorSource.dynamic => colorSourceDynamic,
      };

  String colorSourceDesc(ColorSource source) => switch (source) {
        ColorSource.monet => colorSourceMonetDesc,
        ColorSource.preset => colorSourcePresetDesc,
        ColorSource.dynamic => colorSourceDynamicDesc,
      };

  // -------------------------------------------------------------------------
  // Task phases
  // -------------------------------------------------------------------------

  String phaseName(String phase, {required bool isCompress}) => switch (phase) {
        'preparing' => phasePreparing,
        'scanning' => phaseScanning,
        'running' => isCompress ? phaseCompressing : phaseExtracting,
        'finalizing' => phaseFinalizing,
        'done' => phaseDone,
        'cancelled' => phaseCancelled,
        _ => phaseIdle,
      };

  // -------------------------------------------------------------------------
  // File browser storage roots
  // -------------------------------------------------------------------------

  String storageRootName(String raw) {
    if (raw == '内部存储') return storageInternal;
    if (raw == '下载') return storageDownloads;
    if (raw == '文档') return storageDocuments;
    if (raw == '应用目录') return storageAppFolder;
    if (raw == '存储') return storageGeneric;
    if (raw.startsWith('存储卡')) {
      final id = raw.substring('存储卡'.length).trim();
      return storageCard(id);
    }
    return raw;
  }

  // -------------------------------------------------------------------------
  // History records
  // -------------------------------------------------------------------------

  String historyRecordTitle(HistoryEntry entry) {
    if (entry.summaryVersion < 1 || entry.isCompress) return entry.name;
    if (entry.name.isNotEmpty) return entry.name;
    return entry.outputCount > 1 ? historyMultiOutput(entry.outputCount) : historyExtractDefault;
  }

  String historyRecordPath(HistoryEntry entry) {
    if (entry.summaryVersion < 1) return entry.displayPath;
    if (entry.outputCount > 1 && entry.displayPath.isNotEmpty) {
      return historyPathEtc(nativePath(entry.displayPath));
    }
    return nativePath(entry.displayPath);
  }

  /// Replaces the native layer's Chinese default output folder label with the
  /// localized one, keeping the rest of the path untouched.
  String nativePath(String path) {
    const prefix = '应用目录/Zstify';
    if (path == prefix) return commonDefaultOutputLocation;
    if (path.startsWith('$prefix/')) {
      return '$commonDefaultOutputLocation${path.substring(prefix.length)}';
    }
    return path;
  }

  String historySummary(HistoryEntry entry) {
    if (entry.summaryVersion < 1) return entry.summary;
    final parts = <String>[];
    if (entry.isCompress) {
      parts.add(entry.archiveType == 'tar.zst' ? 'TAR + Zstandard' : 'Zstandard');
      parts.add(resultLevel(entry.level ?? 3));
      parts.add(entry.checksum ? commonChecksumOn : commonChecksumOff);
      parts.add(advThreadsValue(entry.threads));
      if (entry.ldm) parts.add(commonLdm);
      if (entry.hasDict) parts.add(commonDictionary);
    } else {
      parts.add(historySummaryExtractedFiles(entry.filesExtracted));
      parts.add(historySummaryConflict(conflictName(entry.conflict ?? 'rename')));
      if (entry.hasDict) parts.add(historySummaryUsedDictionary);
      if (entry.skippedArchives > 0) parts.add(historySummarySkippedArchives(entry.skippedArchives));
      if (entry.skippedEntries > 0) parts.add(historySummarySkippedEntries(entry.skippedEntries));
    }
    return parts.join(' · ');
  }
}
