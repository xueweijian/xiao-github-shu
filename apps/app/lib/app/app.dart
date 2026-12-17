import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/data/local_store.dart';
import '../core/providers/app_state.dart';
import 'router.dart';
import 'theme/tokens.dart';

class GitUncleApp extends ConsumerStatefulWidget {
  const GitUncleApp({super.key});

  @override
  ConsumerState<GitUncleApp> createState() => _GitUncleAppState();
}

class _GitUncleAppState extends ConsumerState<GitUncleApp> {
  late final router = createRouter();

  @override
  void initState() {
    super.initState();
    if (LocalStore.isReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(appStateProvider.notifier).restoreFromLocal();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '小github叔 GitUncle',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      builder: (context, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child ?? const SizedBox.shrink()),
    );
  }
}
