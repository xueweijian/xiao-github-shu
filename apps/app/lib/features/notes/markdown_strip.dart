// 笔记 Markdown 预览的纯文本清洗工具。
//
// 放在 notes 功能域内（不改动 `lib/core/utils/**`）：把 Markdown 原文剥成
// 适合列表卡片预览的纯文本，去掉 `#`、`-`、`**`、反引号、链接 / 图片标记等
// 原始符号，避免在卡片上暴露源码式语法。
library;

/// 把 [markdown] 中的常用 Markdown 语法剥除，返回纯文本预览。
///
/// - 链接 `[文字](地址)` → 保留文字；图片 `![替代](地址)` → 保留替代文字
/// - 行内代码 `` `code` `` → 保留 code
/// - 粗体 `**x**` / 删除线 `~~x~~` / 斜体 `*x*` / 下划线 `__x__` → 保留文字
/// - 行首标题 `#`、列表 `- * + 1.`、引用 `>` 标记整行去掉
/// - 多行用 ` · ` 连接，空行忽略
String stripMarkdown(String markdown) {
  var text = markdown;

  // 图片：![alt](url) → alt
  text = text.replaceAllMapped(RegExp(r'!\[([^\]]*)\]\([^)]*\)'), (m) => m.group(1) ?? '');
  // 链接：[text](url) → text
  text = text.replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (m) => m.group(1) ?? '');
  // 行内代码：`code` → code
  text = text.replaceAllMapped(RegExp(r'`([^`]*)`'), (m) => m.group(1) ?? '');

  // 粗体 / 删除线 / 下划线包裹符号
  text = text.replaceAll(RegExp(r'\*\*'), '').replaceAll(RegExp(r'~~'), '').replaceAll(RegExp(r'__'), '');
  // 斜体：*x* → x（不跨行，避免误伤中文正文里的星号）
  text = text.replaceAllMapped(RegExp(r'\*([^\*\n]+)\*'), (m) => m.group(1) ?? '');

  final lines = text.split('\n').map((line) {
    var l = line.trim();
    l = l.replaceFirst(RegExp(r'^#{1,6}\s*'), ''); // 标题 #
    l = l.replaceFirst(RegExp(r'^[-*+]\s+'), ''); // 无序列表
    l = l.replaceFirst(RegExp(r'^\d+[.)]\s+'), ''); // 有序列表 1. / 1)
    l = l.replaceFirst(RegExp(r'^>\s*'), ''); // 引用
    return l.trim();
  }).where((l) => l.isNotEmpty);

  return lines.join(' · ');
}
