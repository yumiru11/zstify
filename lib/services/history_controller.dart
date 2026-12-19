import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/formatters.dart';
import '../models/models.dart';

class HistoryController extends ChangeNotifier {
  HistoryController();

  static const _key = 'history_v1';
  static const _maxEntries = 100;
  late SharedPreferences _prefs;
  final List<HistoryEntry> _entries = [];
  bool _loaded = false;

  List<HistoryEntry> get entries => List.unmodifiable(_entries);
  bool get loaded => _loaded;

  int get totalOps => _entries.length;
  int get compressCount => _entries.where((e) => e.isCompress).length;
  int get extractCount => _entries.where((e) => !e.isCompress).length;

  int get totalSavedBytes {
    var total = 0;
    for (final e in _entries) {
      if (e.isCompress && e.inputBytes > e.outputBytes) {
        total += e.inputBytes - e.outputBytes;
      }
    }
    return total;
  }

  int get totalCompressInput {
    var total = 0;
    for (final e in _entries) {
      if (e.isCompress) total += e.inputBytes;
    }
    return total;
  }

  int get totalCompressOutput {
    var total = 0;
    for (final e in _entries) {
      if (e.isCompress) total += e.outputBytes;
    }
    return total;
  }

  double get averageRatio => totalCompressOutput > 0 ? totalCompressInput / totalCompressOutput : 0;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _entries
            ..clear()
            ..addAll(decoded.whereType<Map>().map((e) => HistoryEntry.fromJson(Map<String, Object?>.from(e))));
        }
      } catch (_) {
        _entries.clear();
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    await _prefs.setString(_key, jsonEncode(_entries.map((e) => e.toJson()).toList(growable: false)));
  }

  Future<void> addCompressionResult(Map<String, dynamic> result, CompressOptions options) async {
    final now = DateTime.now();
    final archiveType = result['archiveType'] as String? ?? 'zst';
    final level = (result['level'] as num?)?.toInt() ?? options.level;
    final checksum = result['checksum'] as bool? ?? options.checksum;
    final threads = (result['threads'] as num?)?.toInt() ?? options.threads;
    final ldm = result['ldm'] as bool? ?? options.ldm;
    final hasDict = result['hasDictionary'] as bool? ?? options.hasDictionary;
    final entry = HistoryEntry(
      id: 'h_${now.microsecondsSinceEpoch}',
      type: 'compress',
      name: result['name'] as String? ?? 'archive',
      displayPath: result['displayPath'] as String? ?? '',
      uri: result['outputUri'] as String? ?? '',
      inputBytes: (result['inputBytes'] as num?)?.toInt() ?? 0,
      outputBytes: (result['outputBytes'] as num?)?.toInt() ?? 0,
      elapsedMs: (result['elapsedMs'] as num?)?.toInt() ?? 0,
      timestamp: now.millisecondsSinceEpoch,
      summary: '${archiveType == 'tar.zst' ? 'TAR + Zstandard' : 'Zstandard'} · 等级 $level · 校验和${checksum ? '开' : '关'} · 线程 $threads${ldm ? ' · LDM' : ''}${hasDict ? ' · 字典' : ''}',
      ratio: (result['ratio'] as num?)?.toDouble() ?? 0,
      savedPercent: (result['savedPercent'] as num?)?.toDouble() ?? 0,
      archiveType: archiveType,
      level: level,
      outputCount: 1,
      isDirectory: false,
    );
    _entries.insert(0, entry);
    if (_entries.length > _maxEntries) _entries.removeRange(_maxEntries, _entries.length);
    notifyListeners();
    await _save();
  }

  Future<void> addExtractionResult(Map<String, dynamic> result, ExtractOptions options) async {
    final now = DateTime.now();
    final rawOutputs = (result['outputs'] as List<Object?>? ?? const []);
    final outputs = rawOutputs.whereType<Map<Object?, Object?>>().toList(growable: false);
    final first = outputs.isNotEmpty ? outputs.first : null;
    final count = outputs.length;
    final name = first == null
        ? '解压结果'
        : (count == 1 ? (first['name'] as String? ?? '解压结果') : '$count 个输出');
    final displayPath = first == null ? '' : (first['displayPath'] as String? ?? '');
    final compressed = (result['compressedBytes'] as num?)?.toInt() ?? 0;
    final bytesExtracted = (result['bytesExtracted'] as num?)?.toInt() ?? 0;
    final files = (result['filesExtracted'] as num?)?.toInt() ?? 0;
    final skippedArchives = (result['skippedArchives'] as num?)?.toInt() ?? 0;
    final skippedEntries = (result['skippedEntries'] as num?)?.toInt() ?? 0;
    final expansion = compressed > 0 && bytesExtracted > 0 ? bytesExtracted / compressed : 0.0;
    final summaryParts = <String>[
      '解压 $files 个文件',
      '冲突策略：${options.conflictOption.label}',
      if (options.hasDictionary) '使用字典',
      if (skippedArchives > 0) '跳过 $skippedArchives 个归档',
      if (skippedEntries > 0) '跳过 $skippedEntries 项',
    ];
    final entry = HistoryEntry(
      id: 'h_${now.microsecondsSinceEpoch}',
      type: 'extract',
      name: name,
      displayPath: count > 1 && displayPath.isNotEmpty ? '$displayPath 等' : displayPath,
      uri: first == null ? '' : (first['uri'] as String? ?? ''),
      inputBytes: compressed,
      outputBytes: bytesExtracted,
      elapsedMs: (result['elapsedMs'] as num?)?.toInt() ?? 0,
      timestamp: now.millisecondsSinceEpoch,
      summary: summaryParts.join(' · '),
      ratio: expansion,
      outputCount: count,
      isDirectory: first == null ? true : (first['isDirectory'] as bool? ?? false),
    );
    _entries.insert(0, entry);
    if (_entries.length > _maxEntries) _entries.removeRange(_maxEntries, _entries.length);
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> clear() async {
    _entries.clear();
    notifyListeners();
    await _save();
  }

  String get savedSummary => formatBytes(totalSavedBytes);
}
