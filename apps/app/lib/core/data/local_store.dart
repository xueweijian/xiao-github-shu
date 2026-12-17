import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 本地持久化薄封装：只存「用户态」的小数据（收藏 / 笔记 / 许愿支持 / 授权状态）。
/// 未初始化时（测试环境）静默跳过，业务代码不需要感知存储细节。
class LocalStore {
  LocalStore._();

  static SharedPreferences? _prefs;

  static void init(SharedPreferences prefs) {
    _prefs = prefs;
  }

  static bool get isReady => _prefs != null;

  static void writeJson(String key, Object? value) {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      prefs.setString(key, jsonEncode(value));
    } catch (_) {
      // 存储失败不影响主流程
    }
  }

  static Object? readJson(String key) {
    final prefs = _prefs;
    if (prefs == null) return null;
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }
}
