/// 领域模型：全部是不可变值对象，不依赖代码生成，方便单测与跨 feature 复用。
library;

/// 分类频道（发现页 chips）
enum RepoCategory {
  recommend('推荐', '✨'),
  ai('AI说人话', '🤖'),
  efficiency('效率工具', '⚡'),
  hardware('垃圾佬/NAS', '📦'),
  apple('苹果生态', '🍎'),
  design('设计', '🎨'),
  media('影音', '🎬'),
  game('整活', '🎮');

  const RepoCategory(this.label, this.emoji);
  final String label;
  final String emoji;

  static RepoCategory fromId(String id) =>
      RepoCategory.values.firstWhere((c) => c.name == id, orElse: () => RepoCategory.recommend);
}

/// 发现页顶部三段
enum FeedTab {
  follow('关注'),
  discover('发现'),
  latest('最新');

  const FeedTab(this.label);
  final String label;
}

/// 热榜分段：总榜 / 1 天 / 3 天 / 7 天 / 黑马榜 / 开源斗兽场
enum HotRange {
  total('总榜', null),
  day1('1天', 1),
  day3('3天', 3),
  day7('7天', 7),
  darkHorse('黑马榜', 7),
  arena('开源斗兽场', null);

  const HotRange(this.label, this.days);
  final String label;
  final int? days;
}

/// 部署门槛：V1 杀手锏之一（只用仓库级公开数据即可判定）
enum DeployLevel {
  doubleClick('小白双击可用'),
  cli('需命令行'),
  docker('需 Docker'),
  build('需自行编译');

  const DeployLevel(this.label);
  final String label;
}

/// 存活率体检：V1 杀手锏之二
enum HealthLevel {
  thriving('生龙活虎'),
  chill('佛系养老'),
  icu('已进 ICU'),
  abandoned('大概率跑路');

  const HealthLevel(this.label);
  final String label;
}

class Author {
  const Author({
    required this.login,
    required this.name,
    required this.avatarText,
    required this.colorIndex,
    this.followers = 0,
    this.bio = '',
  });

  final String login;
  final String name;
  final String avatarText;
  final int colorIndex;
  final int followers;
  final String bio;
}

class RepoStats {
  const RepoStats({
    required this.stars,
    required this.forks,
    this.contributors = 0,
    this.usedBy = 0,
    this.discussions = 0,
    this.openIssues = 0,
  });

  final int stars;
  final int forks;
  final int contributors;
  final int usedBy;
  final int discussions;
  final int openIssues;

  RepoStats copyWith({int? stars, int? forks}) => RepoStats(
        stars: stars ?? this.stars,
        forks: forks ?? this.forks,
        contributors: contributors,
        usedBy: usedBy,
        discussions: discussions,
        openIssues: openIssues,
      );
}

class LanguageSlice {
  const LanguageSlice(this.language, this.percent);
  final String language;
  final double percent;
}

/// 每日 Star 快照：热榜唯一合规数据来源（自建，不抓用户明细）
class StarSnapshot {
  const StarSnapshot({required this.date, required this.stars});
  final String date;
  final int stars;
}

class Repo {
  const Repo({
    required this.id,
    required this.owner,
    required this.name,
    required this.descriptionEn,
    required this.titleZh,
    required this.summaryZh,
    required this.tags,
    required this.category,
    required this.language,
    required this.license,
    required this.stats,
    required this.languages,
    required this.coverIndex,
    required this.createdAt,
    required this.updatedAt,
    required this.snapshots,
    required this.deployLevel,
    required this.health,
    required this.author,
    required this.likes,
    this.demoUrl,
    this.quickTry = false,
    this.genuine = 0,
    this.hasChinese = false,
    this.isNew = false,
    this.isClassic = false,
  });

  final String id;
  final String owner;
  final String name;
  final String descriptionEn;

  /// AI「说人话」中文标题
  final String titleZh;

  /// AI 中文痛点简介
  final String summaryZh;
  final List<String> tags;
  final RepoCategory category;
  final String? language;
  final String? license;
  final RepoStats stats;
  final List<LanguageSlice> languages;

  /// 封面渐变下标（AppColors.covers）
  final int coverIndex;
  final String createdAt;
  final String updatedAt;
  final List<StarSnapshot> snapshots;
  final DeployLevel deployLevel;
  final HealthLevel health;
  final Author author;
  final int likes;
  final String? demoUrl;

  /// 一键试玩（可直接网页体验）
  final bool quickTry;

