import 'package:flutter/material.dart';

import '../state/scopes.dart';
import '../state/settings_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          const SizedBox(height: 16),
          const Text('Sort books by'),
          const SizedBox(height: 8),
          SegmentedButton<SortOrder>(
            segments: const [
              ButtonSegment(value: SortOrder.title, label: Text('Title')),
              ButtonSegment(value: SortOrder.year, label: Text('Year')),
            ],
            selected: {settings.sortOrder},
            onSelectionChanged: (s) => settings.setSortOrder(s.first),
          ),
        ],
      ),
    );
  }
}
