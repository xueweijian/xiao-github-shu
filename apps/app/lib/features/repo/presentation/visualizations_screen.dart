import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/catalog.dart';
import '../../../core/widgets/app_shell.dart';

/// 泛开源可视化：MCP 配置 / 字体预览 / 3D 模型三类可切换 showcase。
class VisualizationsScreen extends ConsumerStatefulWidget {
  const VisualizationsScreen({super.key, this.initialKind});

  final String? initialKind;

  @override
  ConsumerState<VisualizationsScreen> createState() => _VisualizationsScreenState();
}

VisualizationKind? _kindFrom(String? raw) {
  if (raw == null) return null;
  for (final k in VisualizationKind.values) {
    if (k.name == raw || k.label == raw) return k;
  }
  return null;
}

class _VisualizationsScreenState extends ConsumerState<VisualizationsScreen> {
  late VisualizationKind? _selected;
  double _fontWeight = 400;
  double _fontSize = 22;

  @override
  void initState() {
    super.initState();
    _selected = _kindFrom(widget.initialKind);
  }

  @override
  Widget build(BuildContext context) {
    final showcases = ref.watch(visualizationsProvider);
    final kinds = [for (final k in VisualizationKind.values) k];
    final selected = _selected ?? kinds.first;
    final list = showcases.where((s) => s.kind == selected).toList();

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const AppTopBar(title: '泛开源可视化'),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  itemCount: kinds.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, i) => Pill(
                    label: kinds[i].label,
                    emoji: kinds[i].emoji,
                    selected: selected == kinds[i],
                    onTap: () => setState(() => _selected = kinds[i]),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl),
                  children: [
                    if (list.isEmpty)
                      const GlassCard(
                        child: EmptyState(emoji: '🧩', title: '暂无可视化作品', description: '这个分类下还没有 showcase。'),
                      ),
                    for (final showcase in list)
                      _ShowcaseCard(
                        showcase: showcase,
                        onTap: () => context.push('/repo/${showcase.repo.id}'),
                        child: switch (showcase.kind) {
                          VisualizationKind.mcpConfig => _McpConfigBody(payload: showcase.payload),
                          VisualizationKind.fontPreview => _FontPreviewBody(
                              payload: showcase.payload,
                              weight: _fontWeight,
                              size: _fontSize,
                              onWeight: (v) => setState(() => _fontWeight = v),
                              onSize: (v) => setState(() => _fontSize = v),
                            ),
                          VisualizationKind.model3d => const _Model3dBody(),
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShowcaseCard extends StatelessWidget {
  const _ShowcaseCard({required this.showcase, required this.onTap, required this.child});

  final VisualizationShowcase showcase;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(showcase.kind.emoji, style: AppTextStyles.h3),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(showcase.headline, style: AppTextStyles.bodyStrong),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
            const SizedBox(height: AppSpacing.md),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Row(
                children: [
                  AppAvatar(text: showcase.repo.author.avatarText, colorIndex: showcase.repo.author.colorIndex, size: 28),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(showcase.repo.titleZh, style: AppTextStyles.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(showcase.repo.fullName, style: AppTextStyles.tiny),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.inkTertiary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _McpConfigBody extends StatelessWidget {
  const _McpConfigBody({required this.payload});

  final String payload;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassCard(
          color: AppColors.surfaceSunken,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SelectableText(
            payload,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.5),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        PrimaryButton(
          label: '一键复制 JSON 配置',
          icon: Icons.copy_rounded,
          height: 44,
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: payload));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已复制到剪贴板')));
            }
          },
        ),
      ],
    );
  }
}

class _FontPreviewBody extends StatelessWidget {
  const _FontPreviewBody({
    required this.payload,
    required this.weight,
    required this.size,
    required this.onWeight,
    required this.onSize,
  });

  final String payload;
  final double weight;
  final double size;
  final ValueChanged<double> onWeight;
  final ValueChanged<double> onSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(payload, style: AppTextStyles.small),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          color: AppColors.surfaceMuted,
          child: Text(
            '小 github 叔 GitUncle 先看效果再逛源码',
            style: TextStyle(
              fontFamily: payload,
              fontWeight: FontWeight.values[(weight / 100).round() - 1],
              fontSize: size,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Text('字重', style: AppTextStyles.tiny),
            Expanded(
              child: Slider(
                min: 100,
                max: 900,
                divisions: 8,
                value: weight,
                onChanged: onWeight,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Text('字号', style: AppTextStyles.tiny),
            Expanded(
              child: Slider(
                min: 14,
                max: 40,
                divisions: 13,
                value: size,
                onChanged: onSize,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Model3dBody extends StatelessWidget {
  const _Model3dBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: CustomPaint(
            size: Size.infinite,
            painter: _CubePainter(),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Web 端 WebGL / Android 端 Filament 渲染，当前为示意。',
          style: AppTextStyles.tiny,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _CubePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.brandDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final w = size.width * 0.45;
    final h = size.height * 0.45;
    final dx = size.width * 0.14;
    final dy = size.height * 0.14;
    final front = Rect.fromLTWH(dx, dy, w, h);
    final back = Rect.fromLTWH(dx + dx, dy - dy * 0.4, w, h);
    canvas
      ..drawRect(front, paint)
      ..drawRect(back, paint);
    final corners = [
      [front.topLeft, back.topLeft],
      [front.topRight, back.topRight],
      [front.bottomLeft, back.bottomLeft],
      [front.bottomRight, back.bottomRight],
    ];
    for (final pair in corners) {
      canvas.drawLine(pair.first, pair.last, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
