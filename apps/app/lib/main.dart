import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/data/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs = await SharedPreferences.getInstance();
    LocalStore.init(prefs);
  } catch (_) {
    // Web 隐私模式等场景下存储不可用，降级为纯内存态
  }
  runApp(const ProviderScope(child: GitUncleApp()));
}
