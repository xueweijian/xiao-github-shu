// 定时任务：用 GitHub Search API 抓取近 7 天新晋热门仓库，写入 assets/data/trending.json。
// 运行：dart run tool/sync_repos.dart  （GITHUB_TOKEN 可选，用于提高速率限制）
// 不引入第三方依赖，纯 dart:io / dart:convert。
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final token = Platform.environment['GITHUB_TOKEN'];
  final since = DateTime.now().toUtc().subtract(const Duration(days: 7));
  final sinceStr = since.toIso8601String().substring(0, 10);
  final uri = Uri.https('api.github.com', '/search/repositories', {
    'q': 'created:>$sinceStr stars:>50',
    'sort': 'stars',
    'order': 'desc',
    'per_page': '30',
  });

  final client = HttpClient();
  try {
    final req = await client.getUrl(uri);
    req.headers.set('Accept', 'application/vnd.github+json');
    req.headers.set('User-Agent', 'gituncle-sync-bot');
    if (token != null && token.isNotEmpty) {
      req.headers.set('Authorization', 'Bearer $token');
    }
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      stderr.writeln('GitHub API ${res.statusCode}: $body');
      exitCode = 1;
      return;
    }
    final data = jsonDecode(body) as Map<String, dynamic>;
    final items = (data['items'] as List).cast<Map<String, dynamic>>();
    final repos = items.map((r) {
      return {
        'fullName': r['full_name'],
        'stars': r['stargazers_count'],
        'forks': r['forks_count'],
        'description': r['description'],
        'language': r['language'],
        'url': r['html_url'],
        'topics': r['topics'] ?? const <String>[],
      };
    }).toList();
    final out = {
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
      'windowDays': 7,
      'count': repos.length,
      'repos': repos,
    };
    final file = File('assets/data/trending.json');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(out)}\n');
    stdout.writeln('✅ synced ${repos.length} repos → assets/data/trending.json');
  } finally {
    client.close();
  }
}
