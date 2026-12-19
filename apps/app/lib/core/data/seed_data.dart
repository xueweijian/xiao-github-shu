import '../models/models.dart';

/// 离线种子数据：开发、测试、截图验收共用，保证结果可复现。
const String kAnchorDate = '2026-12-17';

String _dateOffset(int daysAgo) => DateTime.utc(2026, 12, 17) .subtract(Duration(days: daysAgo)) .toIso8601String() .substring(0, 10);

/// 由「当前 Star + 近 7 天每日增量」反推每日快照
List<StarSnapshot> _snaps(int stars, List<int> growth) {
  final total = growth.fold<int>(0, (a, b) => a + b);
  var current = stars - total;
  final list = <StarSnapshot>[StarSnapshot(date: _dateOffset(7), stars: current < 0 ? 0 : current)];
  for (var i = 0; i < growth.length; i++) {
    current += growth[i];
    list.add(StarSnapshot(date: _dateOffset(growth.length - 1 - i), stars: current));
  }
  if (list.last.date != _dateOffset(0)) list.add(StarSnapshot(date: _dateOffset(0), stars: stars));
  return list;
}

Author _a(String login, String name, String text, int color, {int followers = 0, String bio = ''}) =>
    Author(login: login, name: name, avatarText: text, colorIndex: color, followers: followers, bio: bio);

Comment _c(String id, String repoId, Author author, String content, String time, int likes, {List<Comment> replies = const [], bool isAuthor = false}) =>
    Comment(id: id, repoId: repoId, author: author, content: content, createdAt: time, likes: likes, replies: replies, isAuthor: isAuthor);

Repo _repo({
  required String id, required String owner, required String name, required String descriptionEn, required String titleZh, required String summaryZh, required List<String> tags,
  required RepoCategory category, String? language, String? license, required int stars, required int forks, int contributors = 0, int usedBy = 0, int discussions = 0, int openIssues = 0,
  required List<LanguageSlice> languages, required int cover, required String createdAt, required String updatedAt, required List<int> growth, DeployLevel deploy = DeployLevel.cli,
  HealthLevel health = HealthLevel.thriving, required Author author, int likes = 0, String? demoUrl, bool quickTry = false, int genuine = 96, bool hasChinese = false, bool isNew = false,
  bool isClassic = false, }) => Repo( id: id, owner: owner, name: name, descriptionEn: descriptionEn, titleZh: titleZh,
      summaryZh: summaryZh, tags: tags, category: category, language: language, license: license,
      stats: RepoStats(stars: stars, forks: forks, contributors: contributors, usedBy: usedBy, discussions: discussions, openIssues: openIssues),
      languages: languages, coverIndex: cover, createdAt: createdAt, updatedAt: updatedAt, snapshots: _snaps(stars, growth), deployLevel: deploy, health: health, author: author,
      likes: likes, demoUrl: demoUrl, quickTry: quickTry, genuine: genuine, hasChinese: hasChinese, isNew: isNew, isClassic: isClassic, );

