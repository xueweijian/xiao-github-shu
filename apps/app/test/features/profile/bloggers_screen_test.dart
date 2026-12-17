import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/profile/presentation/bloggers_screen.dart';

void main() {
  testWidgets('点关注后文案变为已关注', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: BloggersScreen())));

    await tester.scrollUntilVisible(find.text('关注'), 120.0, scrollable: find.byType(Scrollable).first);
    expect(find.text('关注'), findsWidgets);
    await tester.tap(find.text('关注').first);
    await tester.pump();

    expect(find.text('已关注'), findsWidgets);
  });
}
