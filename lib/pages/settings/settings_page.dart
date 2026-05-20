import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _showLunar = true;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('显示农历'),
            subtitle: const Text('在日历格子中显示农历日期'),
            value: _showLunar,
            onChanged: (value) {
              setState(() => _showLunar = value);
            },
          ),
          ListTile(
            title: const Text('主题模式'),
            subtitle: Text(_themeModeLabel),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => SimpleDialog(
                  title: const Text('选择主题'),
                  children: [
                    SimpleDialogOption(
                      onPressed: () {
                        setState(() => _themeMode = ThemeMode.system);
                        Navigator.pop(context);
                      },
                      child: const Text('跟随系统'),
                    ),
                    SimpleDialogOption(
                      onPressed: () {
                        setState(() => _themeMode = ThemeMode.light);
                        Navigator.pop(context);
                      },
                      child: const Text('浅色模式'),
                    ),
                    SimpleDialogOption(
                      onPressed: () {
                        setState(() => _themeMode = ThemeMode.dark);
                        Navigator.pop(context);
                      },
                      child: const Text('深色模式'),
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(),
          const AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: '日历工具',
            applicationVersion: '1.0.0',
          ),
        ],
      ),
    );
  }

  String get _themeModeLabel {
    switch (_themeMode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }
}