final List<Repo> seedRepos = [
  _repo(id: 'mochidiffusion', owner: 'MochiDiffusion', name: 'MochiDiffusion', descriptionEn: 'Run Stable Diffusion on Mac natively', titleZh: 'MochiDiffusion - 纯本地跑 AI 画图', summaryZh: 'AI说人话：随手画草稿，Mac 本地离线跑 AI 绘画，100%本地安全。给同一个场景换几组提示词，再到图库里比较构图。需要另备模型文件，应用的开源许可不代表模型也采用同一许可。', tags: ['AI绘画', '本地生图', 'macOS'], category: RepoCategory.ai, language: 'Swift', license: 'GPL-3.0', stars: 8000, forks: 363, contributors: 36, usedBy: 96, discussions: 24, openIssues: 61, languages: const [LanguageSlice('Swift', 93), LanguageSlice('Shell', 7)], cover: 0, createdAt: '2022-12-16', updatedAt: '2026-12-06', growth: const [18, 22, 15, 27, 24, 31, 29], deploy: DeployLevel.doubleClick, author: _a('MochiDiffusion', 'MochiDiffusion', 'M', 3, followers: 620), likes: 1200, demoUrl: 'https://github.com/MochiDiffusion/MochiDiffusion', quickTry: true, genuine: 98,),
  _repo(id: 'openmtp', owner: 'ganeshshrivel', name: 'openmtp', descriptionEn: 'OpenMTP – Advanced Android File Transfer Application for macOS', titleZh: 'openmtp - 在 macOS 上用 USB 管理安卓文件', summaryZh: 'USB 数据线连接安卓手机，像本地磁盘一样浏览、拖拽文件，双向传输替代官方 Android File Transfer，大文件拖拽也稳。', tags: ['Android', 'USB 传输', 'macOS'], category: RepoCategory.efficiency, language: 'JavaScript', license: 'GPL-3.0', stars: 7900, forks: 348, contributors: 8, usedBy: 171, discussions: 12, openIssues: 46, languages: const [LanguageSlice('JavaScript', 48), LanguageSlice('TypeScript', 24), LanguageSlice('CSS', 12), LanguageSlice('Shell', 8), LanguageSlice('Go', 4), LanguageSlice('C++', 4)], cover: 5, createdAt: '2019-06-02', updatedAt: '2026-12-11', growth: const [12, 9, 15, 11, 18, 14, 20], deploy: DeployLevel.doubleClick, author: _a('ganeshshrivel', 'ganeshshrivel', 'G', 4, followers: 86), likes: 840),
  _repo(id: 'magic-wormhole', owner: 'magic-wormhole', name: 'magic-wormhole', descriptionEn: 'get things from one computer to another, safely', titleZh: 'magic-wormhole - 念一次性短码传文件', summaryZh: 'AI说人话：一句暗号安全传文件，简单省心。两台电脑各装一个命令行，敲 wormhole send 念出一串短码，对方输入同串码，文件就加密传过去了。', tags: ['加密传输', '命令行', '跨平台'], category: RepoCategory.efficiency, language: 'Python', license: 'MIT', stars: 23200, forks: 780, contributors: 92, usedBy: 326, discussions: 31, openIssues: 118, languages: const [LanguageSlice('Python', 88), LanguageSlice('Shell', 8), LanguageSlice('Makefile', 4)], cover: 2, createdAt: '2015-02-10', updatedAt: '2026-12-09', growth: const [30, 22, 41, 35, 28, 39, 44], deploy: DeployLevel.cli, author: _a('magic-wormhole', 'magic-wormhole', 'W', 1, followers: 410), likes: 920,),
  _repo(id: 'ruff', owner: 'astral-sh', name: 'ruff', descriptionEn: 'An extremely fast Python linter and code formatter, written in Rust.', titleZh: 'ruff - 闪电般快速的 Python 代码排版', summaryZh: 'AI说人话：比原生快百倍的 Python 规范排版器。把 flake8、isort、black 合成一个工具，快到可以放进保存钩子里，提交前自动把格式和常见错误全收拾干净。', tags: ['Python', '代码检查', 'Rust'], category: RepoCategory.efficiency, language: 'Rust', license: 'MIT', stars: 51900, forks: 3000, contributors: 1000, usedBy: 60, discussions: 473, openIssues: 812, languages: const [LanguageSlice('Rust', 94), LanguageSlice('Python', 4), LanguageSlice('Shell', 2)], cover: 3, createdAt: '2022-08-09', updatedAt: '2026-12-16', growth: const [180, 210, 165, 240, 260, 205, 290], deploy: DeployLevel.cli, author: _a('astral-sh', 'astral-sh', 'A', 3, followers: 2300), likes: 1500,),
  _repo(id: 'awesome', owner: 'sindresorhus', name: 'awesome', descriptionEn: 'Awesome lists about all kinds of interesting topics', titleZh: 'awesome - 全网精选开源资源库', summaryZh: 'AI说人话：全网最全精选工具库，已被小叔自动归类。想学一个新领域又不知道从哪下手？这里按主题把全网优质仓库、教程、工具串成清单，顺着链接能一路逛到底。', tags: ['精选资源', '全网最全'], category: RepoCategory.efficiency, license: 'CC0-1.0', stars: 552900, forks: 39000, contributors: 620, usedBy: 24, discussions: 41, openIssues: 77, languages: const [LanguageSlice('Markdown', 100)], cover: 4, createdAt: '2014-07-11', updatedAt: '2026-12-15', growth: const [210, 180, 260, 240, 300, 275, 320], deploy: DeployLevel.doubleClick, author: _a('sindresorhus', 'sindresorhus', 'S', 3, followers: 62000, bio: 'Open source full-time. Creator of awesome lists.'), likes: 1200, genuine: 100, isClassic: true,),
  _repo(id: 'public-apis', owner: 'public-apis', name: 'public-apis', descriptionEn: 'A collective list of free APIs', titleZh: 'public-apis - 独立开发必备！免费公开 API 大合集', summaryZh: 'AI说人话：独立开发必备！免费公开 API 大合集。把全网免费 API 按主题分好类：天气、汇率、电影、地图、随机猫。要做周末项目，先来这里抄个接口再说。', tags: ['API', '独立开发'], category: RepoCategory.efficiency, language: 'Python', license: 'MIT', stars: 504900, forks: 57000, contributors: 2000, usedBy: 2, discussions: 505, openIssues: 210, languages: const [LanguageSlice('Python', 100)], cover: 5, createdAt: '2016-03-20', updatedAt: '2026-12-13', growth: const [160, 190, 175, 210, 205, 230, 245], deploy: DeployLevel.doubleClick, author: _a('public-apis', 'public-apis', 'P', 2, followers: 3400), likes: 950,),
  _repo(id: 'freecodecamp', owner: 'freeCodeCamp', name: 'freeCodeCamp', descriptionEn: "freeCodeCamp.org's open-source codebase and curriculum. Learn math, programming, and computer science for free.", titleZh: 'freeCodeCamp - 零基础边做练习边学前端', summaryZh: 'AI说人话：零基础边做练习边学前端开发。从第一行 HTML 开始，每学一个知识点就有一个小练习等着你，全部免费，浏览器里直接写代码。', tags: ['学习', '前端', '免费课程'], category: RepoCategory.efficiency, language: 'TypeScript', license: 'BSD-3-Clause', stars: 460300, forks: 47000, contributors: 6000, usedBy: 25, discussions: 420, openIssues: 380, languages: const [LanguageSlice('TypeScript', 62), LanguageSlice('JavaScript', 24), LanguageSlice('CSS', 14)], cover: 3, createdAt: '2014-12-24', updatedAt: '2026-12-16', growth: const [140, 155, 130, 175, 160, 190, 210], deploy: DeployLevel.cli, author: _a('freeCodeCamp', 'freeCodeCamp', 'F', 3, followers: 12000), likes: 1100,),
  _repo(id: 'immich', owner: 'immich-app', name: 'immich', descriptionEn: 'High performance self-hosted photo and video management solution.', titleZh: 'immich - 把手机相册自动备份到家里 NAS', summaryZh: 'AI说人话：装在 NAS 上就是个私有版 Google Photos。手机后台自动备份，人脸/地点/时间线检索都有，还能把相册分享给家人。', tags: ['NAS', '相册', '自部署', 'Docker'], category: RepoCategory.hardware, language: 'TypeScript', license: 'AGPL-3.0', stars: 96400, forks: 10900, contributors: 890, usedBy: 2600, discussions: 640, openIssues: 520, languages: const [LanguageSlice('TypeScript', 52), LanguageSlice('Dart', 31), LanguageSlice('Svelte', 17)], cover: 6, createdAt: '2022-02-19', updatedAt: '2026-12-16', growth: const [260, 240, 310, 280, 330, 350, 390], deploy: DeployLevel.docker, author: _a('immich-app', 'immich', 'I', 0, followers: 5200), likes: 1300, demoUrl: 'https://demo.immich.app', quickTry: true,),
  _repo(id: 'open-webui', owner: 'open-webui', name: 'open-webui', descriptionEn: 'User-friendly AI Interface (Supports Ollama, OpenAI API, ...)', titleZh: 'open-webui - 一行命令把大模型装进自己浏览器', summaryZh: 'AI说人话：Docker 一行命令起一个私有的 ChatGPT 界面。接本地 Ollama 也行，接云端 API 也行，多用户、文档问答、语音输入都有。', tags: ['AI', '自部署', 'Docker', '大模型'], category: RepoCategory.ai, language: 'Python', license: 'BSD-3-Clause', stars: 128000, forks: 17200, contributors: 620, usedBy: 3800, discussions: 1200, openIssues: 480, languages: const [LanguageSlice('Python', 46), LanguageSlice('TypeScript', 41), LanguageSlice('Svelte', 13)], cover: 7, createdAt: '2023-10-06', updatedAt: '2026-12-17', growth: const [320, 360, 300, 410, 380, 450, 520], deploy: DeployLevel.docker, author: _a('open-webui', 'open-webui', 'O', 3, followers: 8700), likes: 1500, demoUrl: 'https://openwebui.com',),
  _repo(id: 'comfyui', owner: 'comfyanonymous', name: 'ComfyUI', descriptionEn: 'The most powerful and modular diffusion model GUI, api and backend with a graph/nodes interface.', titleZh: 'ComfyUI - 拖拽节点拼出 AI 绘画流水线', summaryZh: 'AI说人话：把模型、提示词、放大、换脸拆成一个个节点，连线即成流程。别人做好的工作流可以直接导入，改一个参数就是新风格。', tags: ['AI', '图像生成', '工作流', '节点'], category: RepoCategory.ai, language: 'Python', license: 'GPL-3.0', stars: 86000, forks: 9400, contributors: 720, usedBy: 4200, discussions: 880, openIssues: 610, languages: const [LanguageSlice('Python', 88), LanguageSlice('JavaScript', 9), LanguageSlice('CSS', 3)], cover: 1, createdAt: '2023-01-17', updatedAt: '2026-12-17', growth: const [290, 310, 270, 360, 340, 400, 430], deploy: DeployLevel.build, author: _a('comfyanonymous', 'comfyanonymous', 'C', 3, followers: 4600), likes: 1400,),
  _repo(id: 'syncthing', owner: 'syncthing', name: 'syncthing', descriptionEn: 'Open Source Continuous File Synchronization', titleZh: 'syncthing - 旧手机改造成家庭监控的同步底座', summaryZh: 'AI说人话：不经过任何云盘。家里的 NAS 装上 Syncthing，手机相册自动增量同步过去，删掉云端会员也能随时翻照片。', tags: ['NAS', '自部署', '同步', '隐私'], category: RepoCategory.hardware, language: 'Go', license: 'MPL-2.0', stars: 91700, forks: 6100, contributors: 520, usedBy: 1400, discussions: 268, openIssues: 392, languages: const [LanguageSlice('Go', 71), LanguageSlice('HTML', 17), LanguageSlice('JavaScript', 12)], cover: 2, createdAt: '2013-10-25', updatedAt: '2026-12-14', growth: const [95, 120, 88, 140, 132, 150, 171], deploy: DeployLevel.docker, author: _a('syncthing', 'syncthing', 'S', 2, followers: 1900), likes: 1050, isClassic: true,),
  _repo(id: 'excalidraw', owner: 'excalidraw', name: 'excalidraw', descriptionEn: 'Virtual whiteboard for sketching hand-drawn like diagrams', titleZh: 'excalidraw - 开会时随手画一张架构草图', summaryZh: 'AI说人话：打开网页就能画，白板风格不追求好看，胜在随手。多人实时协作，改完直接发链接，对方不用装任何东西。', tags: ['白板', '协作', '手绘风', '设计'], category: RepoCategory.design, language: 'TypeScript', license: 'MIT', stars: 121500, forks: 13800, contributors: 460, usedBy: 5100, discussions: 230, openIssues: 340, languages: const [LanguageSlice('TypeScript', 86), LanguageSlice('CSS', 9), LanguageSlice('HTML', 5)], cover: 6, createdAt: '2020-01-03', updatedAt: '2026-12-15', growth: const [150, 165, 140, 190, 175, 210, 230], deploy: DeployLevel.doubleClick, author: _a('excalidraw', 'Excalidraw', 'E', 5, followers: 7400), likes: 1200, demoUrl: 'https://excalidraw.com', quickTry: true, hasChinese: true,),
  _repo(id: 'jellyfin', owner: 'jellyfin', name: 'jellyfin', descriptionEn: 'The Free Software Media System', titleZh: 'jellyfin - 不花钱搭一个私人影院', summaryZh: 'AI说人话：完全免费的媒体服务器。电影、剧集、音乐刮好海报和字幕，手机、电视、平板随时接着看，没有会员也没有广告。', tags: ['影音', 'NAS', '自部署', '媒体库'], category: RepoCategory.media, language: 'C#', license: 'GPL-3.0', stars: 45200, forks: 3900, contributors: 1100, usedBy: 1900, discussions: 310, openIssues: 420, languages: const [LanguageSlice('C#', 78), LanguageSlice('JavaScript', 14), LanguageSlice('Shell', 8)], cover: 5, createdAt: '2018-12-08', updatedAt: '2026-12-13', growth: const [85, 92, 78, 110, 96, 120, 131], deploy: DeployLevel.docker, author: _a('jellyfin', 'Jellyfin', 'J', 5, followers: 3300), likes: 1000,),
  _repo(id: 'tauri', owner: 'tauri-apps', name: 'tauri', descriptionEn: 'Build smaller, faster, and more secure desktop and mobile applications with a web frontend.', titleZh: 'tauri - 用前端技术打包一个轻量桌面应用', summaryZh: 'AI说人话：写 React/Vue 界面，Rust 做外壳。打包出来的安装包只有几 MB，内存占用比 Electron 低一大截，还能顺手出移动端。', tags: ['桌面应用', 'Rust', '前端'], category: RepoCategory.efficiency, language: 'Rust', license: 'MIT', stars: 92000, forks: 2900, contributors: 480, usedBy: 6400, discussions: 260, openIssues: 310, languages: const [LanguageSlice('Rust', 68), LanguageSlice('TypeScript', 22), LanguageSlice('Shell', 10)], cover: 4, createdAt: '2019-07-18', updatedAt: '2026-12-15', growth: const [140, 155, 130, 180, 170, 195, 215], deploy: DeployLevel.cli, author: _a('tauri-apps', 'Tauri', 'T', 4, followers: 6800), likes: 1150,),
  _repo(id: 'shadcn-ui', owner: 'shadcn-ui', name: 'ui', descriptionEn: 'Beautifully designed components that you can copy and paste into your apps.', titleZh: 'shadcn/ui - 复制粘贴就能用的界面组件', summaryZh: 'AI说人话：不是装一个组件库，而是把源码直接抄进你的项目。按钮、弹窗、表格都按你的设计 token 改，改完就是你的。', tags: ['组件', '前端', 'Tailwind', '设计'], category: RepoCategory.design, language: 'TypeScript', license: 'MIT', stars: 82000, forks: 6200, contributors: 380, usedBy: 12000, discussions: 190, openIssues: 230, languages: const [LanguageSlice('TypeScript', 91), LanguageSlice('CSS', 9)], cover: 3, createdAt: '2023-01-04', updatedAt: '2026-12-16', growth: const [170, 185, 160, 210, 195, 225, 250], deploy: DeployLevel.cli, author: _a('shadcn-ui', 'shadcn', 'S', 3, followers: 9100), likes: 1150, demoUrl: 'https://ui.shadcn.com', quickTry: true,),
  _repo(id: 'free-programming-books', owner: 'EbookFoundation', name: 'free-programming-books', descriptionEn: 'Freely available programming books', titleZh: 'free-programming-books - 按语言找免费编程读物', summaryZh: 'AI说人话：想找中文的、免费的、能直接下载的编程书？按语言和主题翻，这里收录了上千本，连小众语言的教程都有。', tags: ['电子书', '学习', '中文'], category: RepoCategory.efficiency, language: 'Python', license: 'CC-BY-4.0', stars: 403800, forks: 67000, contributors: 3000, usedBy: 38, discussions: 404, openIssues: 132, languages: const [LanguageSlice('Python', 55), LanguageSlice('Markdown', 45)], cover: 4, createdAt: '2013-10-11', updatedAt: '2026-12-12', growth: const [120, 135, 110, 150, 145, 160, 175], deploy: DeployLevel.doubleClick, author: _a('EbookFoundation', 'EbookFoundation', 'E', 4, followers: 2100), likes: 900, hasChinese: true,),
  _repo(id: 'coding-interview-university', owner: 'jwasham', name: 'coding-interview-university', descriptionEn: 'A complete computer science study plan to become a software engineer.', titleZh: 'coding-interview-university - 把编程面试复习拆成每日清单', summaryZh: 'AI说人话：一份被无数人抄过的自学路线。数据结构、算法、系统设计，按周拆成可勾选的清单，配套练习题，面试前照着刷。', tags: ['面试', '算法', '学习'], category: RepoCategory.efficiency, license: 'CC-BY-SA-4.0', stars: 365800, forks: 85000, contributors: 323, usedBy: 20, discussions: 366, openIssues: 54, languages: const [LanguageSlice('Markdown', 100)], cover: 3, createdAt: '2016-02-23', updatedAt: '2026-12-08', growth: const [90, 85, 110, 95, 120, 105, 130], deploy: DeployLevel.doubleClick, author: _a('jwasham', 'John Washam', 'J', 3, followers: 9800), likes: 880, health: HealthLevel.chill,),
  _repo(id: 'browser-use', owner: 'browser-use', name: 'browser-use', descriptionEn: 'Make websites accessible for AI agents.', titleZh: 'browser-use - 让 AI 自己开浏览器替你干活', summaryZh: 'AI说人话：给 AI 配一台浏览器，让它自己点按钮、填表单、抓数据。开箱即用的 Python 库，接上你自己的大模型就能跑。', tags: ['AI', 'Agent', '自动化'], category: RepoCategory.ai, language: 'Python', license: 'MIT', stars: 61800, forks: 6900, contributors: 310, usedBy: 980, discussions: 140, openIssues: 390, languages: const [LanguageSlice('Python', 92), LanguageSlice('TypeScript', 8)], cover: 7, createdAt: '2024-10-31', updatedAt: '2026-12-17', growth: const [420, 380, 350, 460, 510, 480, 590], deploy: DeployLevel.cli, author: _a('browser-use', 'browser-use', 'B', 1, followers: 3600), likes: 1320, isNew: true, genuine: 93,),
  _repo(id: 'legacy-tool', owner: 'old-maintainer', name: 'legacy-tool', descriptionEn: 'A once-popular utility that has not been updated for two years.', titleZh: 'legacy-tool - 曾经的神器，如今停更两年', summaryZh: 'AI说人话：功能仍然好用，但最后提交停在两年前，issue 没人回。适合当备用方案，不建议放进生产环境。', tags: ['工具', '停更'], category: RepoCategory.efficiency, language: 'Go', license: 'Apache-2.0', stars: 14200, forks: 900, contributors: 45, usedBy: 210, discussions: 18, openIssues: 190, languages: const [LanguageSlice('Go', 100)], cover: 3, createdAt: '2019-03-02', updatedAt: '2024-10-01', growth: const [2, 3, 1, 2, 4, 2, 3], deploy: DeployLevel.cli, health: HealthLevel.icu, author: _a('old-maintainer', 'old-maintainer', 'O', 3, followers: 120), likes: 320, genuine: 89,),
];

