// 紧凑计数边界换算：k / M 分界、0、负数、非数值。
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/utils/format.dart';

void main() {
  test('k / M 边界换算', () {
    expect(formatCompactNumber(0), '0');
    expect(formatCompactNumber(999), '999');
    expect(formatCompactNumber(1000), '1k');
    expect(formatCompactNumber(8600), '8.6k');
    expect(formatCompactNumber(86000), '86k');
    expect(formatCompactNumber(999999), '1000k');
    expect(formatCompactNumber(1000000), '1M');
    expect(formatCompactNumber(1500000), '1.5M');
  });

  test('负数保留负号；NaN / Infinity 归 0', () {
    expect(formatCompactNumber(-5), '-5');
    expect(formatCompactNumber(-8600), '-8.6k');
    expect(formatCompactNumber(double.nan), '0');
    expect(formatCompactNumber(double.infinity), '0');
    expect(formatCompactNumber(double.negativeInfinity), '0');
  });

  test('formatCount 旧入口转发到 formatCompactNumber（兼容既有调用）', () {
    expect(formatCount(86000), formatCompactNumber(86000));
    expect(formatCount(8600), formatCompactNumber(8600));
    expect(formatCount(999), formatCompactNumber(999));
  });

  test('formatDelta 只展示正增量', () {
    expect(formatDelta(0), '0');
    expect(formatDelta(-5), '0');
    expect(formatDelta(1200), '+1.2k');
  });
}
