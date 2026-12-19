import 'package:material_ui/material_ui.dart';

/// GitUncle 设计 token —— 唯一事实来源。所有颜色 / 圆角 / 间距 / 字号只能从本文件取。
class AppColors {
  AppColors._();

  static const Color brand = Color(0xFFFF5A36), brandSoft = Color(0xFFFFF1EC), brandDeep = Color(0xFFE0441F), flame = Color(0xFFFF7A1A), amber = Color(0xFFF5A524), success = Color(0xFF22C55E), successSoft = Color(0xFFE8F8EE), danger = Color(0xFFEF4444), info = Color(0xFF3B82F6), infoSoft = Color(0xFFEAF2FF), purple = Color(0xFF7C5CFF), purpleSoft = Color(0xFFF0ECFF);
  static const Color ink = Color(0xFF14161A), inkSecondary = Color(0xFF5B616E), inkTertiary = Color(0xFF9AA1AD), inkInverse = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF), surfaceMuted = Color(0xFFF4F5F7), surfaceSunken = Color(0xFFECEEF2), line = Color(0xFFECEEF2), lineStrong = Color(0xFFDDE1E7), overlay = Color(0x8C14161A), scrim = Color(0x6614161A);
  /// Round-8 iOS 26 风格：全站浅灰底 + 0.5px 发丝线。
  static const Color bg = Color(0xFFF5F5F7), hairline = Color(0xFFE5E5EA);

  static const List<Color> bgGradient = [Color(0xFFF5F5F7), Color(0xFFF5F5F7), Color(0xFFF5F5F7)];
  static const List<Color> welcomeGradient = [Color(0xFFFFE9E4), Color(0xFFFFF3EC), Color(0xFFE9F2FF)];
  static const List<Color> authGradient = [Color(0xFFEFF7FF), Color(0xFFF3F0FF), Color(0xFFFFF1F3)];

  static const List<List<Color>> covers = [ [Color(0xFFFF8A5B), Color(0xFFFF3D6E)], [Color(0xFF5B8DEF), Color(0xFF7C5CFF)], [Color(0xFF22C55E), Color(0xFF14B8A6)],
    [Color(0xFF1F2937), Color(0xFF4B5563)], [Color(0xFFF59E0B), Color(0xFFEF4444)], [Color(0xFF0EA5E9), Color(0xFF6366F1)], [Color(0xFFEC4899), Color(0xFF8B5CF6)],
    [Color(0xFF10B981), Color(0xFF3B82F6)], ];

  static const Map<String, Color> languageColors = {
    'TypeScript': Color(0xFF3178C6), 'JavaScript': Color(0xFFF1E05A), 'Python': Color(0xFF3572A5), 'Rust': Color(0xFFDEA584), 'Go': Color(0xFF00ADD8), 'Swift': Color(0xFFF05138),
    'Kotlin': Color(0xFFA97BFF), 'Java': Color(0xFFB07219), 'C++': Color(0xFFF34B7D), 'C#': Color(0xFF178600), 'Dart': Color(0xFF00B4AB), 'Shell': Color(0xFF89E051),
    'HTML': Color(0xFFE34C26), 'CSS': Color(0xFF563D7C), 'Ruby': Color(0xFF701516), 'Vue': Color(0xFF41B883), 'Zig': Color(0xFFEC915C), 'Lua': Color(0xFF000080), };

  static Color languageColor(String? language) => languageColors[language] ?? inkTertiary;
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4, sm = 8, md = 12, lg = 16, xl = 20, xxl = 24, xxxl = 32, page = 16;
}

class AppRadius {
  AppRadius._();
  static const double sm = 10, md = 14, lg = 18, xl = 22, xxl = 28, pill = 999;
  static const BorderRadius card = BorderRadius.all(Radius.circular(22));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(999));
  static const BorderRadius input = BorderRadius.all(Radius.circular(16));
}

class AppShadows {
  AppShadows._();
  /// 发丝级投影：1px 模糊 + 0.5px 下偏，替代厚灰阴影。
  static const List<BoxShadow> hairline = [BoxShadow(color: Color(0x08000000), blurRadius: 1, offset: Offset(0, 0.5))];
  static const List<BoxShadow> card = hairline;
  static const List<BoxShadow> soft = [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 1))];
  static const List<BoxShadow> floating = [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 6))];
  static const List<BoxShadow> brandGlow = [BoxShadow(color: Color(0x40FF5A36), blurRadius: 20, offset: Offset(0, 8))];
}

