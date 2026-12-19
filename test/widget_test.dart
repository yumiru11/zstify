import 'package:flutter_test/flutter_test.dart';

import 'package:zstify/core/formatters.dart';

void main() {
  test('formatBytes produces human readable sizes', () {
    expect(formatBytes(0), '0 B');
    expect(formatBytes(1023), '1023 B');
    expect(formatBytes(1024), '1.0 KB');
    expect(formatBytes(1536 * 1024), '1.5 MB');
  });

  test('formatRatio and formatDuration handle edge cases', () {
    expect(formatRatio(0), '—');
    expect(formatRatio(2.485), '2.48×');
    expect(formatDuration(500), '500 毫秒');
    expect(formatDuration(2500), '2.5 秒');
  });
}
