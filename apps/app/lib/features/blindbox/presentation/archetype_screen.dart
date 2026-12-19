import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/repo_widgets.dart';
import '../../../core/widgets/ui.dart';

/// 极客成分鉴定名片：称号 + 三条成分进度条 + 数据统计 + 伪二维码分享图。
class ArchetypeScreen extends ConsumerWidget {
  const ArchetypeScreen({super.key});
  List<(String, int)> _bars(ArchetypeCard c) {
    final w = [c.matchedPercent, c.stats['Star 收藏'] ?? 1, c.stats['夜间活跃'] ?? 1];
    final total = w.reduce((a, b) => a + b);
    final raw = w.map((x) => x / total * 100).toList();
    final floor = raw.map((x) => x.floor()).toList();
    var rem = 100 - floor.reduce((a, b) => a + b);
    for (final e in raw.asMap().entries.toList()..sort((a, b) => b.value.compareTo(a.value))) {
      if (rem-- <= 0) break;
      floor[e.key]++;
    }
    const labels = ['开源萌新', '捡垃圾大师', '卷王'];
    return List.generate(3, (i) => (labels[i], floor[i]));
  }
  int _seedOf(String s) => s.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);

  @override Widget build(BuildContext context, WidgetRef ref) {
    final archetype = ref.watch(archetypeProvider);
    final state = ref.watch(appStateProvider);
    final bars = _bars(archetype);
    return SubPage( title: '极客成分名片', scroll: true,
      padding: EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, MediaQuery.of(context).padding.bottom + 96),
      body: col([ Container( padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(gradient: LinearGradient(colors: AppColors.covers[5]), borderRadius: BorderRadius.circular(AppRadius.xxl), boxShadow: AppShadows.floating), child: col([
            row([AppAvatar(text: state.userName, colorIndex: 2, size: 52), hgap(AppSpacing.md), fill(col([t(state.userName, AppTextStyles.title, max: 2), t('@${state.userLogin}', AppTextStyles.small, max: 2)]))]),
            vgap(AppSpacing.md), t(archetype.title, AppTextStyles.h1, max: 2), vgap(4), t(archetype.subtitle, AppTextStyles.small, max: 2), vgap(AppSpacing.md),
            row([TagPill(label: '${archetype.matchedPercent}%', tone: TagTone.dark, fontSize: 11), hgap(AppSpacing.sm), fill(col([t('成分匹配', AppTextStyles.small), vgap(4), ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: archetype.matchedPercent / 100, minHeight: 6, backgroundColor: Colors.white.withValues(alpha: 0.25), color: Colors.white))]))]),
            vgap(AppSpacing.sm), t(archetype.matchedDesc, AppTextStyles.small, max: 2), vgap(AppSpacing.md),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in archetype.traits) TagPill(label: tag, tone: TagTone.dark, fontSize: 10)]), ]), ), vgap(AppSpacing.md),
        GlassCard(child: row([StatBlock(value: '${archetype.stats['Star 收藏'] ?? 0}', label: 'Star 收藏'), StatBlock(value: '${state.followedAuthors.length}', label: '关注博主'), StatBlock(value: '${archetype.stats['浏览仓库'] ?? 0}', label: '浏览仓库')], main: MainAxisAlignment.spaceAround)),
        vgap(AppSpacing.md),
        Container(key: const ValueKey('archetype-bars'), child: card([t('成分明细 · ${archetype.period}', AppTextStyles.title), vgap(AppSpacing.sm), for (final b in bars) _BarRow(label: b.$1, percent: b.$2)])),
        vgap(AppSpacing.md),
        GlassCard(child: row([CustomPaint(size: const Size(108, 108), painter: _QrPainter(_seedOf('${state.userLogin}/${archetype.title}'))), hgap(AppSpacing.md), fill(col([t('扫码测你的极客成分', AppTextStyles.title), vgap(2), t('小 github 叔 · GitUncle', AppTextStyles.small)]))])),
        vgap(AppSpacing.lg), PrimaryButton(label: '分享成分名片', icon: Icons.share_rounded, onTap: () => _share(context, archetype)), ]), );
  }

  /// 分享名片文案；系统分享面板不可用时回退到剪贴板复制。
  Future<void> _share(BuildContext context, ArchetypeCard archetype) async {
    final text = '「${archetype.title}」${archetype.subtitle}\n${archetype.matchedDesc}';
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) toast(context, '分享面板不可用，已复制到剪贴板');
    }
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({required this.label, required this.percent});
  final String label;
  final int percent;
  @override Widget build(BuildContext context) => Padding( padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: row([
          fill(t(label, AppTextStyles.small)), t('$percent%', AppTextStyles.label), hgap(AppSpacing.sm),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: percent / 100, minHeight: 6, backgroundColor: AppColors.surfaceSunken, color: AppColors.brand))),
        ]), );
}

/// 21×21 确定性伪二维码：种子由登录名 / 称号推导，不引第三方依赖。
class _QrPainter extends CustomPainter {
  _QrPainter(this.seed);
  final int seed;
  static const n = 21;
  bool _bit(int x, int y) {
    var r = seed ^ (x * 73856093) ^ (y * 19349663);
    r ^= r << 13;
    r ^= r >> 17;
    r ^= r << 5;
    return (r & 1) == 1;
  }
  @override void paint(Canvas canvas, Size size) {
    final cell = size.width / n, paint = Paint()..color = AppColors.ink;
    for (var x = 0; x < n; x++) {
      for (var y = 0; y < n; y++) {
        if (_bit(x, y)) canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
      }
    }
  }
  @override bool shouldRepaint(_QrPainter old) => old.seed != seed;
}