final Map<String, List<Comment>> seedComments = {
  'mochidiffusion': const [], 'openmtp': [ _c('c1', 'openmtp', _a('linus-cn', '林晓', '林', 2), 'M3 的机器上终于不用再装那个官方助手了，插线就认，拖拽传 4K 视频也没断过。', '2026-12-12T09:20:00Z', 23, replies: [
      _c('c1-1', 'openmtp', _a('ganeshshrivel', 'ganeshshrivel', 'G', 4), '感谢反馈！新版默认开了断点续传，大文件更稳。', '2026-12-12T10:05:00Z', 8, isAuthor: true), ]),
    _c('c2', 'openmtp', _a('nas-keeper', '垃圾佬阿凯', '凯', 4), '飞牛 NAS 上装了个 Docker 版，局域网传照片给家里人用，比网盘舒服。', '2026-12-14T21:40:00Z', 11), ],
  'immich': [_c('c3', 'immich', _a('old-phone', '旧手机改造', '旧', 0), 'N100 小主机跑起来风扇都不转，2 万张照片导入花了大概 40 分钟。', '2026-12-16T08:30:00Z', 34)],
  'ruff': [_c('c4', 'ruff', _a('py-lover', '写 Python 的小周', '周', 1), '把 flake8 + isort + black 全换成 ruff 之后，CI 从 3 分钟降到 20 秒，真香。', '2026-12-15T14:12:00Z', 57)],
  'syncthing': [_c('c5', 'syncthing', _a('home-lab', '家庭机房', '机', 3), '记得把 .stfolder 目录排除，不然同步会自己打架。', '2026-12-11T19:02:00Z', 19)], };

