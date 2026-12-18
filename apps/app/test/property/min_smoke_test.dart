// 最小冒烟测试：验证 glados 1.1.7 在 Dart 3.14.3 / Flutter 3.50.3 下可以编译、
// 运行并产出确定性结果。若本文件编译失败，说明 glados 不可用，需回退到自研
// 确定性生成器（见 support/gen.dart 与 docs/09 顶部说明）。
import 'package:glados/glados.dart';

/// 含空串、中文、emoji、空白、标点、数字字母的字符集。
const String fuzzChars =
    'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
    ' 　\t\n中文简体汉字测试🚀🎉🔧#-_/:.，。!?';

/// glados 1.1.7 没有内置 String 默认生成器，需显式传入。
final Generator<String> fuzzText = any.stringOf(fuzzChars);

void main() {
  Glados<int>().test('abs(x) 恒非负', (x) {
    expect(x.abs() >= 0, isTrue);
  });

  Glados<String>(fuzzText).test('formatTag 幂等：两次调用结果相同', (tag) {
    String formatTag(String t) => t.startsWith('#') ? t : '#$t';
    expect(formatTag(formatTag(tag)), formatTag(tag));
  });
}
