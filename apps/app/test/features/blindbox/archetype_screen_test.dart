import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/blindbox/presentation/archetype_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('成分名片展示主称号', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: const ArchetypeScreen()),
      ),
    );

    expect(find.text('AI 炼丹师 × 赛博仓鼠'), findsOneWidget);
    expect(find.text('生成分享图'), findsOneWidget);
  });
}
