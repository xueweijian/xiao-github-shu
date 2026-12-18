// 展示格式化属性（I9）。
import 'package:glados/glados.dart';

import 'package:gituncle/core/utils/format.dart';
import 'support/gen.dart';

/// 从紧凑计数串反解数值：k → ×1000，M → ×1000000。
double parseCount(String text) {
  if (text.endsWith('k')) return double.parse(text.substring(0, text.length - 1)) * 1000;
  if (text.endsWith('M')) return double.parse(text.substring(0, text.length - 1)) * 1000000;
  return double.parse(text);
}

void main() {
  group('I9 formatCount', () {
    Glados<int>(any.intInRange(0, 100000000)).test('x>=0 输出非空、紧凑，反解误差 <=5%', (x) {
      final out = formatCount(x);
      expect(out, isNotEmpty);
      expect(out.length, lessThanOrEqualTo(8));
      final recovered = parseCount(out);
      if (x == 0) {
        expect(recovered, 0);
      } else {
        expect((recovered - x).abs() / x, lessThanOrEqualTo(0.05),
            reason: '$x → $out 误差超 5%');
      }
    });

    Glados<int>(any.intInRange(0, 100000000)).test('>=1000 以 k / M 结尾；<1000 为纯整数串', (x) {
      final out = formatCount(x);
      if (x >= 1000) {
        expect(out.endsWith('k') || out.endsWith('M'), isTrue);
      } else {
        expect(out, isNot(contains(RegExp(r'[kM]'))));
      }
    });
  });

  group('I9 formatDelta', () {
    test('delta<=0 返回 0', () {
      expect(formatDelta(0), '0');
      expect(formatDelta(-1), '0');
      expect(formatDelta(-999), '0');
    });

    Glados<int>(any.intInRange(1, 100000000)).test('正 delta 带 + 前缀且非空', (x) {
      final out = formatDelta(x);
      expect(out, startsWith('+'));
      expect(out, isNotEmpty);
    });
  });

  group('I9 formatTag', () {
    Glados<String>(fuzzTextGen()).test('幂等：两次调用结果相同', (tag) {
      expect(formatTag(formatTag(tag)), formatTag(tag));
    });
  });

  group('I9 truncateMiddle', () {
    Glados2<String, int>(fuzzTextGen(), any.intInRange(1, 40))
        .test('结果长度 <= max；未超长时原样返回', (text, max) {
      final out = truncateMiddle(text, max);
      expect(out.length, lessThanOrEqualTo(max));
      if (text.length <= max) expect(out, text);
    });
  });

  group('I9 formatPercent', () {
    Glados<double>(any.doubleInRange(0, 1)).test('输出 0%~100%；ratio∈[0,1] 解析值在 [0,100]', (ratio) {
      final out = formatPercent(ratio);
      expect(out, endsWith('%'));
      final value = double.parse(out.substring(0, out.length - 1));
      expect(value, greaterThanOrEqualTo(0));
      expect(value, lessThanOrEqualTo(100));
    });
  });
}
