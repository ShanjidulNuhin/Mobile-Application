// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../services/student_hub_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StudentHubStore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Preferences',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: store.isDarkMode,
            builder: (context, isDarkMode, _) {
              return SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark Mode'),
                subtitle: const Text('Change the appearance'),
                value: isDarkMode,
                onChanged: store.setDarkMode,
              );
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: store.notificationsEnabled,
            builder: (context, notificationsEnabled, _) {
              return SwitchListTile(
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text('Notifications'),
                subtitle: const Text('Enable or disable daily reminders'),
                value: notificationsEnabled,
                onChanged: store.setNotificationsEnabled,
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'About',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About StudentHub'),
            subtitle: const Text('App information'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'StudentHub',
                applicationVersion: '1.0.0',
                applicationLegalese: 'A student productivity app.',
              );
            },
          ),
        ],
      ),
    );
  }
}