final List<PrivateNote> seedNotes = [
  PrivateNote(id: 'n1', repoId: 'mochidiffusion', title: 'MochiDiffusion 本地出图笔记', content: '# 家里 M2 跑图\n\n- 模型放 `~/Documents/models`\n- 提示词先写构图，再写风格\n- **显存不够就把步数降到 20**', updatedAt: '2026-12-15T21:10:00Z', tags: ['AI', '待试'], isPinned: true),
  PrivateNote(id: 'n2', repoId: 'immich', title: '给爸妈家搭 NAS 相册', content: '- N100 小主机 + 4T 硬盘\n- Docker compose 一把起\n- 记得开定时备份\n', updatedAt: '2026-12-12T08:30:00Z', tags: ['NAS', '家里']),
  PrivateNote(id: 'n3', repoId: 'openmtp', title: '周末给旧安卓机倒照片', content: '1. 插数据线选文件传输模式\n2. 打开 OpenMTP 勾选 DCIM\n3. 传完校验 md5', updatedAt: '2026-12-10T19:00:00Z', tags: ['周末折腾']), ];

final List<FollowedBlogger> seedBloggers = [
  FollowedBlogger(author: _a('sindresorhus', 'Sindre Sorhus', 'S', 3, followers: 62000, bio: 'Open source full-time.'), tagline: 'awesome 系列之父 · 只发高质量小工具', bigNews: '本周新发：一个 200KB 的 macOS 菜单栏番茄钟', repoCount: 142, starTotal: 2400000, isFollowing: true),
  FollowedBlogger(author: _a('gaearon', 'Dan Abramov', 'D', 5, followers: 91000, bio: 'React · just JavaScript'), tagline: 'React 核心成员 · 只推高价值长文', bigNews: '发布了关于 RSC 数据流的万字拆解', repoCount: 86, starTotal: 1800000, isFollowing: true),
  FollowedBlogger(author: _a('antfu', 'Anthony Fu', 'A', 6, followers: 54000, bio: 'Vue / Vite core team'), tagline: 'Vue / Vite 核心 · 新玩具首发地', bigNews: '刚给一个冷门神器点了 Star：eslint-config-flat-gitignore', repoCount: 213, starTotal: 1200000, isFollowing: true),
  FollowedBlogger(author: _a('ruanyf', '阮一峰', '阮', 2, followers: 78000, bio: '科技爱好者周刊'), tagline: '每周五科技周刊 · 中文技术圈活字典', bigNews: '《科技爱好者周刊》第 380 期已更新', repoCount: 54, starTotal: 620000, isFollowing: false),
  FollowedBlogger(author: _a('DIYgod', 'DIYgod', 'D', 0, followers: 32000, bio: 'RSSHub 作者'), tagline: 'RSSHub 作者 · 自部署玩家', bigNews: 'RSSHub 新增支持 12 个站点', repoCount: 96, starTotal: 980000, isFollowing: false),
];

