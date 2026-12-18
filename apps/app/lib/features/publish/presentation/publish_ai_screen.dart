import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/ui.dart';

class _CopyCandidate {
  const _CopyCandidate({required this.title, required this.plain, required this.points, required this.tags});
  final String title;
  final String plain;
  final List<String> points;
  final List<String> tags;
  String get copyText => '$title\n$plain\n${points.map((e) => '· $e').join('\n')}\n${tags.join(' ')}';
}

const _styles = ['小红书体', '极客硬核', '沙雕整活', '部署型'];

/// AI 种草工坊：本地模板生成候选种草文案，四种语气，支持复制 / 用作发布。
class PublishAiScreen extends ConsumerStatefulWidget {
  const PublishAiScreen({super.key});
  @override ConsumerState<PublishAiScreen> createState() => _PublishAiScreenState();
}

class _PublishAiScreenState extends ConsumerState<PublishAiScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _tags = TextEditingController();
  String _style = _styles.first;
  bool _loading = false;
  List<_CopyCandidate> _candidates = [];

  @override void dispose() { _name.dispose(); _desc.dispose(); _tags.dispose(); super.dispose(); }

  List<String> _parseTags() => _tags.text.split(RegExp('[,，#]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  ({List<String> titles, List<String> plains, List<String> points}) _tpl(String name, String pain) {
    switch (_style) {
      case '极客硬核': return ( titles: ['【$name】工程细节干净可读，值得 Star', '$name：不靠玄学，把「$pain」做成开箱即用', '$name：依赖轻、结构清晰，二次开发友好'],
          plains: ['$name 模块边界清晰，数据流单向，工程细节干净可读；$pain 这条主线没有多余抽象。', '不靠众筹不靠玄学：$name 把「$pain」拆成可替换的小模块，可读性与可维护性都在线。', '读源码像看注释：$name 命名克制、职责单一，$pain 这条链路一眼能走完。'],
          points: ['模块解耦，核心逻辑可独立复用', '依赖清单轻，构建步骤明确', '代码结构清晰，便于二次开发'], );
      case '沙雕整活': return ( titles: ['救命！$name 居然能干这个，笑不活了🤣', '【$name】本来以为是玩具，结果真香', '$name：打工人看完直呼「这也可以？」'],
          plains: ['本来以为又是个玩具，结果 $name 是懂整活的：$pain，上班摸鱼都在偷偷用。', '不是吧不是吧，$name 连这个都能整，$pain 被它玩出了花，评论区已笑疯。', '刷到 $name 我直接原地起立：$pain 都能这么解，属于是开源整活天花板了。'],
          points: ['整活效果拉满，拿来即玩', '玩法接地气，上手零门槛', '开源可魔改，欢迎来整活'], );
      case '部署型': return ( titles: ['【$name】三步跑起来，部署门槛低到双击就能用🚀', '$name：不折腾环境，按文档三步完成自部署', '懒人也能接得住：$name 部署门槛实测，三步上线'],
          plains: ['不用配一堆环境变量，$name 把部署门槛压到最低：克隆仓库、装依赖、启动服务，三步就能跑起来。', '怕部署劝退？$name 文档写清了每一步：从克隆到访问页面，三步跑起来，小白也能照抄。', '工程上把 $pain 做成开箱即用，部署门槛低：本地、服务器、容器三条路径都有示例。'],
          points: ['三步跑起来：克隆 → 安装依赖 → 启动，部署门槛低', '环境要求写进 README，常见报错有排查方案', '本地可跑，支持容器自部署，数据不出门'], );
      default: return ( titles: ['【$name】${pain.isEmpty ? '这个神器真的相见恨晚' : pain}🔥', '$name：一个值得 star 的开源项目', '相见恨晚！$name 把痛点一把解决，部署简单到双击就能跑'],
          plains: ['之前一直觉得这类需求很麻烦，直到用了 $name：把痛点一把解决，部署简单到双击就能跑。', '不靠玄学：$name 把「$pain」做成了开箱即用的开源工具，细节干净可读。', '$pain 被它温柔接住了，$name 上手快、隐私友好，打工人看完直呼真香。'],
          points: ['$pain，不折腾环境，部署省心', '纯本地运行，数据不出门，隐私党放心', '社区活跃、文档齐全，遇到问题有人接'], );
    }
  }

  List<_CopyCandidate> _build(String name, String desc, List<String> tags) {
    final pain = desc.isEmpty ? '上手门槛低，小白两步就能跑' : desc;
    final t = _tpl(name, pain);
    final allTags = [...tags, '#安利神器', '#开源'];
    return List.generate(3, (i) => _CopyCandidate(title: t.titles[i], plain: t.plains[i], points: t.points, tags: allTags));
  }

  Future<void> _generate() async {
    if (_loading) return;
    setState(() { _loading = true; _candidates = []; });
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() { _candidates = _build(_name.text.trim().isEmpty ? 'MyRepo' : _name.text.trim(), _desc.text.trim(), _parseTags()); _loading = false; });
  }

  void _useAsPublish(_CopyCandidate c) {
    final state = ref.read(appStateProvider);
    final repo = ref.read(appStateProvider.notifier).publishRepo(
          owner: state.userLogin, name: _name.text.trim().isEmpty ? 'my-awesome-repo' : _name.text.trim(), titleZh: c.title, summaryZh: c.plain, tags: c.tags, );
    if (!mounted) return;
    toast(context, '文案已用作发布');
    context.push('/repo/${repo.id}');
  }

  @override Widget build(BuildContext context) {
    String? repo;
    try { repo = GoRouterState.of(context).uri.queryParameters['repo']; } catch (_) { repo = null; }
    return SubPage( title: 'AI 种草工坊', scroll: true, body: col([ if (repo != null && repo.isNotEmpty) TagPill(label: '🔗 $repo', fontSize: 10), card([
          _field(_name, '项目名，如 my-awesome-cli'), vgap(AppSpacing.sm), _field(_desc, '一句话英文 / 中文描述：解决了什么痛点', maxLines: 2), vgap(AppSpacing.sm), _field(_tags, '标签，逗号分隔'), vgap(AppSpacing.md),
          ChipRow<String>(values: _styles, selected: _style, label: (s) => s, onChanged: (v) => setState(() => _style = v)), vgap(AppSpacing.md),
          PrimaryButton(label: '一键生成种草文案', emoji: '✨', loading: _loading, onTap: _generate), ]), for (final c in _candidates) ...[ vgap(AppSpacing.sm),
          _CandidateCard(candidate: c, onCopy: () async { await Clipboard.setData(ClipboardData(text: c.copyText)); if (!context.mounted) return; toast(context, '已复制到剪贴板'); }, onUse: () => _useAsPublish(c)),
        ], ]), );
  }

  Widget _field(TextEditingController c, String hint, {int maxLines = 1}) => TextField( controller: c, maxLines: maxLines,
        decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder(borderRadius: AppRadius.input, borderSide: BorderSide(color: AppColors.line)), filled: true, fillColor: AppColors.surface, hintStyle: const TextStyle(color: AppColors.inkTertiary)),
      );
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({required this.candidate, required this.onCopy, required this.onUse});
  final _CopyCandidate candidate;
  final VoidCallback onCopy;
  final VoidCallback onUse;
  @override Widget build(BuildContext context) => card([ t(candidate.title, AppTextStyles.title, max: 2), vgap(AppSpacing.sm), t(candidate.plain, AppTextStyles.small), vgap(AppSpacing.sm),
        for (final p in candidate.points) Padding(padding: const EdgeInsets.only(bottom: 4), child: t('💡 $p', AppTextStyles.small)), vgap(AppSpacing.sm),
        Wrap(spacing: 4, runSpacing: 4, children: [for (final tag in candidate.tags) TagPill(label: tag, fontSize: 10)]), vgap(AppSpacing.md),
        row([Pill(label: '复制', icon: Icons.copy_rounded, onTap: onCopy), const Spacer(), PrimaryButton(label: '用作发布', expand: false, height: 42, onTap: onUse)]), ]);
}
