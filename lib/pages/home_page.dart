import 'package:flutter/material.dart';

import '../theme_controller.dart';
import 'settings_page.dart';

/// 首页：本课案例的功能入口。
/// 步骤一只有「设置（主题记忆）」，步骤二起会接入「备忘录」。
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.theme});

  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('local_store')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('设置'),
            subtitle: const Text('主题记忆：切换深浅色，重启后保持'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsPage(theme: theme),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
