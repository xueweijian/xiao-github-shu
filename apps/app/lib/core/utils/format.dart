/// 展示层格式化：所有数字 / 日期规则集中在这里，便于单测。
library;

/// 紧凑计数：86000 → `86k`、8600 → `8.6k`、999 → `999`、1500000 → `1.5M`。
/// 全站 Star / 关注 / 赞 / 评论等数量一律走这里，禁止各自手写换算。
/// 边界：NaN / Infinity / 0 与负数按原值就近展示；负数保留负号（如 -8600 → `-8.6k`）。
String formatCompactNumber(num value) {
  if (value.isNaN || value.isInfinite) return '0';
  final abs = value.abs();
  if (abs < 1000) return value.round().toString();
  if (abs < 1000000) return '${_trimZero((value / 1000).toStringAsFixed(1))}k';
  return '${_trimZero((value / 1000000).toStringAsFixed(1))}M';
}

String _trimZero(String text) => text.endsWith('.0') ? text.substring(0, text.length - 2) : text;

/// 旧入口：语义与 [formatCompactNumber] 完全一致，仅保留以兼容既有调用；
/// 新代码请直接使用 [formatCompactNumber]。
@Deprecated('use formatCompactNumber')
String formatCount(num value) => formatCompactNumber(value);

String formatDelta(int delta) => delta <= 0 ? '0' : '+${formatCompactNumber(delta)}';

String formatDate(String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final m = date.month.toString().padLeft(2, '0'), d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

String formatRelativeTime(String iso, {DateTime? now}) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final diff = (now ?? DateTime.now()).difference(date.toLocal());
  if (diff.isNegative || diff.inMinutes < 1) return '刚刚';
  if (diff.inMinutes < 60) return '${diff.inMinutes} 分钟前';
  if (diff.inHours < 24) return '${diff.inHours} 小时前';
  if (diff.inDays < 30) return '${diff.inDays} 天前';
  return formatDate(iso);
}

String truncateMiddle(String text, int max) {
  if (max <= 1) return '…';
  if (text.length <= max) return text;
  return '${text.substring(0, max - 1)}…';
}

String formatTag(String tag) => tag.startsWith('#') ? tag : '#$tag';

String formatPercent(double ratio) => '${(ratio * 100).round()}%';

String formatVotes(int votes) => votes < 10000 ? '$votes票' : '${_trimZero((votes / 10000).toStringAsFixed(1))}w票';