  /// 水军鉴定：真·自来水占比（0–100），只由自建 Star 快照 + 仓库级聚合数据推算
  final int genuine;

  /// 是否原生中文 / 中文文档齐全
  final bool hasChinese;
  final bool isNew;
  final bool isClassic;

  String get fullName => '$owner/$name';
  int get stars => stats.stars;

  Repo copyWith({RepoStats? stats, int? likes}) => Repo(
        id: id,
        owner: owner,
        name: name,
        descriptionEn: descriptionEn,
        titleZh: titleZh,
        summaryZh: summaryZh,
        tags: tags,
        category: category,
        language: language,
        license: license,
        stats: stats ?? this.stats,
        languages: languages,
        coverIndex: coverIndex,
        createdAt: createdAt,
        updatedAt: updatedAt,
        snapshots: snapshots,
        deployLevel: deployLevel,
        health: health,
        author: author,
        likes: likes ?? this.likes,
        demoUrl: demoUrl,
        quickTry: quickTry,
        genuine: genuine,
        hasChinese: hasChinese,
        isNew: isNew,
        isClassic: isClassic,
      );
}

/// 热榜条目
class RankedRepo {
  const RankedRepo({required this.repo, required this.rank, required this.delta});
  final Repo repo;
  final int rank;

  /// 区间涨星；总榜时为累计 Star
  final int delta;
}

class Comment {
  const Comment({
    required this.id,
    required this.repoId,
    required this.author,
    required this.content,
    required this.createdAt,
    this.likes = 0,
    this.replies = const [],
    this.isAuthor = false,
  });

  final String id;
  final String repoId;
  final Author author;
  final String content;
  final String createdAt;
  final int likes;
  final List<Comment> replies;
  final bool isAuthor;

  Comment copyWith({int? likes, List<Comment>? replies}) => Comment(
        id: id,
        repoId: repoId,
        author: author,
        content: content,
        createdAt: createdAt,
        likes: likes ?? this.likes,
        replies: replies ?? this.replies,
        isAuthor: isAuthor,
      );
}

class PrivateNote {
  const PrivateNote({
    required this.id,
    required this.repoId,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.tags = const [],
    this.isPinned = false,
  });

  final String id;
  final String repoId;
  final String title;
  final String content;
  final String updatedAt;
  final List<String> tags;
  final bool isPinned;

  PrivateNote copyWith({String? title, String? content, String? updatedAt, List<String>? tags, bool? isPinned}) =>
      PrivateNote(
        id: id,
        repoId: repoId,
        title: title ?? this.title,
        content: content ?? this.content,
        updatedAt: updatedAt ?? this.updatedAt,
        tags: tags ?? this.tags,
        isPinned: isPinned ?? this.isPinned,
      );
}

/// 宝藏博主（关注列表：只推大事）
class FollowedBlogger {
  const FollowedBlogger({
    required this.author,
    required this.tagline,
    required this.bigNews,
    required this.repoCount,
    required this.starTotal,
    required this.isFollowing,
  });

  final Author author;
  final String tagline;
  final String bigNews;
  final int repoCount;
  final int starTotal;
  final bool isFollowing;
}

/// 消息中心条目
enum MessageKind { star, pr, release, follow, system }

class ActivityMessage {
  const ActivityMessage({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.time,
    this.unread = false,
    this.repoFullName,
  });

  final String id;
  final MessageKind kind;
  final String title;
  final String body;
  final String time;
  final bool unread;
  final String? repoFullName;
}

/// 许愿池条目
class WishItem {
  const WishItem({
    required this.id,
    required this.content,
    required this.authorName,
    required this.supporters,
    required this.time,
    this.status = '求立项',
    this.category = '',
  });

  final String id;
  final String content;
  final String authorName;
  final int supporters;
  final String time;
  final String status;
  final String category;
}

/// 组队求贤广场条目
class TeamUpPost {
  const TeamUpPost({
    required this.id,
    required this.project,
    required this.authorName,
    required this.role,
    required this.description,
    required this.tags,
    required this.time,
    required this.applicants,
  });

  final String id;
  final String project;
  final String authorName;
  final String role;
  final String description;
  final List<String> tags;
  final String time;
  final int applicants;
}

/// Awesome 宝藏合集
class AwesomeCollection {
  const AwesomeCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.repoCount,
    required this.items,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final int repoCount;
  final List<Repo> items;
  final String updatedAt;
}

/// 开源斗兽场：2–3 个项目横向对比 + 站队投票
class ArenaBattle {
  const ArenaBattle({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.left,
    required this.right,
    required this.leftVotes,
    required this.rightVotes,
    required this.dimensions,
    required this.leftScores,
    required this.rightScores,
    required this.tags,
  });

