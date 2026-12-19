import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:zstify/core/formatters.dart';
import 'package:zstify/l10n/l10n.dart';
import 'package:zstify/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final locales = ['zh', 'en', 'ja', 'ko', 'zh_MS'];

  test('all five locales load and translate the core UI', () async {
    final expected = {
      'zh': ('压缩', '解压', '记录', '外观'),
      'en': ('Compress', 'Extract', 'History', 'Appearance'),
      'ja': ('圧縮', '解凍', '履歴', '外観'),
      'ko': ('압축', '압축 풀기', '기록', '모양'),
      'zh_MS': ('紧缩', '榨取', '黑历史', '外貌'),
    };
    for (final code in locales) {
      final locale = code == 'zh_MS' ? const Locale('zh', 'MS') : Locale(code);
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.localeName, code);
      final nav = expected[code]!;
      expect(l10n.navCompress, nav.$1, reason: '$code navCompress');
      expect(l10n.navExtract, nav.$2, reason: '$code navExtract');
      expect(l10n.navHistory, nav.$3, reason: '$code navHistory');
      expect(l10n.navAppearance, nav.$4, reason: '$code navAppearance');
      expect(l10n.compressStart, isNotEmpty);
      expect(l10n.compressPrivacyNote, isNotEmpty);
      expect(l10n.appearanceSectionLanguage, isNotEmpty);
    }
  });

  test('English plurals and Japanese/Korean counters are grammatical', () async {
    final zh = await AppLocalizations.delegate.load(const Locale('zh'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final ja = await AppLocalizations.delegate.load(const Locale('ja'));
    final ko = await AppLocalizations.delegate.load(const Locale('ko'));

    expect(zh.compressItemCount(1), '1 项');
    expect(zh.compressItemCount(3), '3 项');
    expect(en.compressItemCount(1), '1 item');
    expect(en.compressItemCount(3), '3 items');
    expect(en.previewFileCount(1), '1 file');
    expect(en.previewFileCount(5), '5 files');
    expect(en.browserFilesSummary('Download', 1, 2), 'Download · 1 folder · 2 files');
    expect(en.historyExtractedItems(1), 'Extracted 1 item');
    expect(en.historyExtractedItems(4), 'Extracted 4 items');
    expect(en.advThreadsValue(1), '1 thread');
    expect(en.advThreadsValue(4), '4 threads');
    expect(en.resultSkippedEntries(1), 'Skipped 1 duplicate, unsafe or unsupported entry');
    expect(ja.compressItemCount(3), '3 件');
    expect(ja.resultFilesCount(3), '3 個');
    expect(ko.compressItemCount(3), '3개');
    expect(ko.resultFilesCount(3), '3개');
  });

  test('dates and durations follow each locale', () async {
    final zh = await AppLocalizations.delegate.load(const Locale('zh'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final ja = await AppLocalizations.delegate.load(const Locale('ja'));
    final ko = await AppLocalizations.delegate.load(const Locale('ko'));

    expect(formatDuration(500, zh), '500 毫秒');
    expect(formatDuration(2500, zh), '2.5 秒');
    expect(formatDuration(65000, zh), '1 分 5 秒');
    expect(formatDuration(3720000, zh), '1 小时 2 分');

    expect(formatDuration(500, en), '500 ms');
    expect(formatDuration(2500, en), '2.5 s');
    expect(formatDuration(65000, en), '1 min 5 s');
    expect(formatDuration(3720000, en), '1 h 2 min');

    expect(formatDuration(2500, ja), '2.5 秒');
    expect(formatDuration(65000, ja), '1 分 5 秒');
    expect(formatDuration(2500, ko), '2.5초');
    expect(formatDuration(65000, ko), '1분 5초');

    final today = DateTime.now();
    final stamp = DateTime(today.year, today.month, today.day, 9, 5);
    expect(formatDateTime(stamp, zh), '今天 09:05');
    expect(formatDateTime(stamp, en), 'Today 09:05');
    expect(formatDateTime(stamp, ja), '今日 09:05');
    expect(formatDateTime(stamp, ko), '오늘 09:05');

    expect(formatEta(null, en), 'Calculating');
    expect(formatEta(300, en), 'Less than 1 s');
    expect(formatEta(2500, en), 'About 2.5 s');
    expect(formatEta(300, zh), '不到 1 秒');
  });

  test('option labels resolve for every locale', () async {
    for (final code in locales) {
      final locale = code == 'zh_MS' ? const Locale('zh', 'MS') : Locale(code);
      final l10n = await AppLocalizations.delegate.load(locale);
      for (final preset in kLevelPresets) {
        expect(l10n.levelPresetName(preset.level), isNotEmpty);
        expect(l10n.levelPresetDesc(preset.level), isNotEmpty);
      }
      for (final option in kStrategies) {
        expect(l10n.strategyName(option.value), isNotEmpty);
        expect(l10n.strategyDesc(option.value), isNotEmpty);
      }
      for (final option in kConflictOptions) {
        expect(l10n.conflictName(option.value), isNotEmpty);
        expect(l10n.conflictDesc(option.value), isNotEmpty);
      }
      for (var i = 0; i < kSeedPresets.length; i++) {
        expect(l10n.seedName(i), isNotEmpty);
      }
      for (final option in kSchemeVariants) {
        expect(l10n.variantName(option.variant), isNotEmpty);
        expect(l10n.variantDesc(option.variant), isNotEmpty);
      }
      for (final source in ColorSource.values) {
        expect(l10n.colorSourceName(source), isNotEmpty);
        expect(l10n.colorSourceDesc(source), isNotEmpty);
      }
    }
  });

  test('history summaries are rebuilt in the active language', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final zh = await AppLocalizations.delegate.load(const Locale('zh'));

    final compress = HistoryEntry(
      id: '1',
      type: 'compress',
      name: 'photos.tar.zst',
      displayPath: 'Download/photos.tar.zst',
      uri: 'file:///photos.tar.zst',
      inputBytes: 1000,
      outputBytes: 400,
      elapsedMs: 1200,
      timestamp: 0,
      summary: '',
      summaryVersion: 1,
      archiveType: 'tar.zst',
      level: 9,
      checksum: true,
      threads: 2,
      ldm: true,
      hasDict: false,
    );
    expect(en.historySummary(compress), 'TAR + Zstandard · Level 9 · Checksum on · 2 threads · LDM');
    expect(zh.historySummary(compress), 'TAR + Zstandard · 等级 9 · 校验和开 · 2 线程 · LDM');

    final extract = HistoryEntry(
      id: '2',
      type: 'extract',
      name: '',
      displayPath: 'Download',
      uri: '',
      inputBytes: 400,
      outputBytes: 1000,
      elapsedMs: 800,
      timestamp: 0,
      summary: '',
      summaryVersion: 1,
      outputCount: 2,
      conflict: 'rename',
      filesExtracted: 3,
      skippedEntries: 1,
    );
    expect(en.historySummary(extract), 'Extracted 3 files · Conflicts: Auto-rename · Skipped 1 entry');
    expect(en.historyRecordTitle(extract), '2 outputs');
    expect(en.historyRecordPath(extract), 'Download and more');
    expect(zh.historyRecordTitle(extract), '2 个输出');
    expect(zh.historyRecordPath(extract), 'Download 等');

    // Legacy records keep their stored text.
    final legacy = HistoryEntry(
      id: '3',
      type: 'extract',
      name: '解压结果',
      displayPath: 'Download 等',
      uri: '',
      inputBytes: 1,
      outputBytes: 1,
      elapsedMs: 1,
      timestamp: 0,
      summary: '解压 1 个文件',
    );
    expect(en.historyRecordTitle(legacy), '解压结果');
    expect(en.historySummary(legacy), '解压 1 个文件');
  });

  test('native errors and progress labels are localized', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final ja = await AppLocalizations.delegate.load(const Locale('ja'));

    expect(localizeNativeError(en, '已有任务正在进行，请等待完成或取消'), contains('already running'));
    expect(localizeNativeError(en, '内存不足：请降低压缩等级'), contains('Out of memory'));
    expect(localizeNativeError(en, '读取文件夹失败：权限不足'), 'Could not read folder: Permission denied');
    expect(localizeNativeError(en, '无法创建目录：photos'), 'Cannot create folder: photos');
    expect(localizeNativeError(en, 'tar 数据不完整'), 'tar data is incomplete');
    expect(localizeNativeError(en, 'some brand new error'), 'some brand new error');
    expect(localizeNativeError(ja, '这不是有效的 Zstandard 文件（缺少 zstd 魔数）'), contains('Zstandard'));
    expect(localizeNativeProgress(en, '已发现 12 个文件'), 'Found 12 files');
    expect(localizeNativeProgress(ja, '已发现 12 个文件'), '12 個のファイルを検出');
  });
}