final List<ActivityMessage> seedMessages = [
  ActivityMessage(id: 'm1', kind: MessageKind.pr, title: '你 Star 的仓库有新 PR 等你评审', body: 'immich-app/immich · #14208「中文相册时间线修复」', time: '10 分钟前', unread: true, repoFullName: 'immich-app/immich'),
  ActivityMessage(id: 'm2', kind: MessageKind.star, title: '新星速递：今日涨星 +590', body: 'browser-use/browser-use 正在冲刺 6.2 万 Star', time: '1 小时前', unread: true, repoFullName: 'browser-use/browser-use'),
  ActivityMessage(id: 'm3', kind: MessageKind.release, title: '你关注的项目发布了新版本', body: 'astral-sh/ruff v0.15.0 · 修复 23 个问题，新增中文文档', time: '3 小时前', unread: true, repoFullName: 'astral-sh/ruff'),
  ActivityMessage(id: 'm4', kind: MessageKind.follow, title: '宝藏博主更新了', body: 'Anthony Fu 给冷门神器点了 Star', time: '昨天', repoFullName: null),
  ActivityMessage(id: 'm5', kind: MessageKind.system, title: '你的许愿被 3 位开发者认领', body: '「批量给照片加徕卡水印」已有人立项', time: '2 天前', repoFullName: null), ];

