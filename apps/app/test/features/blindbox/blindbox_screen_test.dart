import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/core/providers/catalog.dart';
import 'package:gituncle/features/blindbox/presentation/blindbox_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('开盒后揭晓仓库名与详情入口', (tester) async {
    final container = ProviderContainer();
    final repo = container.read(blindboxProvider);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const BlindboxScreen()),
      ),
    );

    await tester.tap(find.text('开盒'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.textContaining(repo.name), findsWidgets);
    expect(find.text('去项目详情'), findsOneWidget);
  });
}
