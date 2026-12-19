// 紧凑计数属性：幂等、k/M 分界、反解误差；旧入口转发一致。
import 'package:glados/glados.dart';

import 'package:gituncle/core/utils/format.dart';

double _parseCount(String text) {
  if (text.endsWith('k')) return double.parse(text.substring(0, text.length - 1)) * 1000;
  if (text.endsWith('M')) return double.parse(text.substring(0, text.length - 1)) * 1000000;
  return double.parse(text);
}

void main() {
  Glados<int>(any.intInRange(0, 100000000)).test('两次调用产出同一字符串（幂等）', (x) {
    expect(formatCompactNumber(x), formatCompactNumber(x));
  });

  Glados<int>(any.intInRange(0, 100000000)).test('>=1000 以 k/M 结尾；<1000 为纯整数串', (x) {
    final out = formatCompactNumber(x);
    if (x >= 1000) {
      expect(out.endsWith('k') || out.endsWith('M'), isTrue);
    } else {
      expect(out, isNot(contains(RegExp(r'[kM]'))));
    }
  });

  Glados<int>(any.intInRange(1, 100000000)).test('反解误差 ≤5%', (x) {
    final recovered = _parseCount(formatCompactNumber(x));
    expect((recovered - x).abs() / x, lessThanOrEqualTo(0.05), reason: '$x 换算误差超 5%');
  });

  Glados<int>(any.intInRange(0, 100000000)).test('formatCount 旧入口与新函数结果一致', (x) {
    expect(formatCount(x), formatCompactNumber(x));
  });
}