final List<WishItem> seedWishes = [ WishItem(id: 'w1', content: '求一个能自动把微信语音转文字并总结待办的本地工具', authorName: '通勤党', supporters: 286, time: '2 小时前', status: '求立项', category: 'AI'),
  WishItem(id: 'w2', content: '求一个能批量给照片加徕卡水印的免费工具', authorName: '拍照的小明', supporters: 512, time: '5 小时前', status: '有人立项', category: '影音'),
  WishItem(id: 'w3', content: '上班假装在编译代码的摸鱼神器，越像越好的那种', authorName: '摸鱼大师', supporters: 1024, time: '昨天', status: '求立项', category: '整活'),
  WishItem(id: 'w4', content: '旧安卓手机改造成家庭监控，要能手机远程看', authorName: '旧手机改造', supporters: 431, time: '昨天', status: '已上线', category: '硬件'),
  WishItem(id: 'w5', content: '求一个 Obsidian 主题，能把周报一键生成漂亮表格', authorName: '笔记控', supporters: 198, time: '2 天前', status: '求立项', category: '效率'), ];

final List<TeamUpPost> seedTeamUps = [
  TeamUpPost(id: 't1', project: '菜谱收藏夹', authorName: '阿柯', role: '缺前端', description: '已经写完爬虫和后端，就差一个漂亮的 Flutter 界面，想做成小红书那种卡片流。', tags: ['Flutter', '开源', '求第一批内测'], time: '30 分钟前', applicants: 4),
  TeamUpPost(id: 't2', project: 'Markdown 周报生成器', authorName: '小周', role: '缺设计', description: '功能都跑起来了，想要一套好看的模板和封面图，一起署名开源。', tags: ['Markdown', '设计', '缺前端'], time: '2 小时前', applicants: 2),
  TeamUpPost(id: 't3', project: '旧手机家庭监控', authorName: '旧手机改造', role: '缺测试', description: '需要几台不同型号的旧安卓机做适配，最好能帮忙提 PR。', tags: ['Android', '硬件', '求 PR'], time: '5 小时前', applicants: 7),
  TeamUpPost(id: 't4', project: '终端里的电子宠物', authorName: '摸鱼大师', role: '摇人', description: '想在终端里养一只会催你写代码的猫，已经写完渲染，诚邀一起整活。', tags: ['Rust', '整活', '求 Star 过百'], time: '昨天', applicants: 11), ];

final List<AwesomeCollection> seedCollections = [
  AwesomeCollection(id: 'selfhost', title: '家庭 NAS 必装清单', subtitle: '从相册到影院，一台小主机全搞定', emoji: '🏠', repoCount: 4, items: seedRepos.where((r) => ['immich', 'syncthing', 'jellyfin', 'open-webui'].contains(r.id)).toList(), updatedAt: '2026-12-16'),
  AwesomeCollection(id: 'ai', title: '本地 AI 炼丹工具箱', subtitle: '不联网也能跑的生图与对话', emoji: '🧪', repoCount: 4, items: seedRepos.where((r) => ['mochidiffusion', 'comfyui', 'open-webui', 'browser-use'].contains(r.id)).toList(), updatedAt: '2026-12-17'),
  AwesomeCollection(id: 'efficiency', title: '打工人效率三件套', subtitle: '写完就下班，工具替你加班', emoji: '⚡', repoCount: 4, items: seedRepos.where((r) => ['ruff', 'excalidraw', 'tauri', 'shadcn-ui'].contains(r.id)).toList(), updatedAt: '2026-12-15'),
];

Repo _byId(String id) => seedRepos.firstWhere((r) => r.id == id);

