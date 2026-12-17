import 'package:flutter/material.dart';

import 'settings_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            child: Text('Book Manager', style: TextStyle(fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text('Books'),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              final navigator = Navigator.of(context);
              navigator.pop(); // close the drawer
              navigator.push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
