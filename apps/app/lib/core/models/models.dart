// 领域模型：不可变值对象，不依赖代码生成。
library;

enum RepoCategory {
  recommend('推荐', '✨'), ai('AI说人话', '🤖'), efficiency('效率工具', '⚡'), hardware('垃圾佬/NAS', '📦'), apple('苹果生态', '🍎'), design('设计', '🎨'), media('影音', '🎬'), game('整活', '🎮');

  const RepoCategory(this.label, this.emoji);
  final String label;
  final String emoji;

  static RepoCategory fromId(String id) => RepoCategory.values.firstWhere((c) => c.name == id, orElse: () => RepoCategory.recommend);
}

enum FeedTab { follow('关注'), discover('发现'), latest('最新'); const FeedTab(this.label); final String label; }

enum HotRange {
  total('总榜', null), day1('1天', 1), day3('3天', 3), day7('7天', 7), darkHorse('黑马榜', 7), arena('开源斗兽场', null);

  const HotRange(this.label, this.days);
  final String label;
  final int? days;
}

enum DeployLevel {
  doubleClick('小白双击可用'), cli('需命令行'), docker('需 Docker'), build('需自行编译');

  const DeployLevel(this.label);
  final String label;
}

enum HealthLevel {
  thriving('生龙活虎'), chill('佛系养老'), icu('已进 ICU'), abandoned('大概率跑路');

  const HealthLevel(this.label);
  final String label;
}

class Author {
  const Author({required this.login, required this.name, required this.avatarText, required this.colorIndex, this.followers = 0, this.bio = ''});
  final String login, name, avatarText, bio;
  final int colorIndex, followers;
}

class RepoStats {
  const RepoStats({required this.stars, required this.forks, this.contributors = 0, this.usedBy = 0, this.discussions = 0, this.openIssues = 0});
  final int stars, forks, contributors, usedBy, discussions, openIssues;
}

class LanguageSlice {
  const LanguageSlice(this.language, this.percent);
  final String language;
  final double percent;
}

class StarSnapshot {
  const StarSnapshot({required this.date, required this.stars});
  final String date;
  final int stars;
}

class Repo {
  const Repo({required this.id, required this.owner, required this.name, required this.descriptionEn, required this.titleZh, required this.summaryZh, required this.tags, required this.category, required this.language, required this.license, required this.stats, required this.languages, required this.coverIndex, required this.createdAt, required this.updatedAt, required this.snapshots, required this.deployLevel, required this.health, required this.author, required this.likes, this.demoUrl, this.quickTry = false, this.genuine = 0, this.hasChinese = false, this.isNew = false, this.isClassic = false,});

  final String id, owner, name, descriptionEn, titleZh, summaryZh;
  final List<String> tags;
  final RepoCategory category;
  final String? language, license, demoUrl;
  final RepoStats stats;
  final List<LanguageSlice> languages;
  final int coverIndex, likes, genuine;
  final String createdAt, updatedAt;
  final List<StarSnapshot> snapshots;
  final DeployLevel deployLevel;
  final HealthLevel health;
  final Author author;
  final bool quickTry, hasChinese, isNew, isClassic;

  String get fullName => '$owner/$name';
  int get stars => stats.stars;
}

class RankedRepo {
  const RankedRepo({required this.repo, required this.rank, required this.delta});
  final Repo repo;
  final int rank, delta;
}

class Comment {
  const Comment({required this.id, required this.repoId, required this.author, required this.content, required this.createdAt, this.likes = 0, this.replies = const [], this.isAuthor = false,});

  final String id, repoId, content, createdAt;
  final Author author;
  final int likes;
  final List<Comment> replies;
  final bool isAuthor;

  Comment copyWith({int? likes, List<Comment>? replies}) => Comment( id: id, repoId: repoId, author: author, content: content, createdAt: createdAt,
        likes: likes ?? this.likes, replies: replies ?? this.replies, isAuthor: isAuthor, );
}

class PrivateNote {
  const PrivateNote({required this.id, required this.repoId, required this.title, required this.content, required this.updatedAt, this.tags = const [], this.isPinned = false,});

  final String id, repoId, title, content, updatedAt;
  final List<String> tags;
  final bool isPinned;

  PrivateNote copyWith({String? title, String? content, String? updatedAt, List<String>? tags, bool? isPinned}) => PrivateNote( id: id, repoId: repoId,
        title: title ?? this.title, content: content ?? this.content, updatedAt: updatedAt ?? this.updatedAt, tags: tags ?? this.tags, isPinned: isPinned ?? this.isPinned, );
}

class FollowedBlogger {
  const FollowedBlogger({required this.author, required this.tagline, required this.bigNews, required this.repoCount, required this.starTotal, required this.isFollowing});
  final Author author;
  final String tagline, bigNews;
  final int repoCount, starTotal;
  final bool isFollowing;
}

enum MessageKind { star, pr, release, follow, system }

