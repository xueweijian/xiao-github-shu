import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_bottom_nav.dart';
import '../features/arena/presentation/alternatives_screen.dart';
import '../features/arena/presentation/arena_screen.dart';
import '../features/blindbox/presentation/archetype_screen.dart';
import '../features/blindbox/presentation/blindbox_screen.dart';
import '../features/collections/presentation/collections_screen.dart';
import '../features/community/presentation/team_up_screen.dart';
import '../features/community/presentation/wishlist_screen.dart';
import '../features/discover/presentation/discover_screen.dart';
import '../features/discover/presentation/hot_screen.dart';
import '../features/hardware/presentation/download_screen.dart';
import '../features/hardware/presentation/hardware_screen.dart';
import '../features/messages/presentation/messages_screen.dart';
import '../features/notes/presentation/note_editor_screen.dart';
import '../features/notes/presentation/notes_list_screen.dart';
import '../features/profile/presentation/bloggers_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/publish/presentation/publish_ai_screen.dart';
import '../features/publish/presentation/publish_screen.dart';
import '../features/publish/presentation/publish_select_screen.dart';
import '../features/repo/presentation/code_reader_screen.dart';
import '../features/repo/presentation/health_screen.dart';
import '../features/repo/presentation/repo_detail_screen.dart';
import '../features/repo/presentation/repo_source_screen.dart';
import '../features/repo/presentation/visualizations_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/star_garden/presentation/star_garden_screen.dart';
import '../features/welcome/presentation/oauth_consent_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';

/// 全局路由表（go_router）。Web 端使用 path URL 策略（无 #），深链可直接打开。
/// 5 个 Tab（发现/热榜/发布/许愿池/我的）走 StatefulShellRoute 保持各自滚动状态；
/// 其余 23 个二级页面挂在根 Navigator 上，全屏覆盖底栏。
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter createRouter({String initialLocation = '/discover'}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => _ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/discover', builder: (_, _) => const DiscoverScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/hot',
              builder: (_, _) => const HotScreen(),
              routes: [GoRoute(path: 'arena', builder: (_, _) => const ArenaScreen())],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/publish',
              builder: (_, _) => const PublishScreen(),
              routes: [
                GoRoute(path: 'ai', builder: (_, _) => const PublishAiScreen()),
                GoRoute(path: 'select', builder: (_, _) => const PublishSelectScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [GoRoute(path: '/wishlist', builder: (_, _) => const WishlistScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/me', builder: (_, _) => const ProfileScreen())]),
        ],
      ),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/auth/github', builder: (_, _) => const OAuthConsentScreen()),
      GoRoute(
        path: '/repo/:id',
        builder: (_, state) => RepoDetailScreen(repoId: state.pathParameters['id']!),
        routes: [
          GoRoute(path: 'source', builder: (_, state) => RepoSourceScreen(repoId: state.pathParameters['id']!)),
          GoRoute(path: 'code', builder: (_, state) => CodeReaderScreen(repoId: state.pathParameters['id']!)),
          GoRoute(path: 'health', builder: (_, state) => HealthScreen(repoId: state.pathParameters['id']!)),
          GoRoute(path: 'download', builder: (_, state) => DownloadScreen(repoId: state.pathParameters['id']!)),
        ],
      ),
      GoRoute(path: '/visualizations', builder: (_, state) => VisualizationsScreen(initialKind: state.uri.queryParameters['kind'])),
      GoRoute(path: '/search', builder: (_, state) => SearchScreen(initialQuery: state.uri.queryParameters['q'] ?? '')),
      GoRoute(path: '/collections', builder: (_, _) => const CollectionsScreen()),
      GoRoute(path: '/team-up', builder: (_, _) => const TeamUpScreen()),
      GoRoute(path: '/messages', builder: (_, _) => const MessagesScreen()),
      GoRoute(path: '/blindbox', builder: (_, _) => const BlindboxScreen()),
      GoRoute(path: '/archetype', builder: (_, _) => const ArchetypeScreen()),
      GoRoute(path: '/bloggers', builder: (_, _) => const BloggersScreen()),
      GoRoute(path: '/star-garden', builder: (_, _) => const StarGardenScreen()),
      GoRoute(
        path: '/notes',
        builder: (_, _) => const NotesListScreen(),
        routes: [
          GoRoute(
            path: 'editor',
            builder: (_, state) => NoteEditorScreen(
              noteId: state.uri.queryParameters['id'],
              repoId: state.uri.queryParameters['repo'],
            ),
          ),
        ],
      ),
      GoRoute(path: '/hardware', builder: (_, _) => const HardwareScreen()),
      GoRoute(path: '/arena', builder: (_, _) => const ArenaScreen()),
      GoRoute(path: '/alternatives', builder: (_, state) => AlternativesScreen(initialQuery: state.uri.queryParameters['q'] ?? '')),
    ],
  );
}

class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (i) => navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex),
      ),
    );
  }
}