final List<ArenaBattle> seedBattles = [
  ArenaBattle(id: 'b1', title: 'immich vs syncthing', subtitle: 'NAS 相册与文件同步之争', left: _byId('immich'), right: _byId('syncthing'), leftVotes: 6800, rightVotes: 3200, dimensions: const ['中文支持', '部署难度', '更新频率', '社区口碑'], leftScores: const [0.9, 0.7, 0.95, 0.92], rightScores: const [0.75, 0.85, 0.6, 0.7], tags: const ['#相册', '#自部署'], comments: const [
    ArenaComment(id: 'b1-c1', authorName: '@相册老陈', avatar: '陈', text: 'immich 的人脸聚类和时间线检索很顺手，给爸妈手机开了自动备份，再也不用定期挑照片导出。', likes: 486),
    ArenaComment(id: 'b1-c2', authorName: '@同步党小苏', avatar: '苏', text: 'syncthing 点对点直连不过云，相册和代码仓库多设备增量同步很稳，首次配对要盯一下离线连接。', likes: 312),
    ArenaComment(id: 'b1-c3', authorName: '@家庭机房老王', avatar: '王', text: '俩都装在 N100 小主机上：immich 管照片备份，syncthing 管文件夹同步，分工明确互不打架。', likes: 158),
  ]),
  ArenaBattle(id: 'b2', title: 'ruff vs magic-wormhole', subtitle: '命令行效率工具横向 PK', left: _byId('ruff'), right: _byId('magic-wormhole'), leftVotes: 9100, rightVotes: 900, dimensions: const ['速度', '规则覆盖', '易用性', '社区口碑'], leftScores: const [0.98, 0.9, 0.95, 0.94], rightScores: const [0.55, 0.5, 0.72, 0.58], tags: const ['#Python', '#效率'], comments: const [
    ArenaComment(id: 'b2-c1', authorName: '@写 Python 的小周', avatar: '周', text: 'ruff 把 flake8、isort、black 合成一个二进制，保存即检查，CI 耗时直接砍到零头。', likes: 572),
    ArenaComment(id: 'b2-c2', authorName: '@命令行玩家小武', avatar: '武', text: 'wormhole 念一串短码就能把文件加密发到另一台机器，跨系统传包比挂网盘省心。', likes: 268),
    ArenaComment(id: 'b2-c3', authorName: '@运维老李', avatar: '李', text: '一个是代码规范工具，一个是传输工具，场景完全不同；真要选，就看你最近在写代码还是在传文件。', likes: 96),
  ]),
];

final List<AlternativeMapping> seedAlternatives = [ AlternativeMapping(paidName: 'Photoshop', paidEmoji: '🖌️', repos: [seedRepos[10]], reason: '日常修图 / 画草图完全够用，开源免费', priceHint: '省 ¥888/年'),
  AlternativeMapping(paidName: 'Notion', paidEmoji: '📝', repos: [seedRepos[9]], reason: '笔记 + 数据库 + 团队协作，可自部署', priceHint: '省 ¥240/年'),
  AlternativeMapping(paidName: '百度网盘', paidEmoji: '☁️', repos: [seedRepos[10], seedRepos[2]], reason: 'NAS 同步 + 局域网秒传，不再限速', priceHint: '省 ¥298/年'),
  AlternativeMapping(paidName: '收费录屏', paidEmoji: '🎥', repos: [seedRepos[11]], reason: '无时长限制、无水印的录屏方案', priceHint: '省 ¥168/年'), ];

final List<HardwareScene> seedHardwareScenes = [ HardwareScene(id: 'n100', name: 'N100 小主机', emoji: '🖥️', hint: '低功耗 7×24 跑 Docker，N 卡用户', repos: [seedRepos[10], seedRepos[11], seedRepos[8]]),
  HardwareScene(id: 'oldphone', name: '旧安卓手机改造', emoji: '📱', hint: '闲置手机秒变家庭监控 / 软路由面板', repos: [seedRepos[10], seedRepos[7]]),
  HardwareScene(id: 'raspberry', name: '树莓派', emoji: '🍓', hint: '1GB 内存也能跑的轻量服务', repos: [seedRepos[2], seedRepos[10]]),
  HardwareScene(id: 'nas-docker', name: '群晖 Docker', emoji: '📦', hint: '一套 compose 文件全搞定', repos: [seedRepos[8], seedRepos[11], seedRepos[10], seedRepos[7]]), ];

final Repo kDownloadRepo = _byId('mochidiffusion');

final List<DownloadAsset> seedDownloads = const [
  DownloadAsset(platform: 'macOS', fileName: 'MochiDiffusion-2.4.1-arm64.dmg', sizeLabel: '48.2 MB', recommendedFor: 'Apple Silicon（M1/M2/M3/M4）', isPrimary: true, checksum: 'sha256:9f2c…a1e4'),
  DownloadAsset(platform: 'macOS', fileName: 'MochiDiffusion-2.4.1-x64.dmg', sizeLabel: '52.7 MB', recommendedFor: 'Intel 芯片 Mac', isPrimary: false, checksum: 'sha256:41ab…c9d0'),
  DownloadAsset(platform: 'Windows', fileName: 'MochiDiffusion-2.4.1-win-x64.zip', sizeLabel: '61.4 MB', recommendedFor: 'Windows 10/11 x64', isPrimary: false, checksum: 'sha256:7c3e…b2f1'),
  DownloadAsset(platform: 'Linux', fileName: 'MochiDiffusion-2.4.1-x86_64.AppImage', sizeLabel: '55.9 MB', recommendedFor: 'Ubuntu / Fedora / Arch', isPrimary: false, checksum: 'sha256:2b8a…d4e6'),
  DownloadAsset(platform: 'Android', fileName: 'MochiDiffusion-2.4.1-arm64-v8a.apk', sizeLabel: '34.6 MB', recommendedFor: '骁龙 8 Gen 2 以上机型', isPrimary: false, checksum: 'sha256:c3d7…f8a2'), ];

const DeviceProfile seedDevice = DeviceProfile(model: 'MacBook Pro 14"', os: 'macOS 15.2', arch: 'arm64', ram: '16 GB');

