// 相对时间属性（I11）。
import 'package:glados/glados.dart';

import 'package:gituncle/core/utils/format.dart';

void main() {
  group('I11 formatRelativeTime', () {
    test('now 本身 → 「刚刚」', () {
      final now = DateTime.utc(2026, 12, 17, 10, 30);
      expect(formatRelativeTime(now.toIso8601String(), now: now), '刚刚');
    });

    test('未来时间不崩溃且归入「刚刚」', () {
      final now = DateTime.utc(2026, 12, 17, 10, 30);
      final future = now.add(const Duration(hours: 5));
      expect(() => formatRelativeTime(future.toIso8601String(), now: now), returnsNormally);
      expect(formatRelativeTime(future.toIso8601String(), now: now), '刚刚');
    });

    Glados<DateTime>(any.dateTime).test('fuzz 时间点输出属于已知相对时间集合', (date) {
      final now = DateTime.utc(2026, 12, 17, 10, 30);
      final out = formatRelativeTime(date.toIso8601String(), now: now);
      expect(
        out == '刚刚' ||
            out.contains('分钟前') ||
            out.contains('小时前') ||
            out.contains('天前') ||
            RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(out),
        isTrue,
        reason: '未识别的相对时间输出：$out',
      );
    });
  });
}
