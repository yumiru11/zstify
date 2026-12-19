import 'dart:ui' show Color;

import '../l10n/l10n.dart';

String formatBytes(num bytes, {int decimals = 1}) {
  final value = bytes.toDouble();
  if (value < 0) return '—';
  if (value < 1024) return '${value.round()} B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var v = value / 1024;
  var idx = 0;
  while (v >= 1024 && idx < units.length - 1) {
    v /= 1024;
    idx++;
  }
  final text = v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(decimals);
  return '$text ${units[idx]}';
}

String formatSpeed(num bytesPerSecond) {
  if (bytesPerSecond <= 0) return '—';
  return '${formatBytes(bytesPerSecond)}/s';
}

String formatDuration(num milliseconds, AppLocalizations l10n) {
  final ms = milliseconds.round();
  if (ms < 1000) return l10n.fmtDurationMs(ms);
  if (ms < 60 * 1000) {
    final s = ms / 1000;
    return l10n.fmtDurationSeconds(s >= 10 ? s.toStringAsFixed(0) : s.toStringAsFixed(1));
  }
  final minutes = ms ~/ 60000;
  final seconds = ((ms % 60000) / 1000).round();
  if (minutes >= 60) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return l10n.fmtDurationHours(hours, mins);
  }
  return l10n.fmtDurationMinutes(minutes, seconds);
}

String formatEta(int? milliseconds, AppLocalizations l10n) {
  if (milliseconds == null || milliseconds <= 0) return l10n.fmtEtaCalculating;
  if (milliseconds < 1000) return l10n.fmtEtaUnderOneSecond;
  return l10n.fmtEtaAbout(formatDuration(milliseconds, l10n));
}

String formatRatio(double ratio) {
  if (ratio <= 0) return '—';
  if (ratio >= 10) return '${ratio.toStringAsFixed(1)}×';
  return '${ratio.toStringAsFixed(2)}×';
}

String formatPercent(double value, {int decimals = 1}) {
  return '${value.toStringAsFixed(decimals)}%';
}

String formatDateTime(DateTime time, AppLocalizations l10n) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(time.year, time.month, time.day);
  final hm = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  final diff = today.difference(day).inDays;
  if (diff == 0) return l10n.fmtToday(hm);
  if (diff == 1) return l10n.fmtYesterday(hm);
  if (time.year == now.year) return l10n.fmtMonthDay(time.month, time.day, hm);
  return l10n.fmtYearMonthDay(time.year, time.month, time.day, hm);
}

String formatShortTime(int milliseconds, AppLocalizations l10n) {
  return formatDateTime(DateTime.fromMillisecondsSinceEpoch(milliseconds), l10n);
}

String hexColor(Color color) {
  final value = color.toARGB32() & 0xFFFFFF;
  return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
