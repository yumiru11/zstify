import 'dart:ui' show Color;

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

String formatDuration(num milliseconds) {
  final ms = milliseconds.round();
  if (ms < 1000) return '$ms 毫秒';
  if (ms < 60 * 1000) {
    final s = ms / 1000;
    return s >= 10 ? '${s.toStringAsFixed(0)} 秒' : '${s.toStringAsFixed(1)} 秒';
  }
  final minutes = ms ~/ 60000;
  final seconds = ((ms % 60000) / 1000).round();
  if (minutes >= 60) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '$hours 小时 $mins 分';
  }
  return '$minutes 分 $seconds 秒';
}

String formatEta(int? milliseconds) {
  if (milliseconds == null || milliseconds <= 0) return '计算中';
  if (milliseconds < 1000) return '不到 1 秒';
  return '约 ${formatDuration(milliseconds)}';
}

String formatRatio(double ratio) {
  if (ratio <= 0) return '—';
  if (ratio >= 10) return '${ratio.toStringAsFixed(1)}×';
  return '${ratio.toStringAsFixed(2)}×';
}

String formatPercent(double value, {int decimals = 1}) {
  return '${value.toStringAsFixed(decimals)}%';
}

String formatDateTime(DateTime time) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(time.year, time.month, time.day);
  final hm = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  final diff = today.difference(day).inDays;
  if (diff == 0) return '今天 $hm';
  if (diff == 1) return '昨天 $hm';
  if (time.year == now.year) return '${time.month}月${time.day}日 $hm';
  return '${time.year}年${time.month}月${time.day}日 $hm';
}

String formatShortTime(int milliseconds) {
  return formatDateTime(DateTime.fromMillisecondsSinceEpoch(milliseconds));
}

String formatLevelSummary(int level, {bool checksum = true, int threads = 1, bool ldm = false}) {
  final parts = <String>['等级 $level', '校验和${checksum ? '开' : '关'}', '线程 $threads'];
  if (ldm) parts.add('LDM');
  return parts.join(' · ');
}

String hexColor(Color color) {
  final value = color.toARGB32() & 0xFFFFFF;
  return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
