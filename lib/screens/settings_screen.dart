import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ListTile(title: Text('Theme Mode')),
          ListTile(
            title: const Text('System'),
            trailing: state.themeMode == ThemeMode.system ? const Icon(Icons.check) : null,
            onTap: () => context.read<AppState>().setThemeMode(ThemeMode.system),
          ),
          ListTile(
            title: const Text('Light'),
            trailing: state.themeMode == ThemeMode.light ? const Icon(Icons.check) : null,
            onTap: () => context.read<AppState>().setThemeMode(ThemeMode.light),
          ),
          ListTile(
            title: const Text('Dark'),
            trailing: state.themeMode == ThemeMode.dark ? const Icon(Icons.check) : null,
            onTap: () => context.read<AppState>().setThemeMode(ThemeMode.dark),
          ),
          const Divider(),
          const ListTile(title: Text('Primary Color Theme')),
          ListTile(
            title: const Text('Teal Professional'),
            trailing: state.paletteIndex == 0 ? const Icon(Icons.check) : null,
            onTap: () => context.read<AppState>().setPaletteIndex(0),
          ),
          ListTile(
            title: const Text('Indigo Clinical'),
            trailing: state.paletteIndex == 1 ? const Icon(Icons.check) : null,
            onTap: () => context.read<AppState>().setPaletteIndex(1),
          ),
          ListTile(
            title: const Text('Orange Vitality'),
            trailing: state.paletteIndex == 2 ? const Icon(Icons.check) : null,
            onTap: () => context.read<AppState>().setPaletteIndex(2),
          ),
        ],
      ),
    );
  }
}
