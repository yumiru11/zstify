// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navCompress => 'Compress';

  @override
  String get navExtract => 'Extract';

  @override
  String get navHistory => 'History';

  @override
  String get navAppearance => 'Appearance';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonDone => 'Done';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonChange => 'Change';

  @override
  String get commonSelect => 'Select';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonShare => 'Share';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonMore => 'More';

  @override
  String get commonFile => 'File';

  @override
  String get commonFolder => 'Folder';

  @override
  String get commonDictionary => 'Dictionary';

  @override
  String get commonChecksumOn => 'Checksum on';

  @override
  String get commonChecksumOff => 'Checksum off';

  @override
  String get commonLdm => 'LDM';

  @override
  String get commonAppearanceTooltip => 'Appearance & theme';

  @override
  String get commonResetLocationTooltip => 'Reset to default location';

  @override
  String get commonDefaultOutputLocation => 'App folder/Zstify';

  @override
  String get commonCustomFolder => 'Custom folder';

  @override
  String get compressSubtitle => 'Zstandard compression studio';

  @override
  String get compressPickFilesTitle => 'Choose files to compress';

  @override
  String get compressPickFolderTitle => 'Choose a folder to compress';

  @override
  String get compressAlreadyListed => 'Those items are already in the list';

  @override
  String get compressPickOutputTitle => 'Choose where to save';

  @override
  String get compressBusy => 'A task is already running. Please wait.';

  @override
  String get compressCancelled => 'Compression cancelled';

  @override
  String compressFailed(String error) {
    return 'Compression failed: $error';
  }

  @override
  String get compressEmptyTitle => 'Choose what to compress';

  @override
  String get compressEmptyBody =>
      'Files are compressed straight to .zst; folders are packed as .tar.zst';

  @override
  String get compressChooseFiles => 'Choose files';

  @override
  String get compressChooseFolder => 'Choose folder';

  @override
  String get compressQueueTitle => 'To compress';

  @override
  String compressItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String compressExpandAll(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Show all $_temp0';
  }

  @override
  String get compressCollapse => 'Collapse';

  @override
  String get compressAddFiles => 'Add files';

  @override
  String get compressAddFolder => 'Add folder';

  @override
  String get compressSingleFileHint =>
      'Compressed directly into a single .zst file';

  @override
  String get compressArchiveHint =>
      'Packed into a TAR archive and compressed with Zstandard';

  @override
  String get compressLevelTitle => 'Compression level';

  @override
  String compressLevelSliderLabel(num level) {
    return 'Level $level';
  }

  @override
  String get compressLevelHint =>
      'Levels 1–22: higher levels shrink files more but take longer.';

  @override
  String get compressHighLevelWarning =>
      'Levels 19 and above are much slower and use more memory. Best kept for large files.';

  @override
  String get compressOptionsTitle => 'Compression options';

  @override
  String get compressAdvanced => 'Advanced';

  @override
  String compressStrategyPill(String strategy) {
    return 'Strategy $strategy';
  }

  @override
  String compressWindowPill(num log) {
    return 'Window $log';
  }

  @override
  String get compressOutputName => 'Output file name';

  @override
  String get compressSaveTo => 'Save to';

  @override
  String get compressStart => 'Compress';

  @override
  String get compressPrivacyNote =>
      'Everything stays on this device. No network, no uploads.';

  @override
  String get levelBolt => 'Instant';

  @override
  String get levelFast => 'Fast';

  @override
  String get levelBalanced => 'Balanced';

  @override
  String get levelHigh => 'Strong';

  @override
  String get levelExtreme => 'Extreme';

  @override
  String get levelInsane => 'Insane';

  @override
  String get levelBoltDesc => 'Speed first';

  @override
  String get levelFastDesc => 'Everyday default';

  @override
  String get levelBalancedDesc => 'Balanced size and speed';

  @override
  String get levelHighDesc => 'Smaller output';

  @override
  String get levelExtremeDesc => 'Slower, smaller files';

  @override
  String get levelInsaneDesc => 'Push compression to the limit';

  @override
  String get extractTitle => 'Extract archive';

  @override
  String get extractSubtitle => 'Zstandard files and TAR archives';

  @override
  String get extractPickArchivesTitle => 'Choose archives';

  @override
  String get extractAlreadyListed => 'Those archives are already in the list';

  @override
  String get extractPickDictionaryTitle => 'Choose dictionary';

  @override
  String get extractPickOutputTitle => 'Choose where to extract';

  @override
  String get extractCancelled => 'Extraction cancelled';

  @override
  String extractFailed(String error) {
    return 'Extraction failed: $error';
  }

  @override
  String get extractEmptyTitle => 'Open a .zst or .tar.zst archive';

  @override
  String get extractEmptyBody =>
      'Supports .zst and .tar.zst, and several archives at once';

  @override
  String get extractQueueTitle => 'To extract';

  @override
  String extractArchiveCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archives',
      one: '1 archive',
    );
    return '$_temp0';
  }

  @override
  String get extractAddArchive => 'Add archive';

  @override
  String get extractTapHint =>
      'Tap an archive to inspect its layout, preview files and see what will be extracted';

  @override
  String get extractOptionsTitle => 'Extraction options';

  @override
  String get extractConflictLabel => 'If a file already exists';

  @override
  String get extractDictionaryTitle => 'Extraction dictionary';

  @override
  String get extractDictionarySelected => 'Dictionary selected';

  @override
  String get extractDictionaryNone =>
      'No dictionary (required for archives compressed with one)';

  @override
  String get extractRemoveDictionary => 'Remove dictionary';

  @override
  String get extractTo => 'Extract to';

  @override
  String get extractStart => 'Extract';

  @override
  String get extractSafetyNote =>
      'Checksums are verified automatically; unsafe entries are skipped';

  @override
  String get conflictRename => 'Auto-rename';

  @override
  String get conflictRenameDesc =>
      'Keep both files and add a number suffix to the new one';

  @override
  String get conflictOverwrite => 'Overwrite';

  @override
  String get conflictOverwriteDesc =>
      'Replace existing files with the extracted ones';

  @override
  String get conflictSkip => 'Skip';

  @override
  String get conflictSkipDesc =>
      'Keep existing files and skip duplicate entries';

  @override
  String get historyTitle => 'History';

  @override
  String get historySubtitle => 'Your recent compressions and extractions';

  @override
  String get historyClearTitle => 'Clear all history?';

  @override
  String get historyClearBody =>
      'This removes every compression and extraction record. Your files are not deleted.';

  @override
  String get historyEmptyTitle => 'No history yet';

  @override
  String get historyEmptyBody =>
      'Finished compressions and extractions will show up here';

  @override
  String get historyReportTitle => 'Compression report';

  @override
  String get historyTotalSaved => 'Total saved';

  @override
  String get historyAvgRatio => 'Average ratio';

  @override
  String get historyTotalOps => 'Operations';

  @override
  String historySaved(String percent) {
    return 'Saved $percent';
  }

  @override
  String historyIncreased(String percent) {
    return 'Grew $percent';
  }

  @override
  String historyExtractedItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Extracted $_temp0';
  }

  @override
  String get historyMetricOriginal => 'Original size';

  @override
  String get historyMetricCompressed => 'Compressed';

  @override
  String get historyMetricRatio => 'Ratio';

  @override
  String get historyMetricSaved => 'Space saved';

  @override
  String get historyMetricElapsed => 'Time';

  @override
  String get historyMetricArchiveType => 'Archive format';

  @override
  String get historyMetricArchiveSize => 'Archive size';

  @override
  String get historyMetricExtracted => 'Extracted';

  @override
  String get historyMetricOutputCount => 'Outputs';

  @override
  String get historyMetricResultType => 'Result type';

  @override
  String get historyRecordCompress => 'Compression';

  @override
  String get historyRecordExtract => 'Extraction';

  @override
  String historyRecordHeader(String type, String time) {
    return '$type · $time';
  }

  @override
  String get historySavedLocation => 'Saved to';

  @override
  String get historyCopyPath => 'Copy path';

  @override
  String get historyPathCopied => 'Path copied';

  @override
  String get historyPreviewArchive => 'Preview archive';

  @override
  String get historyShareFile => 'Share file';

  @override
  String get historyOpenFile => 'Open file';

  @override
  String get historyDeleteRecord => 'Delete this record';

  @override
  String get historyCannotShare => 'Could not share this file';

  @override
  String get historyNoAppOpen => 'No app can open this file';

  @override
  String historyShareTitle(String name) {
    return 'Share $name';
  }

  @override
  String historyCountItems(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String historyMultiOutput(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs',
      one: '1 output',
    );
    return '$_temp0';
  }

  @override
  String get historyExtractDefault => 'Extraction result';

  @override
  String historyPathEtc(String path) {
    return '$path and more';
  }

  @override
  String historySummaryExtractedFiles(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return 'Extracted $_temp0';
  }

  @override
  String historySummaryConflict(String policy) {
    return 'Conflicts: $policy';
  }

  @override
  String get historySummaryUsedDictionary => 'Used dictionary';

  @override
  String historySummarySkippedArchives(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archives',
      one: '1 archive',
    );
    return 'Skipped $_temp0';
  }

  @override
  String historySummarySkippedEntries(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return 'Skipped $_temp0';
  }

  @override
  String get appearanceTitle => 'Appearance & theme';

  @override
  String get appearanceSubtitle => 'Wallpaper, blur and Monet colors';

  @override
  String get appearanceReset => 'Reset appearance';

  @override
  String get appearanceResetTitle => 'Reset appearance?';

  @override
  String get appearanceResetBody =>
      'This removes the wallpaper and restores the preset palette, default blur and system dark mode.';

  @override
  String get appearanceRestored => 'Appearance reset';

  @override
  String get appearanceImageUnreadable => 'Could not read the selected image';

  @override
  String get appearanceBgApplied =>
      'Wallpaper applied and Monet colors extracted';

  @override
  String get appearanceBgAppliedNoColor =>
      'Wallpaper applied, but theme colors could not be extracted';

  @override
  String get appearanceBgRemoved => 'Wallpaper removed';

  @override
  String get appearancePickBgFirst => 'Choose a wallpaper first';

  @override
  String get appearanceRecolored => 'Colors re-extracted from the wallpaper';

  @override
  String get appearanceExtractFailed =>
      'Could not extract theme colors from the wallpaper';

  @override
  String get appearanceDynamicUnsupported =>
      'Dynamic color is not supported on this device (requires Android 12 or later)';

  @override
  String get appearancePickBgForMonet =>
      'Choose a wallpaper first; Monet will pull theme colors from it';

  @override
  String get appearanceSectionBackground => 'Wallpaper';

  @override
  String get appearanceSectionBackgroundSub =>
      'Custom background with live Gaussian blur';

  @override
  String get appearanceSectionColor => 'Theme color';

  @override
  String get appearanceSectionColorSub =>
      'Monet colors from your wallpaper, presets, or the system dynamic palette';

  @override
  String get appearanceSectionDark => 'Dark mode';

  @override
  String get appearanceSectionDarkSub => 'Light, dark, or follow system';

  @override
  String get appearanceSectionLanguage => 'Language';

  @override
  String get appearanceSectionLanguageSub => 'Display language';

  @override
  String get appearanceSectionAbout => 'About';

  @override
  String get appearanceSectionAboutSub => 'Engine version and app info';

  @override
  String get appearancePreviewLive => 'Live preview';

  @override
  String appearancePreviewMeta(String blur, String dim, String source) {
    return 'Blur $blur σ · Dim $dim% · $source';
  }

  @override
  String get appearanceSourceWallpaper => 'Wallpaper';

  @override
  String get appearanceSourceGradient => 'Theme gradient';

  @override
  String get appearanceSampleButton => 'Sample button';

  @override
  String get appearanceSecondaryAction => 'Secondary';

  @override
  String get appearanceBgAppliedTitle => 'Custom background applied';

  @override
  String get appearanceBgAppliedDesc =>
      'The image is copied to app storage; blur and dim render live';

  @override
  String get appearanceBgNoneTitle => 'No wallpaper selected';

  @override
  String get appearanceBgNoneDesc =>
      'Using the theme color gradient by default';

  @override
  String get appearanceChangeImage => 'Change image';

  @override
  String get appearanceChooseImage => 'Choose image';

  @override
  String get appearanceRemoveBg => 'Remove';

  @override
  String get appearanceProcessing => 'Processing image and extracting colors…';

  @override
  String get appearanceBlur => 'Gaussian blur';

  @override
  String get appearanceBlurDesc => 'Blurs the wallpaper live; 0 turns it off';

  @override
  String get appearanceDim => 'Dim overlay';

  @override
  String get appearanceDimDesc =>
      'Darkens the background so text and cards stay crisp';

  @override
  String get appearanceBlurHint => 'Choose a wallpaper to adjust blur and dim.';

  @override
  String get appearanceDynamicNote =>
      'Dynamic color requires Android 12 or later.';

  @override
  String get appearanceDynamicBanner =>
      'Colors come from your wallpaper (Android 12+ Material You). Choose From wallpaper or Presets to customize style and contrast.';

  @override
  String get appearanceColorStyle => 'Color style';

  @override
  String get appearanceStyleDisabledNote =>
      'With dynamic color, style and contrast are decided by the system.';

  @override
  String get appearanceContrast => 'Contrast';

  @override
  String get appearancePresetSeed => 'Preset seed colors';

  @override
  String get appearanceMonetTitle => 'Monet theme colors';

  @override
  String appearanceMonetSeed(String color) {
    return 'Seed $color · extracted from the wallpaper';
  }

  @override
  String get appearanceMonetNone =>
      'No colors extracted from the wallpaper yet';

  @override
  String get appearanceExtracting => 'Extracting';

  @override
  String get appearanceRecolor => 'Re-extract';

  @override
  String get appearanceMonetHintRefresh =>
      'Tap Re-extract to pull theme colors from the wallpaper.';

  @override
  String get appearanceMonetHintPick =>
      'Choose a wallpaper first; Monet will pick colors from it automatically.';

  @override
  String get appearanceThemeSystem => 'System';

  @override
  String get appearanceThemeLight => 'Light';

  @override
  String get appearanceThemeDark => 'Dark';

  @override
  String get appearanceAboutApp => 'App';

  @override
  String get appearanceAboutEngine => 'Engine';

  @override
  String get appearanceAboutUi => 'Interface';

  @override
  String get appearancePrivacy =>
      'All compression and extraction happen on this device. No network, no uploads.';

  @override
  String get appearanceLicenses => 'Open-source licenses';

  @override
  String get appearanceLangSystem => 'System default';

  @override
  String get appearanceLangChinese => '简体中文';

  @override
  String get appearanceLangEnglish => 'English';

  @override
  String get appearanceLangJapanese => '日本語';

  @override
  String get appearanceLangKorean => '한국어';

  @override
  String get appearanceLangMicrosoft => 'Microsoft-style Chinese';

  @override
  String get colorSourceMonet => 'From wallpaper';

  @override
  String get colorSourceMonetDesc =>
      'Monet extracts theme colors from your wallpaper';

  @override
  String get colorSourcePreset => 'Presets';

  @override
  String get colorSourcePresetDesc => 'Pick from curated Material seed colors';

  @override
  String get colorSourceDynamic => 'Dynamic';

  @override
  String get colorSourceDynamicDesc =>
      'Follows the Android 12+ wallpaper palette';

  @override
  String get variantTonalSpot => 'Tonal';

  @override
  String get variantTonalSpotDesc => 'Classic soft Material You palette';

  @override
  String get variantExpressive => 'Expressive';

  @override
  String get variantExpressiveDesc => 'Hue-shifted, playful and lively';

  @override
  String get variantVibrant => 'Vibrant';

  @override
  String get variantVibrantDesc => 'High chroma, bold and vivid';

  @override
  String get variantContent => 'Content';

  @override
  String get variantContentDesc => 'Stays close to the seed color itself';

  @override
  String get variantFidelity => 'Fidelity';

  @override
  String get variantFidelityDesc => 'High chroma while keeping the seed color';

  @override
  String get variantNeutral => 'Neutral';

  @override
  String get variantNeutralDesc => 'Nearly gray, quiet and restrained';

  @override
  String get variantMonochrome => 'Monochrome';

  @override
  String get variantMonochromeDesc => 'Pure grayscale, minimal';

  @override
  String get variantRainbow => 'Rainbow';

  @override
  String get variantRainbowDesc => 'Playful, jumping colors';

  @override
  String get variantFruitSalad => 'Fruit salad';

  @override
  String get variantFruitSaladDesc => 'Fresh contrasting color mix';

  @override
  String get contrastStandard => 'Standard';

  @override
  String get contrastMedium => 'Medium';

  @override
  String get contrastHigh => 'High';

  @override
  String get seedIndigo => 'Indigo';

  @override
  String get seedBerry => 'Berry';

  @override
  String get seedCoral => 'Coral';

  @override
  String get seedAmber => 'Amber';

  @override
  String get seedMoss => 'Moss';

  @override
  String get seedTeal => 'Teal';

  @override
  String get seedOcean => 'Ocean';

  @override
  String get seedUltramarine => 'Ultramarine';

  @override
  String get seedViolet => 'Violet';

  @override
  String get seedRose => 'Rose';

  @override
  String get seedMocha => 'Mocha';

  @override
  String get seedOlive => 'Olive';

  @override
  String get strategyAuto => 'Auto';

  @override
  String get strategyAutoDesc => 'Chosen by the compression level; recommended';

  @override
  String get strategyFast => 'Fast (fast)';

  @override
  String get strategyFastDesc => 'Fastest, lower compression ratio';

  @override
  String get strategyDfast => 'Double fast (dfast)';

  @override
  String get strategyDfastDesc => 'Fast with a slightly better ratio';

  @override
  String get strategyGreedy => 'Greedy';

  @override
  String get strategyGreedyDesc => 'Looks for good matches block by block';

  @override
  String get strategyLazy => 'Lazy';

  @override
  String get strategyLazyDesc => 'Looks one step ahead';

  @override
  String get strategyLazy2 => 'Lazy 2 (lazy2)';

  @override
  String get strategyLazy2Desc => 'Looks two steps ahead';

  @override
  String get strategyBtlazy2 => 'Binary tree lazy (btlazy2)';

  @override
  String get strategyBtlazy2Desc => 'Binary-tree search with lazy matching';

  @override
  String get strategyBtopt => 'Binary tree optimal (btopt)';

  @override
  String get strategyBtoptDesc => 'Aims for an optimal parse';

  @override
  String get strategyBtultra => 'Binary tree ultra (btultra)';

  @override
  String get strategyBtultraDesc => 'Deeper search, slower';

  @override
  String get strategyBtultra2 => 'Binary tree ultra 2 (btultra2)';

  @override
  String get strategyBtultra2Desc => 'Strongest search, slowest';

  @override
  String get previewTitle => 'Archive preview';

  @override
  String get previewFallbackArchive => 'Archive';

  @override
  String get previewShare => 'Share archive';

  @override
  String get previewNoShareApp => 'No app available to share';

  @override
  String get previewReadingSem => 'Reading archive';

  @override
  String get previewReading => 'Reading archive…';

  @override
  String get previewReadingDesc =>
      'TAR archives are streamed to list their contents, so large ones may take a moment.';

  @override
  String get previewCannot => 'Cannot preview this archive';

  @override
  String previewReadFailed(String error) {
    return 'Could not read archive: $error';
  }

  @override
  String get previewZstdSingle => 'Zstandard file';

  @override
  String get previewArchiveSize => 'Archive size';

  @override
  String get previewExtractedSize => 'Extracted size';

  @override
  String get previewRatio => 'Ratio';

  @override
  String get previewContentUnknown => 'Unknown (streaming frame)';

  @override
  String get previewFrameHeader => 'Frame header';

  @override
  String get previewFrameHeaderSub =>
      'Read straight from the Zstandard frame header (RFC 8878), no decompression needed';

  @override
  String get previewMagic => 'Magic';

  @override
  String get previewContentSize => 'Content size';

  @override
  String previewContentSizeValue(String size, String bytes) {
    return '$size ($bytes bytes)';
  }

  @override
  String get previewNotInHeader => 'Not in header';

  @override
  String get previewChecksum => 'Content checksum';

  @override
  String get previewChecksumEnabled => 'Enabled (xxHash64)';

  @override
  String get previewDisabled => 'Disabled';

  @override
  String get previewDictId => 'Dictionary ID';

  @override
  String get previewNoDictionary => 'None';

  @override
  String get previewWindowSize => 'Window size';

  @override
  String previewWindowSizeValue(String size, num log) {
    return '$size (windowLog $log)';
  }

  @override
  String get previewSingleSegment => 'Single segment';

  @override
  String get previewYes => 'Yes (single-segment frame)';

  @override
  String get previewContentPreview => 'Content preview';

  @override
  String get previewContentPreviewSub =>
      'Reads up to 64 KB of text or an 8 MB image after decompression';

  @override
  String get previewContentPreviewSubLive =>
      'Decompressed on the fly with type detection';

  @override
  String get previewLoadingSem => 'Loading content preview';

  @override
  String get previewExtracting => 'Decompressing preview…';

  @override
  String get previewUnavailable => 'Could not generate a preview';

  @override
  String get previewOutputName => 'Output file name';

  @override
  String get previewTarArchive => 'TAR + Zstandard archive';

  @override
  String get previewArchiveShort => 'Archive';

  @override
  String get previewAfterExtract => 'Extracted';

  @override
  String previewFileCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String previewDirCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String get previewChecksumPillOn => 'Checksum on';

  @override
  String get previewChecksumPillOff => 'Checksum not in header';

  @override
  String get previewFrameSizeKnown => 'Frame size known';

  @override
  String get previewStreamingFrame => 'Streaming frame';

  @override
  String previewDictIdPill(num id) {
    return 'Dictionary ID $id';
  }

  @override
  String get previewSearchHint => 'Search entry paths…';

  @override
  String get previewClearSearch => 'Clear search';

  @override
  String previewAllEntries(num count) {
    return 'All entries · $count';
  }

  @override
  String previewMatches(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching entries',
      one: '1 matching entry',
    );
    return '$_temp0';
  }

  @override
  String get previewTapFile => 'Tap a file to preview it';

  @override
  String previewTruncated(num count) {
    return 'The archive has more than $count entries, so only the first $count are listed. Extraction is unaffected.';
  }

  @override
  String previewUnsafe(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsafe or unsupported entries',
      one: '1 unsafe or unsupported entry',
    );
    return 'Ignored $_temp0 (such as absolute paths or symlinks).';
  }

  @override
  String get previewEmptyArchive => 'No files to list in this archive';

  @override
  String previewNoMatch(String query) {
    return 'No entries match “$query”';
  }

  @override
  String get previewEmptyArchiveDesc =>
      'The archive may contain only empty folders.';

  @override
  String get previewNoMatchDesc => 'Try a shorter keyword or clear the search.';

  @override
  String previewImageMeta(String size, String truncated) {
    return 'Image preview · $size$truncated';
  }

  @override
  String get previewImageTruncated => ' (incomplete data)';

  @override
  String get previewImageEmpty => 'The image is empty';

  @override
  String get previewTextEmpty => '(empty text)';

  @override
  String previewTextTruncated(String size) {
    return 'Preview truncated · full size $size';
  }

  @override
  String previewTextContent(String size) {
    return 'Text · $size';
  }

  @override
  String get previewCopied => 'Preview text copied';

  @override
  String get previewBinaryEmpty => '(empty)';

  @override
  String previewBinaryMeta(String size) {
    return 'Binary · $size · hex of the first bytes only';
  }

  @override
  String get previewTooLarge =>
      'Too large to preview (text 64 KB / image 8 MB). Extract it to view the full content.';

  @override
  String get previewDirEntry => 'This is a folder entry.';

  @override
  String get previewUnsupported =>
      'Preview is not supported for this type yet.';

  @override
  String previewFailed(String error) {
    return 'Preview failed: $error';
  }

  @override
  String get previewEntryLoadingSem => 'Loading entry preview';

  @override
  String get previewEntryExtracting => 'Decompressing and reading this entry…';

  @override
  String get browserAppBrowser => 'In-app file browser';

  @override
  String get browserReading => 'Loading…';

  @override
  String browserFolderSummary(String name, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$name · $_temp0';
  }

  @override
  String browserFilesSummary(String name, num folders, num files) {
    String _temp0 = intl.Intl.pluralLogic(
      folders,
      locale: localeName,
      other: '$folders folders',
      one: '1 folder',
    );
    String _temp1 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    return '$name · $_temp0 · $_temp1';
  }

  @override
  String get browserUseSystemPicker => 'Use system picker';

  @override
  String get browserHideHidden => 'Hide hidden files';

  @override
  String get browserShowHidden => 'Show hidden files';

  @override
  String browserReadFailed(String error) {
    return 'Could not read folder: $error';
  }

  @override
  String get browserRoot => 'Root';

  @override
  String get browserPermTitle => 'File access is needed for in-app browsing';

  @override
  String get browserPermBody =>
      'Grant All files access to browse and pick files directly, like a file manager, without going through the system picker.';

  @override
  String get browserGrant => 'Grant access';

  @override
  String get browserReadingFolderSem => 'Reading folder';

  @override
  String get browserReadingFolder => 'Reading folder…';

  @override
  String get browserCannotRead => 'Cannot read this folder';

  @override
  String get browserBackToRoot => 'Go to root';

  @override
  String get browserSystemPicker => 'System picker';

  @override
  String get browserNoSubfolders => 'No subfolders here';

  @override
  String get browserFolderEmpty => 'This folder is empty';

  @override
  String get browserEmptyHint =>
      'Use the buttons above to go up a level or switch storage.';

  @override
  String get browserFolders => 'Folders';

  @override
  String get browserFiles => 'Files';

  @override
  String browserFileCount(num count) {
    return '$count';
  }

  @override
  String get browserParentFolder => 'Parent folder';

  @override
  String get browserSelectedNone => 'Nothing selected';

  @override
  String browserSelectedCount(num count) {
    return '$count selected';
  }

  @override
  String get browserCurrentFolder => 'Current folder';

  @override
  String get browserTapToSelect => 'Tap files to select them';

  @override
  String get browserTapToDeselect => 'Tap again to deselect';

  @override
  String get browserSelectFolder => 'Select this folder';

  @override
  String get browserTypeZstd => 'Zstandard archive';

  @override
  String get browserTypeImage => 'Image';

  @override
  String get browserTypeAudio => 'Audio';

  @override
  String get browserTypeVideo => 'Video';

  @override
  String get browserTypeArchive => 'Archive';

  @override
  String get browserTypePdf => 'PDF';

  @override
  String get browserTypeApk => 'APK';

  @override
  String get browserTypeDocument => 'Document';

  @override
  String get browserTypeFile => 'File';

  @override
  String get advTitle => 'Advanced compression';

  @override
  String get advSubtitle => 'Fine-tune the Zstandard encoder';

  @override
  String get advReset => 'Reset';

  @override
  String get advGroupBasic => 'Basics';

  @override
  String get advChecksum => 'Content checksum';

  @override
  String get advChecksumDesc =>
      'Writes an xxHash64 checksum at the end of the frame and verifies it on extraction; adds a little size';

  @override
  String get advThreads => 'Threads';

  @override
  String get advThreadsSingle => '1 (single-threaded)';

  @override
  String advThreadsValue(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count threads',
      one: '1 thread',
    );
    return '$_temp0';
  }

  @override
  String get advThreadsDesc =>
      'Compresses blocks in parallel, usually faster; little gain on small files';

  @override
  String get advIncludeHidden => 'Include hidden files';

  @override
  String get advIncludeHiddenDesc =>
      'Include dot-files and folders when packing (TAR archives only)';

  @override
  String get advGroupLdm => 'Long distance matching (LDM)';

  @override
  String get advLdmEnable => 'Enable long distance matching';

  @override
  String get advLdmEnableDesc =>
      'Finds repeated data far apart in large files; great for big archives or redundant data, but uses more memory';

  @override
  String get advLdmWindowLog => 'LDM window log';

  @override
  String advWindowValue(num log, String size) {
    return '$log · $size window';
  }

  @override
  String get advLdmWindowDesc =>
      'A larger window catches duplicates farther apart but needs more memory';

  @override
  String get advGroupWindow => 'Window & strategy';

  @override
  String get advWindowLog => 'Window log (windowLog)';

  @override
  String get advWindowLogDesc =>
      'Chosen automatically by the compression level; set it manually to pin the match window size';

  @override
  String get advStrategy => 'Compression strategy';

  @override
  String get advMatchStrategy => 'Match strategy';

  @override
  String get advExpert => 'Expert tuning';

  @override
  String get advExpertSub =>
      'Manually override internal hash and search parameters';

  @override
  String get advHashLog => 'Hash log (hashLog)';

  @override
  String get advHashLogDesc =>
      'Hash table size; larger finds longer matches more easily';

  @override
  String get advChainLog => 'Chain log (chainLog)';

  @override
  String get advChainLogDesc =>
      'Match chain size; affects search depth and memory use';

  @override
  String get advSearchLog => 'Search log (searchLog)';

  @override
  String get advSearchLogDesc =>
      'Attempts per search step; more means slower but better compression';

  @override
  String get advMinMatch => 'Min match (minMatch)';

  @override
  String get advMinMatchDesc => 'Smallest match length allowed, 3–7';

  @override
  String get advTargetLength => 'Target length (targetLength)';

  @override
  String get advTargetLengthDesc =>
      'Early-exit length for fast strategies; larger gives a slightly better ratio';

  @override
  String advTargetLengthValue(num value) {
    return '$value bytes';
  }

  @override
  String get advExpertNote =>
      'Defaults vary by compression level. Leave these off unless you know exactly what to tune.';

  @override
  String get advDictTitle => 'Compression dictionary';

  @override
  String get advDictNone => 'No dictionary (optional)';

  @override
  String get advDictNote =>
      'A dictionary improves compression on small files; extraction needs the same dictionary. It is not stored in the archive.';

  @override
  String get resultCompressDone => 'Compression complete';

  @override
  String resultGrew(String percent) {
    return 'Grew by $percent';
  }

  @override
  String resultSaved(String percent) {
    return 'Saved $percent';
  }

  @override
  String get resultOriginal => 'Original';

  @override
  String get resultOriginalSize => 'Original size';

  @override
  String get resultCompressed => 'Compressed';

  @override
  String get resultElapsed => 'Time';

  @override
  String get resultAvgSpeed => 'Avg speed';

  @override
  String get resultArchiveInfo => 'Archive info';

  @override
  String resultLevel(num level) {
    return 'Level $level';
  }

  @override
  String resultFilesDirs(num files, num dirs) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dirs,
      locale: localeName,
      other: '$dirs folders',
      one: '1 folder',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get resultSingleFrame => 'Single-frame stream';

  @override
  String get resultSavedLocation => 'Saved to';

  @override
  String get resultCopiedPath => 'Save path copied';

  @override
  String get resultExtractDone => 'Extraction complete';

  @override
  String resultExtractedTo(String path) {
    return 'Extracted to $path';
  }

  @override
  String get resultFilesExtracted => 'Files extracted';

  @override
  String resultFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get resultExtractedFiles => 'Files';

  @override
  String get resultExtractedSize => 'Extracted size';

  @override
  String get resultArchiveSize => 'Archive size';

  @override
  String resultSkippedArchives(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archives',
      one: '1 archive',
    );
    return 'Skipped $_temp0 by policy';
  }

  @override
  String resultSkippedEntries(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duplicate, unsafe or unsupported entries',
      one: '1 duplicate, unsafe or unsupported entry',
    );
    return 'Skipped $_temp0';
  }

  @override
  String get resultOutputs => 'Output';

  @override
  String resultOutputsSub(num archives, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      archives,
      locale: localeName,
      other: '$archives archives',
      one: '1 archive',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outputs',
      one: '1 output',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get resultOutputFallback => 'Output';

  @override
  String resultOutputDirMeta(num files, String size, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      files,
      locale: localeName,
      other: '$files files',
      one: '1 file',
    );
    return '$_temp0 · $size · $path';
  }

  @override
  String get progressPreparing => 'Preparing';

  @override
  String get progressTaskSem => 'Task progress';

  @override
  String get progressPrepareCompress => 'Preparing compression';

  @override
  String get progressPrepareExtract => 'Preparing extraction';

  @override
  String get progressCalculatingTotal => 'Calculating total…';

  @override
  String get progressSpeed => 'Speed';

  @override
  String get progressEta => 'Time left';

  @override
  String get progressCalculating => 'Calculating';

  @override
  String get progressWritten => 'Written';

  @override
  String get progressExtractProgress => 'Progress';

  @override
  String get progressNote =>
      'Compression and extraction run on a background thread on this device. Closing this panel will not stop the task; reopen it from the pill at the bottom.';

  @override
  String get progressCancelling => 'Cancelling…';

  @override
  String get progressCancelTask => 'Cancel task';

  @override
  String get progressTaskActiveSem => 'Task in progress';

  @override
  String get phasePreparing => 'Preparing';

  @override
  String get phaseScanning => 'Preparing files';

  @override
  String get phaseCompressing => 'Compressing';

  @override
  String get phaseExtracting => 'Extracting';

  @override
  String get phaseFinalizing => 'Writing';

  @override
  String get phaseDone => 'Done';

  @override
  String get phaseCancelled => 'Cancelled';

  @override
  String get phaseIdle => 'Idle';

  @override
  String progressFoundFiles(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return 'Found $_temp0';
  }

  @override
  String get speedTitle => 'Enable fast mode';

  @override
  String get speedDesc =>
      'With All files access, Zstify reads and writes files directly and compression can be over 10× faster. Without it, the system picker is used.';

  @override
  String fmtDurationMs(num ms) {
    return '$ms ms';
  }

  @override
  String fmtDurationSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String fmtDurationMinutes(num minutes, num seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String fmtDurationHours(num hours, num minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get fmtEtaCalculating => 'Calculating';

  @override
  String get fmtEtaUnderOneSecond => 'Less than 1 s';

  @override
  String fmtEtaAbout(String duration) {
    return 'About $duration';
  }

  @override
  String fmtToday(String time) {
    return 'Today $time';
  }

  @override
  String fmtYesterday(String time) {
    return 'Yesterday $time';
  }

  @override
  String fmtMonthDay(num month, num day, String time) {
    return '$month/$day $time';
  }

  @override
  String fmtYearMonthDay(num year, num month, num day, String time) {
    return '$month/$day/$year $time';
  }

  @override
  String get nativeBusy =>
      'A task is already running. Wait for it to finish or cancel it.';

  @override
  String get nativeCancelled => 'Cancelled';

  @override
  String get nativeOperationFailed => 'Operation failed';

  @override
  String get nativeUnavailable => 'Native engine unavailable (Android only)';

  @override
  String get nativeNoInput => 'No files selected yet';

  @override
  String get nativeNoArchive => 'No archives selected yet';

  @override
  String get nativeNothingToCompress => 'Nothing to compress';

  @override
  String get nativeNotZstd =>
      'Not a valid Zstandard file (missing zstd magic number)';

  @override
  String get nativeChecksumMismatch =>
      'Content checksum mismatch; the archive may be corrupted';

  @override
  String get nativeDictMismatch =>
      'Dictionary mismatch or missing; choose the right dictionary';

  @override
  String get nativeOutOfMemory =>
      'Out of memory. Lower the compression level, thread count or window log and try again.';

  @override
  String get nativeDictTooLarge => 'Dictionary file is too large (16 MB max)';

  @override
  String get nativeDictEmpty => 'Dictionary file is empty';

  @override
  String get nativeNeedAllFiles =>
      'All files access is required for in-app browsing';

  @override
  String get nativeFolderMissing => 'Folder does not exist';

  @override
  String get nativeNotAFolder => 'Not a valid folder';

  @override
  String get nativeFolderPermission => 'Cannot read folder (permission denied)';

  @override
  String get nativeCannotAccessFolder =>
      'Cannot access the selected folder. Please choose it again.';

  @override
  String get nativeImageDecode => 'Could not decode the selected image';

  @override
  String get nativeBgSaveFailed => 'Could not save the wallpaper';

  @override
  String nativeReadFolderFailed(String error) {
    return 'Could not read folder: $error';
  }

  @override
  String get nativeCannotOpenFile => 'Cannot open file';

  @override
  String nativeCannotReadFile(String error) {
    return 'Cannot read file: $error';
  }

  @override
  String get nativeCannotAccessSaveLocation =>
      'Cannot access the selected save location';

  @override
  String get nativeCannotWriteLocation =>
      'Cannot write to the selected save location. Please choose the folder again.';

  @override
  String nativeCannotCreate(String kind, String name) {
    return 'Cannot create $kind: $name';
  }

  @override
  String nativeCannotWriteFile(String error) {
    return 'Cannot write file: $error';
  }

  @override
  String nativeArchiveFormatError(String error) {
    return 'Archive format error: $error';
  }

  @override
  String nativeZstdFailed(String error) {
    return 'Zstandard failed: $error';
  }

  @override
  String nativeIoFailed(String error) {
    return 'Read/write failed: $error';
  }

  @override
  String get nativeInvalidData => 'Zstandard data is invalid or corrupted';

  @override
  String get nativeUnknownError => 'Unknown error';

  @override
  String get nativeCheckStorage => 'Check available storage';

  @override
  String get nativeDataCorrupted => 'Data is corrupted';

  @override
  String get nativePermissionDenied => 'Permission denied';

  @override
  String get nativeStorageOrPermission =>
      'Not enough storage or permission denied';

  @override
  String get storageInternal => 'Internal storage';

  @override
  String get storageDownloads => 'Downloads';

  @override
  String get storageDocuments => 'Documents';

  @override
  String get storageAppFolder => 'App folder';

  @override
  String storageCard(String id) {
    return 'SD card $id';
  }

  @override
  String get storageGeneric => 'Storage';

  @override
  String get nativeKindFolder => 'folder';

  @override
  String get nativeKindFile => 'file';

  @override
  String get nativeTarTruncated => 'tar data is incomplete';

  @override
  String get nativeTarHeaderIncomplete => 'tar header is incomplete';

  @override
  String get nativeTarHeaderChecksum => 'tar header checksum error';

  @override
  String get nativeTarExtHeaderTooLarge => 'tar extended header is too large';

  @override
  String get nativeTarInputEnded =>
      'input file ended early while writing the archive';

  @override
  String nativeInitFailed(String error) {
    return 'Could not initialize the decompressor: $error';
  }
}
