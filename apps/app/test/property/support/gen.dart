// 属性测试共享生成器。
//
// 主路径使用 glados 1.1.7 的 `Generator`（默认 100 次确定性用例，种子 42）；
// 本文件额外提供：
// 1. 覆盖空串 / 中文 / emoji / 空白 / 标点的 fuzz 字符集与字符串生成器；
// 2. 与种子工厂 `_snaps` 语义一致的快照构造器，方便用生成的 stars/growth
//    合成内部自洽的 `Repo`；
// 3. 一个确定性 xorshift RNG（[FuzzRandom]），用于不经过 glados 的小样本随机
//    选择；收缩（shrink）由 glados 内置完成，本文件不重复实现收缩器。
import 'package:glados/glados.dart';

import 'package:gituncle/core/models/models.dart';

/// 覆盖字母、数字、空格、全角空格、制表/换行、中文、emoji、标签与标点的字符集。
const String fuzzChars =
    'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
    ' 　\t\n中文简体汉字测试🚀🎉🔧#-_/:.，。!?';

/// glados 1.1.7 未内置 String 默认生成器，这里显式提供。
Generator<String> fuzzTextGen() => any.stringOf(fuzzChars);

/// 确定性 xorshift32 伪随机数（种子固定，可复现）。
class FuzzRandom {
  FuzzRandom(int seed) : _state = seed == 0 ? 0x9E3779B9 : seed;
  int _state;

  int nextInt(int max) {
    var x = _state;
    x ^= x << 13;
    x ^= x >> 17;
    x ^= x << 5;
    _state = x;
    return x.abs() % max;
  }

  T pick<T>(List<T> items) => items[nextInt(items.length)];
}

/// 与 `seed_data.dart` 的 `_snaps` 同构：由当前 stars 与近 7 天每日增量反推快照。
/// 公开可观测侧只能通过 `Repo.snapshots` 反推私有函数行为，见 docs/08 第 1 条。
List<StarSnapshot> consistentSnapshots(int stars, List<int> growth) {
  final total = growth.fold<int>(0, (a, b) => a + b);
  var current = stars - total;
  if (current < 0) current = 0;
  final list = <StarSnapshot>[StarSnapshot(date: '2026-12-10', stars: current)];
  for (var i = 0; i < growth.length; i++) {
    current += growth[i];
    list.add(StarSnapshot(date: '2026-12-${11 + i}', stars: current));
  }
  return list;
}

/// 用生成的标量合成一个内部自洽的最小 `Repo`，供排名 / 格式类属性测试使用。
Repo fuzzRepo({
  required String id,
  required int stars,
  required List<int> growth,
  String name = 'fuzz-repo',
  String owner = 'fuzz-owner',
  String titleZh = 'fuzz 仓库',
  String summaryZh = 'fuzz 简介',
  List<String> tags = const ['fuzz'],
  RepoCategory category = RepoCategory.recommend,
  HealthLevel health = HealthLevel.thriving,
  int likes = 0,
  int genuine = 96,
  int coverIndex = 0,
}) {
  return Repo(
    id: id,
    owner: owner,
    name: name,
    descriptionEn: '$name — fuzz',
    titleZh: titleZh,
    summaryZh: summaryZh,
    tags: tags,
    category: category,
    language: 'Dart',
    license: 'MIT',
    stats: RepoStats(stars: stars, forks: 0),
    languages: const [LanguageSlice('Dart', 100)],
    coverIndex: coverIndex,
    createdAt: '2026-12-10',
    updatedAt: '2026-12-17',
    snapshots: consistentSnapshots(stars, growth),
    deployLevel: DeployLevel.cli,
    health: health,
    author: Author(login: owner, name: owner, avatarText: 'F', colorIndex: 0),
    likes: likes,
    genuine: genuine,
  );
}
