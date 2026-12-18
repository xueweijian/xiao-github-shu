// DTO → 领域模型的纯函数兜底映射（无副作用、幂等；中文文案/分类等由 BFF 补齐，这里给保守默认值）。
import '../models/models.dart';
import 'github_dto.dart';

/// 与 `AppColors.covers` 的 8 组渐变对齐（不 import 主题层，避免数据层反向依赖 UI）。
const _coverCount = 8;

String _datePart(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final p = DateTime.tryParse(iso);
  if (p == null) return iso.substring(0, 10);
  return '${p.year.toString().padLeft(4, '0')}-${p.month.toString().padLeft(2, '0')}-${p.day.toString().padLeft(2, '0')}';
}

Author authorFromDto(GithubOwnerDto owner) {
  final login = owner.login;
  return Author(login: login, name: login, avatarText: login.isEmpty ? '?' : login[0].toUpperCase(), colorIndex: login.hashCode.abs() % _coverCount, followers: 0, bio: '');
}

/// 兜底：category=recommend、license 缺省 '未知'、英文描述兼作 titleZh/summaryZh、单语言 100%、deployLevel=cli、genuine=90。
Repo repoFromDto(GithubRepoDto dto) {
  final stars = dto.stargazersCount, updatedAt = _datePart(dto.updatedAt);
  final license = dto.license?.spdxId;
  final lang = dto.language;
  return Repo( id: 'gh:${dto.fullName}', owner: dto.owner.login, name: dto.name, descriptionEn: dto.description ?? '',
    titleZh: dto.name, summaryZh: dto.description ?? '', tags: dto.topics.take(8).toList(growable: false),
    category: RepoCategory.recommend, language: lang, license: (license == null || license.isEmpty) ? '未知' : license, stats: RepoStats(stars: stars, forks: dto.forksCount),
    languages: lang == null || lang.isEmpty ? const <LanguageSlice>[] : <LanguageSlice>[LanguageSlice(lang, 100)],
    coverIndex: dto.id.hashCode.abs() % _coverCount, createdAt: _datePart(dto.createdAt), updatedAt: updatedAt,
    snapshots: updatedAt.isEmpty ? const <StarSnapshot>[] : <StarSnapshot>[StarSnapshot(date: updatedAt, stars: stars)],
    deployLevel: DeployLevel.cli, health: HealthLevel.thriving, author: authorFromDto(dto.owner), likes: 0,
    demoUrl: dto.htmlUrl, quickTry: false, genuine: 90, hasChinese: false, isNew: false, isClassic: false, );
}
