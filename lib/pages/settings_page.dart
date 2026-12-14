import 'package:flutter/material.dart';

import '../theme_controller.dart';

/// 设置页：深浅色主题开关。
/// 选择写入 shared_preferences，下次启动时由 MaterialApp 读取后应用。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.theme});

  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('深色模式'),
            subtitle: const Text('选择会写入 shared_preferences'),
            value: theme.isDark,
            onChanged: (value) => theme.setDark(value),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '存储键：darkMode（bool）\n关闭应用重新打开，主题仍保持上次的选择。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
