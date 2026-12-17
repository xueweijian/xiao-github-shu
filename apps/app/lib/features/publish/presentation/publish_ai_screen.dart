import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/providers/app_state.dart';
import '../../../core/widgets/app_shell.dart';

class _CopyCandidate {
  const _CopyCandidate({
    required this.title,
    required this.plain,
    required this.sellingPoints,
    required this.tags,
  });

  final String title;
  final String plain;
  final List<String> sellingPoints;
  final List<String> tags;

  String get copyText => '$title\n$plain\n${sellingPoints.map((e) => '· $e').join('\n')}\n${tags.join(' ')}';
}

const List<String> _styles = ['小红书体', '极客硬核', '沙雕整活'];

/// AI 种草工坊：本地模板生成 3 条候选种草文案，支持复制 / 用作发布。
class PublishAiScreen extends ConsumerStatefulWidget {
  const PublishAiScreen({super.key});

  @override
  ConsumerState<PublishAiScreen> createState() => _PublishAiScreenState();
}

class _PublishAiScreenState extends ConsumerState<PublishAiScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _tags = TextEditingController();
  String _style = _styles.first;
  bool _loading = false;
  List<_CopyCandidate> _candidates = [];

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _tags.dispose();
    super.dispose();
  }

  List<String> _parseTags() => _tags.text
      .split(RegExp('[,，#]'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  List<_CopyCandidate> _buildCandidates(String name, String desc, List<String> tags) {
    final pain = desc.isEmpty ? '上手门槛低，小白两步就能跑' : desc;
    final sellingPoints = [
      '$pain，不折腾环境，部署省心',
      '纯本地运行，数据不出门，隐私党放心',
      '社区活跃、文档齐全，遇到问题有人接',
    ];
    final allTags = [...tags, '#安利神器', '#开源'];
    final titles = [
      '【$name】${desc.isEmpty ? '这个神器真的相见恨晚' : desc}🔥',
      '$name：${desc.isEmpty ? '一个值得 star 的开源项目' : desc}',
      '救命！$name 居然能干这个，笑不活了🤣',
    ];
    final plains = [
      '之前一直觉得这类需求很麻烦，直到用了 $name：把痛点一把解决，部署简单到双击就能跑。',
      '不靠玄学、不靠众筹：$name 把「$pain」做成了开箱即用的开源工具，工程细节干净可读。',
      '本来以为又是个玩具，结果 $name 是懂整活的：$pain，打工人看完直呼真香。',
    ];
    return List.generate(3, (i) {
      return _CopyCandidate(
        title: titles[i],
        plain: plains[i],
        sellingPoints: sellingPoints,
        tags: allTags,
      );
    });
  }

  Future<void> _generate() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _candidates = [];
    });
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _candidates = _buildCandidates(
        _name.text.trim().isEmpty ? 'MyRepo' : _name.text.trim(),
        _desc.text.trim(),
        _parseTags(),
      );
      _loading = false;
    });
  }

  void _useAsPublish(_CopyCandidate candidate) {
    final state = ref.read(appStateProvider);
    final repo = ref.read(appStateProvider.notifier).publishRepo(
          owner: state.userLogin,
          name: _name.text.trim().isEmpty ? 'my-awesome-repo' : _name.text.trim(),
          titleZh: candidate.title,
          summaryZh: candidate.plain,
          tags: candidate.tags,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('文案已用作发布')));
    context.push('/repo/${repo.id}');
  }

  @override
  Widget build(BuildContext context) {
    String? repo;
    try {
      repo = GoRouterState.of(context).uri.queryParameters['repo'];
    } catch (_) {
      repo = null;
    }

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              const AppTopBar(title: 'AI 种草工坊'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
                  children: [
                    if (repo != null && repo.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: TagPill(label: '🔗 $repo', fontSize: 10),
                      ),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _name,
                            decoration: const InputDecoration(
                              hintText: '项目名，如 my-awesome-cli',
                              border: OutlineInputBorder(
                                borderRadius: AppRadius.input,
                                borderSide: BorderSide(color: AppColors.line),
                              ),
                              filled: true,
                              fillColor: AppColors.surface,
                              hintStyle: TextStyle(color: AppColors.inkTertiary),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _desc,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              hintText: '一句话英文 / 中文描述：解决了什么痛点',
                              border: OutlineInputBorder(
                                borderRadius: AppRadius.input,
                                borderSide: BorderSide(color: AppColors.line),
                              ),
                              filled: true,
                              fillColor: AppColors.surface,
                              hintStyle: TextStyle(color: AppColors.inkTertiary),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _tags,
                            decoration: const InputDecoration(
                              hintText: '标签，逗号分隔',
                              border: OutlineInputBorder(
                                borderRadius: AppRadius.input,
                                borderSide: BorderSide(color: AppColors.line),
                              ),
                              filled: true,
                              fillColor: AppColors.surface,
                              hintStyle: TextStyle(color: AppColors.inkTertiary),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              for (final s in _styles)
                                Pill(
                                  label: s,
                                  selected: _style == s,
                                  onTap: () => setState(() => _style = s),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: '一键生成种草文案',
                            emoji: '✨',
                            loading: _loading,
                            onTap: _generate,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final c in _candidates) _CandidateCard(
                      candidate: c,
                      onCopy: () async {
                        await Clipboard.setData(ClipboardData(text: c.copyText));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已复制到剪贴板')));
                      },
                      onUse: () => _useAsPublish(c),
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

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({required this.candidate, required this.onCopy, required this.onUse});

  final _CopyCandidate candidate;
  final VoidCallback onCopy;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(candidate.title, style: AppTextStyles.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.sm),
          Text(candidate.plain, style: AppTextStyles.small),
          const SizedBox(height: AppSpacing.sm),
          for (final point in candidate.sellingPoints)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('💡 $point', style: AppTextStyles.small),
            ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [for (final t in candidate.tags) TagPill(label: t, fontSize: 10)],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Pill(
                label: '复制',
                icon: Icons.copy_rounded,
                onTap: onCopy,
              ),
              const Spacer(),
              PrimaryButton(label: '用作发布', expand: false, height: 42, onTap: onUse),
            ],
          ),
        ],
      ),
    );
  }
}
