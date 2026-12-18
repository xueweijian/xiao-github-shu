@TestOn('vm')
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gituncle/app/router.dart';
import 'package:gituncle/app/theme/tokens.dart';
import 'package:gituncle/core/providers/app_state.dart';

/// 真机尺寸截图（390x844 逻辑像素 @2x，physicalSize 780x1688），
/// 用系统 Noto CJK + MaterialIcons 字体，输出到 test/goldens/shots/*.png。
/// 运行：flutter test test/goldens/shots_test.dart （无论是否 --update-goldens 都会写 PNG）。

Future<void> _tryLoadFont(String family, List<String> paths) async {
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
    } catch (_) {
      // 字体加载失败不阻断截图（Color emoji 在 flutter_tester 常不支持）。
    }
  }
}

/// 加载 bundle 内字体资产：优先直接读磁盘（测试 CWD 为包根），失败再走 rootBundle。
/// flutter_tester 不会自动注册 pubspec `fonts:` 声明的字体，需手动 FontLoader.load。
Future<void> _tryLoadAssetFont(String family, String assetPath) async {
  ByteData? data;
  final f = File(assetPath);
  if (f.existsSync()) {
    data = ByteData.view(Uint8List.fromList(f.readAsBytesSync()).buffer);
  } else {
    try {
      data = await rootBundle.load(assetPath);
    } catch (_) {
      data = null;
    }
  }
  if (data == null) return;
  final loader = FontLoader(family)..addFont(Future.value(data));
  try {
    await loader.load();
  } catch (_) {
    // 字体加载失败不阻断截图，保留现状。
  }
}

Future<void> _loadSystemFonts() async {
  await _tryLoadFont('Roboto', [
    '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
    '/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc',
  ]);
  await _tryLoadFont('NotoSansCJK', [
    '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  ]);
  await _tryLoadFont('MaterialIcons', [
    '/home/user/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  await _tryLoadFont('packages/cupertino_icons/assets/CupertinoIcons', [
    '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  ]);
  // NotoEmoji 单色轮廓字体：flutter_tester 不支持 NotoColorEmoji（CBDT 位图），
  // 用 bundle 内的单色轮廓 NotoEmoji 兜底，避免截图里 emoji 渲染成 tofu 方框。
  await _tryLoadAssetFont('NotoEmoji', 'assets/fonts/NotoEmoji-Regular.ttf');
}

/// 单条截图配置：名称、初始路由、预置的赞/星标/授权态。
class _Shot {
  const _Shot(
    this.name,
    this.location, {
    this.likeIds = const [],
    this.starIds = const [],
  });

  final String name;
  final String location;
  final List<String> likeIds;
  final List<String> starIds;
}

final List<_Shot> _shots = [
  // 01 发现 / 热榜
  _Shot('01a-discover', '/discover'),
  _Shot('01b-hot', '/hot'),
  // 02 硬件 / 下载中心
  _Shot('02a-hardware', '/hardware'),
  _Shot('02b-download', '/repo/mochidiffusion/download'),
  // 03 斗兽场 / 平替
  _Shot('03a-arena', '/arena'),
  _Shot('03b-alternatives', '/alternatives'),
  // 04 详情 / 源码
  _Shot('04a-detail', '/repo/mochidiffusion',
      likeIds: ['mochidiffusion'], starIds: ['mochidiffusion']),
  _Shot('04b-source', '/repo/openmtp/source'),
  // 05 代码阅读器 / 可视化
  _Shot('05a-codereader', '/repo/mochidiffusion/code'),
  _Shot('05b-visualizations', '/visualizations'),
  // 06 Star 宝库 / 健康报告
  _Shot('06a-stargarden', '/star-garden', starIds: [
    'mochidiffusion', 'openmtp', 'ruff', 'immich', 'syncthing',
  ]),
  _Shot('06b-health', '/repo/legacy-tool/health'),
  // 07 发布 / AI 工坊
  _Shot('07a-publish', '/publish'),
  _Shot('07b-publish-ai', '/publish/ai'),
  // 08 每日盲盒 / 成分名片
  _Shot('08a-blindbox', '/blindbox'),
  _Shot('08b-archetype', '/archetype'),
  // 09 选择发布 / 许愿池
  _Shot('09a-publish-select', '/publish/select'),
  _Shot('09b-wishlist', '/wishlist'),
  // 10 私人笔记 / 编辑器
  _Shot('10a-notes', '/notes'),
  _Shot('10b-note-editor', '/notes/editor?id=n1'),
  // 11 我的 / 宝藏博主
  _Shot('11a-profile', '/me',
      likeIds: ['ruff'], starIds: ['mochidiffusion', 'openmtp']),
  _Shot('11b-bloggers', '/bloggers'),
  // 12 搜索 / 收藏合集
  _Shot('12a-search', '/search'),
  _Shot('12b-collections', '/collections'),
  // 13 消息 / 组队求贤
  _Shot('13a-messages', '/messages'),
  _Shot('13b-teamup', '/team-up'),
  // 14 欢迎 / 授权
  _Shot('14a-welcome', '/welcome'),
  _Shot('14b-auth', '/auth/github'),
];

void main() {
  for (final shot in _shots) {
    testWidgets('shot ${shot.name}', (tester) async {
      await _loadSystemFonts();
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      // 预置用户态：赞过 / 星标 / GitHub 授权。
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(appStateProvider.notifier);
      for (final id in shot.likeIds) {
        notifier.toggleLike(id);
      }
      for (final id in shot.starIds) {
        notifier.toggleStar(id);
      }

      final key = GlobalKey();
      final router = createRouter(initialLocation: shot.location);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: RepaintBoundary(
            key: key,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(),
              routerConfig: router,
            ),
          ),
        ),
      );
      // 两轮动画/进场结束。
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));

      // 回归断言：任何 RenderFlex 溢出 / 布局异常都必须让该屏测试失败（lib 侧已修，不允许 takeException 掩盖）。
      final overflowErrors = <Object>[];
      Object? ex;
      while ((ex = tester.takeException()) != null) {
        overflowErrors.add(ex!);
      }
      expect(overflowErrors, isEmpty, reason: '${shot.name} 存在布局异常');
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
      if (image != null) {
        final data =
            await tester.runAsync(() => image.toByteData(format: ui.ImageByteFormat.png));
        final dir = Directory('test/goldens/shots')..createSync(recursive: true);
        File('${dir.path}/${shot.name}.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
