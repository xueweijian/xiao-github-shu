import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/welcome/presentation/welcome_screen.dart';

void main() {
  testWidgets('欢迎页展示 slogan 与登录按钮', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: WelcomeScreen())));

    expect(find.text('先看效果，再逛源码'), findsOneWidget);
    expect(find.text('连接 GitHub 账号登录'), findsOneWidget);
    expect(find.text('中国首家小红书形态开源发现社区'), findsOneWidget);
  });

  testWidgets('吉祥物为 CustomPaint 几何插画并保留 emoji 兜底', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: WelcomeScreen())));

    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('🐙'), findsOneWidget);
  });
}
