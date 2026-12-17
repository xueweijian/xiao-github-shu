import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/profile/presentation/profile_screen.dart';

void main() {
  testWidgets('我的页展示用户名与快捷入口', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ProfileScreen())));

    expect(find.text('小 github 叔'), findsOneWidget);
    expect(find.text('私密笔记'), findsOneWidget);
    expect(find.text('宝藏博主'), findsOneWidget);
    expect(find.text('GitUncle v0.1.0 · Flutter'), findsOneWidget);
  });
}
