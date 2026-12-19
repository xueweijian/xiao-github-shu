import 'package:flutter_test/flutter_test.dart';
import 'package:gituncle/features/notes/markdown_strip.dart';

void main() {
  group('stripMarkdown 纯函数', () {
    test('去掉标题 #、无序列表 - 与粗体 **、反引号', () {
      const raw = '# 家里 M2 跑图\n\n- 模型放 `~/Documents/models`\n- **显存不够就把步数降到 20**';
      final out = stripMarkdown(raw);
      expect(out, isNot(contains('#')));
      expect(out, isNot(contains('-')));
      expect(out, isNot(contains('**')));
      expect(out, isNot(contains('`')));
      expect(out, contains('家里 M2 跑图'));
      expect(out, contains('~/Documents/models'));
      expect(out, contains('显存不够就把步数降到 20'));
    });

    test('链接保留文字、图片保留替代文字', () {
      const raw = '见 [部署文档](https://example.com) 与 ![截图](https://img.example.com/a.png)';
      final out = stripMarkdown(raw);
      expect(out, contains('部署文档'));
      expect(out, contains('截图'));
      expect(out, isNot(contains('https://')));
    });

    test('有序列表与引用标记被清理', () {
      const raw = '1. 插数据线选文件传输模式\n2. 打开 OpenMTP 勾选 DCIM\n> 传完校验 md5';
      final out = stripMarkdown(raw);
      expect(out, isNot(contains('1.')));
      expect(out, isNot(contains('2.')));
      expect(out, isNot(contains('>')));
      expect(out, contains('插数据线选文件传输模式'));
    });

    test('纯文本原样返回', () {
      expect(stripMarkdown('一段没有语法的正文'), '一段没有语法的正文');
    });

    test('空字符串返回空', () {
      expect(stripMarkdown(''), '');
    });
  });
}
