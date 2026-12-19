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
Future<void> _tryLoadAssetFonts(String family, List<String> assetPaths) async {
  final loader = FontLoader(family);
  var any = false;
  for (final assetPath in assetPaths) {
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
    if (data != null) {
      loader.addFont(Future.value(data));
      any = true;
    }
  }
  if (!any) return;
  try {
    await loader.load();
  } catch (_) {
    // 字体加载失败不阻断截图，保留现状。
  }
}

/// 解析 Flutter SDK 根目录：优先 FLUTTER_ROOT 环境变量，其次从 Dart 可执行文件路径推导，
/// 再次查 hostedtoolcache 常见路径，最后 `which flutter`。
String? _resolveFlutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && Directory(env).existsSync()) return env;
  final exe = Platform.resolvedExecutable;
  final cacheIdx = exe.indexOf('/bin/cache/');
  if (cacheIdx > 0) return exe.substring(0, cacheIdx);
  final hosted = Directory('/opt/hostedtoolcache/flutter');
  if (hosted.existsSync()) {
    for (final entry in hosted.listSync()) {
      if (entry is Directory && File('${entry.path}/bin/flutter').existsSync()) return entry.path;
    }
  }
  try {
    final r = Process.runSync('which', ['flutter']);
    if (r.exitCode == 0) {
      final resolved = File(r.stdout.trim());
      if (resolved.existsSync()) {
        final real = resolved.resolveSymbolicLinksSync();
        final idx = real.indexOf('/bin/flutter');
        if (idx > 0) return real.substring(0, idx);
      }
    }
  } catch (_) {
    // 忽略 which 失败，走兜底路径。
  }
  return null;
}

/// 仓库内打包的 MaterialIcons 兜底（Apache 2.0，见同目录 MaterialIcons_LICENSE.txt）。
/// 这样 CI runner 上即使找不到 Flutter SDK 缓存目录，图标字形也与本机一致。
const String _kMaterialIconsAsset = 'assets/fonts/MaterialIcons-Regular.otf';

/// 仓库内打包的 Noto Sans CJK SC 子集兜底（OFL，仅覆盖 lib/ 与 assets/data 里出现过的字符）。
/// CI runner 装了 fonts-noto-cjk 时优先用系统完整字库；缺系统字库时用它保证中文度量一致。
const String _kCjkSubsetAsset = 'assets/fonts/NotoSansSC-ShotsSubset.otf';

/// MaterialIcons 字体候选路径：SDK 缓存（由 FLUTTER_ROOT 推导）→ 仓库内打包资产兜底。
List<String> _materialIconPaths() {
  final flutterRoot = _resolveFlutterRoot();
  final candidates = <String>[
    if (flutterRoot != null) '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '/opt/hostedtoolcache/flutter/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    _kMaterialIconsAsset,
  ];
  return candidates;
}

const List<String> _kCjkSystemPaths = [
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  '/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc',
];

/// 与 [kFontFallback] 对齐的 CJK 族名，加载同一 ttc 时一并注册，避免回退查找落空。
/// 注：主字体 Roboto 由仓库内打包 ttf 注册（见下），不再复用 CJK 字库度量。
const List<String> _kCjkFamilyNames = [
  'NotoSansCJK',
  'Noto Sans CJK SC',
  'Noto Sans SC',
  'PingFang SC',
  'Microsoft YaHei',
];

Future<void> _loadSystemFonts() async {
  // SHOTS_FORCE_ASSET_FONTS=1：强制走仓库内打包字体（模拟 CI runner 无系统字体的场景，用于自测兜底路径）。
  final forceAsset = Platform.environment['SHOTS_FORCE_ASSET_FONTS'] == '1';
  final cjkExists = !forceAsset && _kCjkSystemPaths.any((p) => File(p).existsSync());
  // 系统 CJK 优先（CI 装了 fonts-noto-cjk 即命中）；缺失时回退到仓库内打包的 Noto Sans SC 子集，
  // 保证中文度量与真机/本机一致，不再依赖本机绝对路径。
  final cjkPaths = cjkExists ? _kCjkSystemPaths : <String>[_kCjkSubsetAsset];
  if (!cjkExists) {
    // ignore: avoid_print
    print('[shots_test] 未找到系统 CJK 字体，回退仓库内子集 $_kCjkSubsetAsset');
  }
  for (final family in _kCjkFamilyNames) {
    await _tryLoadFont(family, cjkPaths);
  }
  final iconPaths = _materialIconPaths();
  if (!iconPaths.any((p) => File(p).existsSync())) {
    // 正常情况下不会走到：_materialIconPaths 末尾已带仓库内打包的 MaterialIcons 资产兜底。
    // ignore: avoid_print
    print('[shots_test] 警告：未找到 MaterialIcons 字体（${iconPaths.join(', ')}），矢量图标将回退为占位。');
  }
  await _tryLoadFont('MaterialIcons', iconPaths);
  await _tryLoadFont('packages/cupertino_icons/assets/CupertinoIcons', cjkPaths);
  // NotoEmoji 单色轮廓字体：flutter_tester 不支持 NotoColorEmoji（CBDT 位图），
  // 用 bundle 内的单色轮廓 NotoEmoji 兜底，避免截图里 emoji 渲染成 tofu 方框。
  await _tryLoadAssetFonts('NotoEmoji', ['assets/fonts/NotoEmoji-Regular.ttf']);
  // 主字体 Roboto（Latin / 数字 / 符号）：打包 ttf，与 pubspec `fonts:` 段一致。
  await _tryLoadAssetFonts('Roboto', [
    'assets/fonts/Roboto-Regular.ttf',
    'assets/fonts/Roboto-Medium.ttf',
    'assets/fonts/Roboto-Bold.ttf',
  ]);
  // 等宽字体：代码 / JSON / 编辑器正文；CJK 与 emoji 走 fontFamilyFallback 回退。
  await _tryLoadAssetFonts('JetBrainsMono', [
    'assets/fonts/JetBrainsMono-Regular.ttf',
    'assets/fonts/JetBrainsMono-Bold.ttf',
  ]);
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
  // 字体只加载一次：此前在每个 shot 的 testWidgets 里重复加载整份 Noto CJK（约 19MB × 5 个族名），
  // 28 屏连跑时进程内存持续膨胀并在第 16 屏左右被 OOM 杀掉（后续屏全部 did not complete）。
  setUpAll(() async {
    await _loadSystemFonts();
  });

  // 可选环境变量 SHOT_FILTER：只跑名称前缀匹配的截图（低内存/分批复跑用，不影响默认全量）。
  final filter = Platform.environment['SHOT_FILTER'];
  for (final shot in _shots) {
    if (filter != null && !shot.name.startsWith(filter)) continue;
    testWidgets('shot ${shot.name}', (tester) async {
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