  final String id;
  final String title;
  final String subtitle;
  final Repo left;
  final Repo right;
  final int leftVotes;
  final int rightVotes;

  /// 雷达图维度（4 个）
  final List<String> dimensions;
  final List<double> leftScores;
  final List<double> rightScores;
  final List<String> tags;

  int get totalVotes => leftVotes + rightVotes;
  double get leftPercent => totalVotes == 0 ? 0.5 : leftVotes / totalVotes;
  double get rightPercent => totalVotes == 0 ? 0.5 : rightVotes / totalVotes;
}

/// 开源平替映射（收费软件 → 免费开源）
class AlternativeMapping {
  const AlternativeMapping({
    required this.paidName,
    required this.paidEmoji,
    required this.repos,
    required this.reason,
    required this.priceHint,
  });

  final String paidName;
  final String paidEmoji;
  final List<Repo> repos;
  final String reason;
  final String priceHint;
}

/// 硬件场景
class HardwareScene {
  const HardwareScene({
    required this.id,
    required this.name,
    required this.emoji,
    required this.hint,
    required this.repos,
  });

  final String id;
  final String name;
  final String emoji;
  final String hint;
  final List<Repo> repos;
}

/// 傻瓜式下载：按设备高亮唯一正确的安装包
class DownloadAsset {
  const DownloadAsset({
    required this.platform,
    required this.fileName,
    required this.sizeLabel,
    required this.recommendedFor,
    required this.isPrimary,
    this.checksum,
  });

  final String platform;
  final String fileName;
  final String sizeLabel;
  final String recommendedFor;
  final bool isPrimary;
  final String? checksum;
}

/// 用户的设备档案
class DeviceProfile {
  const DeviceProfile({
    required this.model,
    required this.os,
    required this.arch,
    required this.ram,
  });

  final String model;
  final String os;
  final String arch;
  final String ram;
}

/// AI 伴读源码：单个文件的逐段解释
class CodeExplanation {
  const CodeExplanation({required this.startLine, required this.endLine, required this.plainText, this.isPitfall = false});
  final int startLine;
  final int endLine;
  final String plainText;
  final bool isPitfall;
}

class CodeFile {
  const CodeFile({
    required this.path,
    required this.language,
    required this.code,
    required this.summary,
    required this.explanations,
  });

  final String path;
  final String language;
  final String code;
  final String summary;
  final List<CodeExplanation> explanations;
}

/// 泛开源可视化类型
enum VisualizationKind {
  mcpConfig('MCP 配置', '🧩'),
  fontPreview('字体预览', '🔤'),
  model3d('3D 模型', '🧊');

  const VisualizationKind(this.label, this.emoji);
  final String label;
  final String emoji;
}

class VisualizationShowcase {
  const VisualizationShowcase({
    required this.kind,
    required this.repo,
    required this.headline,
    required this.payload,
  });

  final VisualizationKind kind;
  final Repo repo;
  final String headline;

  /// mcpConfig: JSON 文本；fontPreview: 字体名；model3d: 模型名
  final String payload;
}

/// 极客成分鉴定名片
class ArchetypeCard {
  const ArchetypeCard({
    required this.title,
    required this.subtitle,
    required this.traits,
    required this.stats,
    required this.period,
    required this.matchedPercent,
    required this.matchedDesc,
  });

  final String title;
  final String subtitle;
  final List<String> traits;
  final Map<String, int> stats;
  final String period;
  final int matchedPercent;
  final String matchedDesc;
}

/// 项目体检单
class HealthReport {
  const HealthReport({
    required this.repo,
    required this.health,
    required this.deployLevel,
    required this.lastCommitDaysAgo,
    required this.openIssueRatio,
    required this.maintainerReplyHours,
    required this.licenseHint,
    required this.licenseRisk,
    required this.ramMb,
    required this.gpuRequired,
    required this.verdict,
    required this.checks,
  });

  final Repo repo;
  final HealthLevel health;
  final DeployLevel deployLevel;
  final int lastCommitDaysAgo;
  final double openIssueRatio;
  final int maintainerReplyHours;
  final String licenseHint;

  /// low / medium / high
  final String licenseRisk;
  final int ramMb;
  final bool gpuRequired;
  final String verdict;
  final List<HealthCheck> checks;
}

class HealthCheck {
  const HealthCheck({required this.label, required this.passed, required this.detail});
  final String label;
  final bool passed;
  final String detail;
}