final List<CodeFile> seedCodeFiles = [ CodeFile( path: 'src/index.ts', language: 'typescript', summary: '整个库的入口文件，导出 3 个函数和 1 个类型', code: '''import { runPipeline } from './pipeline';
import { createAgent } from './agent';
import type { AgentOptions } from './types';

export { createAgent };

export async function run(task: string, options?: AgentOptions) {
  const agent = createAgent(options);
  return runPipeline(agent, task);
}''', explanations: [ CodeExplanation(startLine: 1, endLine: 3, plainText: '先导入三个内部模块：流水线、Agent 工厂、配置类型。'), CodeExplanation(startLine: 5, endLine: 5, plainText: '把 createAgent 直接暴露给使用者，方便自定义实例。'),
      CodeExplanation(startLine: 7, endLine: 10, plainText: 'run 是唯一的主入口：先建 Agent，再交给 runPipeline 执行任务。'), ], ), CodeFile(
    path: 'src/pipeline.ts', language: 'typescript', summary: '任务执行流水线：拆步骤、调工具、汇总结果', code: '''export async function runPipeline(agent: Agent, task: string) {
  const steps = await agent.plan(task);
  const results = [];
  for (const step of steps) {
    // 每一步都先问模型该调哪个工具
    const action = await agent.decide(step, results);
    results.push(await agent.act(action));
  }
  return agent.finish(task, results);
}''', explanations: [ CodeExplanation(startLine: 1, endLine: 2, plainText: '先把大任务拆成若干步骤，这是 agent.plan 做的事。'),
      CodeExplanation(startLine: 4, endLine: 7, plainText: '循环里每一步都让模型决定调用哪个工具，把结果不断累积。', isPitfall: true), CodeExplanation(startLine: 8, endLine: 8, plainText: '最后把所有结果交给模型总结成一句人话。'), ], ), ];

final List<VisualizationShowcase> seedVisualizations = [ VisualizationShowcase(kind: VisualizationKind.mcpConfig, repo: _byId('browser-use'), headline: '一键复制 MCP 配置 JSON', payload: '''{
  "mcpServers": {
    "browser-use": {
      "command": "uvx",
      "args": ["browser-use", "--mcp"],
      "env": { "OPENAI_API_KEY": "<YOUR_KEY>" }
    }
  }
}'''), VisualizationShowcase(kind: VisualizationKind.fontPreview, repo: _byId('awesome'), headline: '输入中文实时预览字形', payload: 'Maple Mono'),
  VisualizationShowcase(kind: VisualizationKind.model3d, repo: _byId('tauri'), headline: '手指拖动 360° 预览 STL 模型', payload: 'GitUncle-Cat.stl'), ];

final ArchetypeCard seedArchetype = const ArchetypeCard( title: 'AI 炼丹师 × 赛博仓鼠', subtitle: '2026 年度极客成分鉴定', traits: ['#深夜逛开源', '#AI重度用户', '#工具收集癖', '#自部署上瘾'],
  stats: {'浏览仓库': 1286, 'Star 收藏': 342, '自部署': 11, '夜间活跃': 78}, period: '2026 全年', matchedPercent: 85, matchedDesc: '85% 的时间在折腾 AI 工具，15% 的时间在收藏吃灰', );

/// 项目体检报告：按仓库的 health / deploy 字段推导，保证与卡片一致
HealthReport healthReportFor(Repo repo) {
  final days = switch (repo.health) {
    HealthLevel.thriving => 1, HealthLevel.chill => 28, HealthLevel.icu => 420, HealthLevel.abandoned => 900, };
  final ratio = repo.stats.openIssues == 0 ? 0.0 : (repo.stats.openIssues / (repo.stats.openIssues + 240)).clamp(0.0, 1.0);
  final ram = switch (repo.deployLevel) {
    DeployLevel.doubleClick => 2048, DeployLevel.cli => 1024, DeployLevel.docker => 4096, DeployLevel.build => 8192, };
  final licenseHint = switch (repo.license) {
    'MIT' => 'MIT：随便商用，放心抄', 'Apache-2.0' => 'Apache-2.0：可商用，保留声明即可', 'GPL-3.0' => 'GPL-3.0：用了它你的项目也得开源', 'AGPL-3.0' => 'AGPL-3.0：连服务端部署都要开源', _ => '${repo.license ?? '未声明'}：使用前先看 LICENSE 原文', };
  final risk = switch (repo.license) {
    'MIT' || 'Apache-2.0' || 'CC0-1.0' || 'CC-BY-4.0' => 'low', 'GPL-3.0' || 'MPL-2.0' => 'medium', _ => 'high', };
  return HealthReport( repo: repo, health: repo.health, deployLevel: repo.deployLevel, lastCommitDaysAgo: days, openIssueRatio: ratio,
    maintainerReplyHours: repo.health == HealthLevel.thriving ? 6 : 240, licenseHint: licenseHint, licenseRisk: risk, ramMb: ram, gpuRequired: repo.category == RepoCategory.ai || repo.id == 'comfyui',
    verdict: switch (repo.health) {
      HealthLevel.thriving => '每周都在更新，作者回复很快，现在上车正合适。', HealthLevel.chill => '更新节奏佛系，但功能稳定，适合当长期工具。', HealthLevel.icu => '已经很久没人维护，issue 堆着没人回，谨慎入坑。',
      HealthLevel.abandoned => '大概率跑路，只建议参考代码，不建议直接上生产。', }, checks: [ HealthCheck(label: '最近一年有提交', passed: days < 365, detail: days == 0 ? '今天有提交' : '最近提交在 $days 天前'),
      HealthCheck(label: 'Issue 有维护者回复', passed: repo.health == HealthLevel.thriving || repo.health == HealthLevel.chill, detail: '平均 ${repo.health == HealthLevel.thriving ? 6 : 240} 小时'),
      HealthCheck(label: '有清晰的开源协议', passed: repo.license != null, detail: repo.license ?? '未声明'),
      HealthCheck(label: '支持中文文档', passed: repo.hasChinese, detail: repo.hasChinese ? '有中文 README' : '暂无中文文档'), ], );
}
