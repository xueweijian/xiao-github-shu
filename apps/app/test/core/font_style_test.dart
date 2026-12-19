// 问题 6 回归测试：
// 1) appText / monoText 必须有显式主 fontFamily，不能只靠 fontFamilyFallback；
// 2) 兜底链仍覆盖 CJK 系统族与 NotoEmoji；
// 3) 渲染出的文本不含连续多空格、不含被拆开的数字/小数（如 `1 . 2`、`5 5 2`、`1 0 0`）；
// 4) 打包 Roboto 下数字/Latin 宽度回到正常量级，不再回落到 NotoEmoji 的 1.27em 超宽 advance。
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/app/theme/tokens.dart';
import 'package:gituncle/features/profile/presentation/profile_screen.dart';

Future<void> _loadRoboto() async {
  const faces = [
    'assets/fonts/Roboto-Regular.ttf',
    'assets/fonts/Roboto-Medium.ttf',
    'assets/fonts/Roboto-Bold.ttf',
  ];
  final loader = FontLoader(kAppFont);
  for (final p in faces) {
    final f = File(p);
    if (f.existsSync()) {
      loader.addFont(Future.value(ByteData.view(Uint8List.fromList(f.readAsBytesSync()).buffer)));
    }
  }
  await loader.load();
}

double _measure(String text, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: ui.TextDirection.ltr,
  )..layout(maxWidth: 400);
  return tp.width;
}

void main() {
  setUpAll(_loadRoboto);

  test('appText / monoText 都带显式主 fontFamily，兜底链含 CJK 与 NotoEmoji', () {
    final body = appText(size: 14);
    expect(body.fontFamily, kAppFont);
    expect(body.fontFamily, 'Roboto');
    expect(body.fontFamilyFallback, contains('Noto Sans CJK SC'));
    expect(body.fontFamilyFallback, contains('PingFang SC'));
    expect(body.fontFamilyFallback, contains('NotoEmoji'));

    final mono = monoText(size: 14);
    expect(mono.fontFamily, kMonoFont);
    expect(mono.fontFamilyFallback, contains('NotoEmoji'));
  });

  test('Roboto 主字体下 `1.2k` / `552.9k` 宽度为正常 Latin 量级（非 NotoEmoji 超宽）', () {
    final style = appText(size: 14);
    final w1 = _measure('1.2k', style);
    final w2 = _measure('552.9k', style);
    // Roboto 数字 advance ≈0.56em；14px 下 `1.2k` 应明显小于 NotoEmoji 兜底的 ~56px。
    expect(w1, lessThan(30), reason: '1.2k 宽度 $w1 异常偏宽，疑似回落到 NotoEmoji');
    expect(w2, lessThan(52), reason: '552.9k 宽度 $w2 异常偏宽，疑似回落到 NotoEmoji');
  });

  testWidgets('个人中心渲染文本不含连续多空格与被拆开的数字', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ProfileScreen())));
    await tester.pump();

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((w) => w.data ?? '')
        .where((s) => s.isNotEmpty)
        .toList();

    expect(texts, isNotEmpty);
    final doubleSpace = RegExp(r' {2,}');
    final splitDigit = RegExp(r'\d\s+\d');
    final splitDecimal = RegExp(r'\d\s+\.|\.\s+\d');
    for (final s in texts) {
      expect(doubleSpace.hasMatch(s), isFalse, reason: '出现连续多空格：$s');
      expect(splitDigit.hasMatch(s), isFalse, reason: '出现被空格拆开的数字：$s');
      expect(splitDecimal.hasMatch(s), isFalse, reason: '出现被空格拆开的小数：$s');
    }
  });
}
