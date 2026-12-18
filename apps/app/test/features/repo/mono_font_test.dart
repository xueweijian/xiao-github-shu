import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/app/theme/tokens.dart';

void main() {
  test('monoText 使用 JetBrainsMono 并保留 CJK / emoji 回退族', () {
    final style = monoText(size: 12);

    expect(style.fontFamily, kMonoFont);
    expect(style.fontFamily, 'JetBrainsMono');
    expect(style.fontFamilyFallback, contains('Noto Sans CJK SC'));
    expect(style.fontFamilyFallback, contains('NotoEmoji'));
  });

  test('monoText 行高与字号可配置', () {
    final style = monoText(size: 14, height: 1.5);

    expect(style.fontSize, 14);
    expect(style.height, 1.5);
  });
}
