import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/utils/format.dart';

void main() {
  test('formatCount 千分位 / 万 / 千', () {
    expect(formatCount(0), '0');
    expect(formatCount(999), '999');
    expect(formatCount(8400), '8.4k');
    expect(formatCount(23200), '23.2k');
    expect(formatCount(552900), '552.9k');
    expect(formatCount(1200000), '1.2M');
  });

  test('formatDelta 只显示正增量', () {
    expect(formatDelta(0), '0');
    expect(formatDelta(-5), '0');
    expect(formatDelta(1200), '+1.2k');
  });

  test('formatTag 补 #', () {
    expect(formatTag('AI'), '#AI');
    expect(formatTag('#NAS'), '#NAS');
  });

  test('formatRelativeTime 相对时间', () {
    final now = DateTime(2026, 12, 17, 12);
    expect(formatRelativeTime('2026-12-17T11:59:30', now: now), '刚刚');
    expect(formatRelativeTime('2026-12-17T11:30:00', now: now), '30 分钟前');
    expect(formatRelativeTime('2026-12-17T06:00:00', now: now), '6 小时前');
    expect(formatRelativeTime('2026-12-14T12:00:00', now: now), '3 天前');
    expect(formatRelativeTime('2025-01-01T12:00:00', now: now), contains('2025'));
  });

  test('formatPercent / formatVotes', () {
    expect(formatPercent(0.567), '57%');
    expect(formatVotes(12345), isNotEmpty);
  });

  test('truncateMiddle 保留首尾', () {
    final out = truncateMiddle('a-very-very-long-repository-name-here', 16);
    expect(out.length, lessThanOrEqualTo(17));
    expect(out, contains('…'));
  });
}
