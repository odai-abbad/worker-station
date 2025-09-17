import 'package:flutter/material.dart';

class WorkerSettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<WorkerSettingsPage> {
  bool isDarkMode = false;
  bool notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Settings"),
        backgroundColor: Colors.blue,
      ),
      body: ListView(
        children: [
          Divider(),
          SwitchListTile(
            title: Text("Enable Notifications"),
            secondary: Icon(Icons.notifications),
            value: notificationsEnabled,
            onChanged: (bool value) {
              setState(() {
                notificationsEnabled = value;
              });
              // Handle notification preference logic
            },
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.privacy_tip),
            title: Text("Privacy Policy"),
            onTap: () {
              // Navigate to privacy policy or show dialog
            },
          ),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text("App Info"),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Worker Station',
                applicationVersion: '1.0.0',
                applicationIcon: Icon(Icons.build),
                children: [
                  Text("This app helps you find and connect with service workers easily.")
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
