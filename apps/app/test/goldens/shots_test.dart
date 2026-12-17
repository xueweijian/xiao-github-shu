@TestOn('vm')
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/app/theme/tokens.dart';
import 'package:gituncle/app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 真机尺寸截图（390x844 @2x），用系统 Noto CJK 字体，输出到 test/goldens/shots/*.png。
/// 运行：flutter test --update-goldens test/goldens/shots_test.dart （有无 --update-goldens 都会写 PNG，便于 compare-shots.sh 使用）
Future<void> _loadSystemFonts() async {
  Future<void> tryLoad(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var added = false;
    for (final p in paths) {
      final f = File(p);
      if (f.existsSync()) {
        final bytes = f.readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
        added = true;
        break;
      }
    }
    if (added) {
      try {
        await loader.load();
      } catch (_) {}
    }
  }

  await tryLoad('Roboto', ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc', '/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc']);
  await tryLoad('MaterialIcons', ['/home/user/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  await tryLoad('packages/cupertino_icons/assets/CupertinoIcons', ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc']);
  await tryLoad('NotoSansCJK', ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc']);
}

void main() {
  final shots = <String, String>{
    '15a-welcome': '/welcome',
    '15b-auth': '/auth/github',
    '01a-discover': '/discover',
    '01b-hot': '/hot',
  };

  for (final entry in shots.entries) {
    testWidgets('shot ${entry.key}', (tester) async {
      await _loadSystemFonts();
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final key = GlobalKey();
      final router = createRouter(initialLocation: entry.value);
      await tester.pumpWidget(ProviderScope(child: RepaintBoundary(key: key, child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildAppTheme(), routerConfig: router))));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));

      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
      if (image != null) {
        final data = await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.png));
        final dir = Directory('test/goldens/shots')..createSync(recursive: true);
        File('${dir.path}/${entry.key}.png').writeAsBytesSync(data!.buffer.asUint8List());
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
