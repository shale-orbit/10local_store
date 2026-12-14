import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'theme_controller.dart';

void main() {
  runApp(const LocalStoreApp());
}

class LocalStoreApp extends StatefulWidget {
  const LocalStoreApp({super.key});

  @override
  State<LocalStoreApp> createState() => _LocalStoreAppState();
}

class _LocalStoreAppState extends State<LocalStoreApp> {
  final ThemeController _theme = ThemeController();

  @override
  void initState() {
    super.initState();
    // 异步读盘：读完 notifyListeners，界面再按真实主题重建。
    _theme.load();
  }

  @override
  void dispose() {
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _theme,
      builder: (context, _) {
        return MaterialApp(
          title: 'local_store',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.dark,
          ),
          themeMode: _theme.mode,
          home: _theme.loaded ? HomePage(theme: _theme) : const _BootSplash(),
        );
      },
    );
  }
}

/// 主题尚未读回时的占位页，避免先按默认值渲染再跳变。
class _BootSplash extends StatelessWidget {
  const _BootSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
