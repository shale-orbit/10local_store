import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 主题（深色/浅色）的持久化状态。
///
/// 关键点：SharedPreferences.getInstance() 是异步的，
/// 读盘必须在 [load] 中 await 完成，UI 只在 [loaded] 为 true 之后渲染，
/// 否则在 build 里同步取值只会拿到 null 再被默认值兜底。
class ThemeController extends ChangeNotifier {
  ThemeController({this.storageKey = 'darkMode'});

  /// 键值存储中使用的键名。
  final String storageKey;

  SharedPreferences? _sp;
  ThemeMode _mode = ThemeMode.light;
  bool _loaded = false;

  ThemeMode get mode => _mode;
  bool get loaded => _loaded;
  bool get isDark => _mode == ThemeMode.dark;

  /// 从本地键值存储恢复主题；首次启动没有记录时兜底为浅色。
  Future<void> load() async {
    _sp = await SharedPreferences.getInstance();
    final dark = _sp?.getBool(storageKey) ?? false;
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
    _loaded = true;
    notifyListeners();
  }

  /// 切换主题：先更新内存状态刷新界面，再异步落盘。
  Future<void> setDark(bool dark) async {
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _sp?.setBool(storageKey, dark);
  }
}
