/// 展示层格式化：所有数字 / 日期规则集中在这里，便于单测。
library;

/// 12.0k / 552.9k / 1.2M —— 与设计图一致的紧凑计数
String formatCount(num value) {
  if (value.isNaN || value.isInfinite) return '0';
  final abs = value.abs();
  if (abs < 1000) return value.round().toString();
  if (abs < 1000000) {
    return '${_trimZero((value / 1000).toStringAsFixed(1))}k';
  }
  return '${_trimZero((value / 1000000).toStringAsFixed(1))}M';
}

String _trimZero(String text) => text.endsWith('.0') ? text.substring(0, text.length - 2) : text;

/// 涨星增量：+1.2k
String formatDelta(int delta) => delta <= 0 ? '0' : '+${formatCount(delta)}';

/// 2026-12-06
String formatDate(String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

/// 相对时间：刚刚 / 5 分钟前 / 3 天前 / 2026-12-06
String formatRelativeTime(String iso, {DateTime? now}) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final current = now ?? DateTime.now();
  final diff = current.difference(date.toLocal());
  if (diff.isNegative || diff.inMinutes < 1) return '刚刚';
  if (diff.inMinutes < 60) return '${diff.inMinutes} 分钟前';
  if (diff.inHours < 24) return '${diff.inHours} 小时前';
  if (diff.inDays < 30) return '${diff.inDays} 天前';
  return formatDate(iso);
}

/// 中间截断：magic-wormhole → magic-wor…
String truncateMiddle(String text, int max) {
  if (max <= 1) return '…';
  if (text.length <= max) return text;
  return '${text.substring(0, max - 1)}…';
}

/// 标签统一带 #
String formatTag(String tag) => tag.startsWith('#') ? tag : '#$tag';

/// 百分比：68%
String formatPercent(double ratio) => '${(ratio * 100).round()}%';

/// 投票数：1.4w票
String formatVotes(int votes) {
  if (votes < 10000) return '$votes票';
  return '${_trimZero((votes / 10000).toStringAsFixed(1))}w票';
}