class ActivityMessage {
  const ActivityMessage({required this.id, required this.kind, required this.title, required this.body, required this.time, this.unread = false, this.repoFullName});
  final String id, title, body, time;
  final MessageKind kind;
  final bool unread;
  final String? repoFullName;
}

class WishItem {
  const WishItem({required this.id, required this.content, required this.authorName, required this.supporters, required this.time, this.status = '求立项', this.category = ''});
  final String id, content, authorName, time, status, category;
  final int supporters;
}

class TeamUpPost {
  const TeamUpPost({required this.id, required this.project, required this.authorName, required this.role, required this.description, required this.tags, required this.time, required this.applicants});
  final String id, project, authorName, role, description, time;
  final List<String> tags;
  final int applicants;
}

class AwesomeCollection {
  const AwesomeCollection({required this.id, required this.title, required this.subtitle, required this.emoji, required this.repoCount, required this.items, required this.updatedAt});
  final String id, title, subtitle, emoji, updatedAt;
  final int repoCount;
  final List<Repo> items;
}

/// 斗兽场单条观点评论：按场次独立存放，用户 / 点赞数 / 内容互不相同。
class ArenaComment {
  const ArenaComment({required this.id, required this.authorName, required this.avatar, required this.text, required this.likes});
  final String id, authorName, avatar, text;
  final int likes;
}

class ArenaBattle {
  const ArenaBattle({required this.id, required this.title, required this.subtitle, required this.left, required this.right, required this.leftVotes, required this.rightVotes, required this.dimensions, required this.leftScores, required this.rightScores, required this.tags, this.comments = const []});

  final String id, title, subtitle;
  final Repo left, right;
  final int leftVotes, rightVotes;
  final List<String> dimensions, tags;
  final List<double> leftScores, rightScores;
  final List<ArenaComment> comments;

  int get totalVotes => leftVotes + rightVotes;
  double get leftPercent => totalVotes == 0 ? 0.5 : leftVotes / totalVotes;
  double get rightPercent => totalVotes == 0 ? 0.5 : rightVotes / totalVotes;
}

class AlternativeMapping {
  const AlternativeMapping({required this.paidName, required this.paidEmoji, required this.repos, required this.reason, required this.priceHint});
  final String paidName, paidEmoji, reason, priceHint;
  final List<Repo> repos;
}

class HardwareScene {
  const HardwareScene({required this.id, required this.name, required this.emoji, required this.hint, required this.repos});
  final String id, name, emoji, hint;
  final List<Repo> repos;
}

class DownloadAsset {
  const DownloadAsset({required this.platform, required this.fileName, required this.sizeLabel, required this.recommendedFor, required this.isPrimary, this.checksum});
  final String platform, fileName, sizeLabel, recommendedFor;
  final bool isPrimary;
  final String? checksum;
}

class DeviceProfile {
  const DeviceProfile({required this.model, required this.os, required this.arch, required this.ram});
  final String model, os, arch, ram;
}

class CodeExplanation {
  const CodeExplanation({required this.startLine, required this.endLine, required this.plainText, this.isPitfall = false});
  final int startLine, endLine;
  final String plainText;
  final bool isPitfall;
}

class CodeFile {
  const CodeFile({required this.path, required this.language, required this.code, required this.summary, required this.explanations});
  final String path, language, code, summary;
  final List<CodeExplanation> explanations;
}

enum VisualizationKind {
  mcpConfig('MCP 配置', '🧩'), fontPreview('字体预览', '🔤'), model3d('3D 模型', '🧊');

  const VisualizationKind(this.label, this.emoji);
  final String label;
  final String emoji;
}

class VisualizationShowcase {
  const VisualizationShowcase({required this.kind, required this.repo, required this.headline, required this.payload});
  final VisualizationKind kind;
  final Repo repo;
  final String headline, payload;
}

class ArchetypeCard {
  const ArchetypeCard({required this.title, required this.subtitle, required this.traits, required this.stats, required this.period, required this.matchedPercent, required this.matchedDesc});
  final String title, subtitle, period, matchedDesc;
  final List<String> traits;
  final Map<String, int> stats;
  final int matchedPercent;
}

class HealthReport {
  const HealthReport({required this.repo, required this.health, required this.deployLevel, required this.lastCommitDaysAgo, required this.openIssueRatio, required this.maintainerReplyHours, required this.licenseHint, required this.licenseRisk, required this.ramMb, required this.gpuRequired, required this.verdict, required this.checks,});

  final Repo repo;
  final HealthLevel health;
  final DeployLevel deployLevel;
  final int lastCommitDaysAgo, maintainerReplyHours, ramMb;
  final double openIssueRatio;
  final String licenseHint, licenseRisk, verdict;
  final bool gpuRequired;
  final List<HealthCheck> checks;
}

class HealthCheck {
  const HealthCheck({required this.label, required this.passed, required this.detail});
  final String label, detail;
  final bool passed;
}
