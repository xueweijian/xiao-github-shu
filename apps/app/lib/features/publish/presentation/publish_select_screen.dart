import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

/// 选择我的仓库：单选后带参数进入 AI 种草工坊（示例数据，接入授权后替换）。
class PublishSelectScreen extends ConsumerStatefulWidget {
  const PublishSelectScreen({super.key});
  @override ConsumerState<PublishSelectScreen> createState() => _PublishSelectScreenState();
}

class _Demo {
  const _Demo(this.name, this.desc, this.lang, this.stars);
  final String name;
  final String desc;
  final String lang;
  final int stars;
}

const _demos = [ _Demo('scrcpy', '电脑反向控制安卓设备，低延迟投屏，开源神器。', 'Java', 94200), _Demo('my-awesome-cli', '命令行待办清单，支持快捷键与本地同步。', 'TypeScript', 1286),
  _Demo('photo-watermark', '批量给照片加徕卡水印，保留 EXIF，免费离线。', 'Python', 864), _Demo('term-pet', '终端里养一只催你写代码的电子宠物，Rust 编写。', 'Rust', 342), ];

class _PublishSelectScreenState extends ConsumerState<PublishSelectScreen> {
  String? _selected;

  @override Widget build(BuildContext context) {
    final connected = ref.watch(appStateProvider.select((s) => s.githubConnected));
    return SubPage(title: '选择我的仓库', scroll: true, body: connected ? _list() : _hint());
  }

  Widget _hint() => card([ t('还没有连接 GitHub', AppTextStyles.title), vgap(4), t('授权后才能拉取你名下的仓库并选择发布。', AppTextStyles.small), vgap(AppSpacing.md),
        PrimaryButton(label: '去授权', icon: Icons.link_rounded, onTap: () => context.push('/auth/github')), ]);

  Widget _list() => col([ for (final r in _demos) _tile(r), vgap(AppSpacing.md),
        PrimaryButton(label: '下一步：AI 生成种草文案', icon: Icons.auto_awesome_rounded, onTap: _selected == null ? null : () => context.push('/publish/ai?repo=${Uri.encodeComponent(_selected!)}')), ]);

  Widget _tile(_Demo r) {
    final selected = _selected == r.name;
    return card( [ row([ Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.brand : AppColors.lineStrong), hgap(AppSpacing.md),
          et(r.desc, AppTextStyles.small, max: 2), ]), vgap(4), row([ t(r.name, AppTextStyles.title), hgap(AppSpacing.sm), TagPill(label: r.lang, fontSize: 10), hgap(AppSpacing.sm),
          const Icon(Icons.star_rounded, size: 12, color: AppColors.amber), hgap(3), t(formatCount(r.stars), AppTextStyles.tiny), ]), ], onTap: () => setState(() => _selected = r.name), );
  }
}