/// 主字体族（Latin / 数字 / 符号）：打包 Roboto（Apache-2.0，见 assets/fonts/Roboto_LICENSE.txt）。
/// 显式指定主字体，避免无主 fontFamily 时数字/Latin 在回退链末尾落到 NotoEmoji
/// （其数字 advance 1.27em、且缺 '.' / '%' / 拉丁字母，渲染出超宽空格与数字拆散观感）。
const String kAppFont = 'Roboto';

/// 字体兜底：中文优先 PingFang SC / Noto Sans CJK，最后回落到 NotoEmoji 轮廓字形（彩色 emoji 在测试环境不支持，用单色轮廓兜底）。
const List<String> kFontFallback = ['PingFang SC', 'Noto Sans CJK SC', 'Noto Sans SC', 'Microsoft YaHei', 'NotoEmoji'];

/// 等宽字体族（代码 / JSON / 编辑器正文）：ASCII 走 JetBrainsMono，CJK 与 emoji 回落到 [kFontFallback]。
const String kMonoFont = 'JetBrainsMono';

TextStyle appText({double size = 14, FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double? height, double? letterSpacing, TextDecoration? decoration}) =>
    TextStyle(fontFamily: kAppFont, fontSize: size, fontWeight: weight, color: color, height: height ?? 1.35, letterSpacing: letterSpacing, decoration: decoration, fontFamilyFallback: kFontFallback);

/// 等宽文本样式：代码块 / JSON / 编辑器正文专用，CJK 与 emoji 自动回退到 [kFontFallback]。
TextStyle monoText({double size = 14, FontWeight weight = FontWeight.w400, Color color = AppColors.ink, double? height, double? letterSpacing, TextDecoration? decoration}) =>
    TextStyle(fontFamily: kMonoFont, fontSize: size, fontWeight: weight, color: color, height: height ?? 1.35, letterSpacing: letterSpacing, decoration: decoration, fontFamilyFallback: kFontFallback);

/// 等宽数字：Star 数 / 涨星胶囊 / 统计块等数字场景，避免位数变化时宽度抖动。
TextStyle tabular(TextStyle s) => s.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

class AppTextStyles {
  AppTextStyles._();
  static final TextStyle hero = appText(size: 30, weight: FontWeight.w800, height: 1.2);
  static final TextStyle h1 = appText(size: 24, weight: FontWeight.w800, height: 1.25);
  static final TextStyle h2 = appText(size: 20, weight: FontWeight.w700, height: 1.3);
  static final TextStyle h3 = appText(size: 17, weight: FontWeight.w700, height: 1.35);
  static final TextStyle title = appText(size: 15, weight: FontWeight.w700, height: 1.4);
  static final TextStyle body = appText(size: 14, weight: FontWeight.w400, height: 1.5);
  static final TextStyle bodyStrong = appText(size: 14, weight: FontWeight.w600, height: 1.45);
  static final TextStyle small = appText(size: 12, weight: FontWeight.w400, height: 1.4, color: AppColors.inkSecondary);
  static final TextStyle tiny = appText(size: 11, weight: FontWeight.w500, height: 1.3, color: AppColors.inkTertiary);
  static final TextStyle micro = appText(size: 10, weight: FontWeight.w600, height: 1.2, color: AppColors.inkTertiary);
  static final TextStyle label = appText(size: 13, weight: FontWeight.w600, height: 1.3);
  static final TextStyle button = appText(size: 15, weight: FontWeight.w700, height: 1.2);
  /// 等宽数字样式（Star / 涨星 / 统计数字）。
  static final TextStyle num = tabular(appText(size: 13, weight: FontWeight.w800));
}

/// 全局 Material 3 主题：seed 品牌橙，字体兜底 Noto Sans CJK
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.brand, brightness: Brightness.light, primary: AppColors.brand, surface: AppColors.surface, onSurface: AppColors.ink);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: AppColors.bgGradient.first, fontFamily: kAppFont, fontFamilyFallback: kFontFallback, splashFactory: InkSparkle.splashFactory);
  return base.copyWith( textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink, fontFamily: kAppFont, fontFamilyFallback: kFontFallback),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0, foregroundColor: AppColors.ink), );
}
