import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection("Account"),
          _tile(Icons.lock_outline, "Change Password"),
          _tile(Icons.notifications_none, "Notifications"),
          const SizedBox(height: 20),
          _buildSection("System"),
          _tile(Icons.dark_mode_outlined, "Dark Mode", trailing: Switch(value: true, onChanged: (v){}, activeColor: AppTheme.primaryColor)),
          _tile(Icons.language, "Language", trailing: const Text("English", style: TextStyle(color: Colors.white54))),
          const SizedBox(height: 40),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withOpacity(0.1), foregroundColor: Colors.redAccent, minimumSize: const Size(double.infinity, 50)),
            onPressed: () {},
            child: const Text("Logout"),
          )
        ],
      ),
    );
  }

  Widget _buildSection(String title) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(title.toUpperCase(), style: const TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
  );

  Widget _tile(IconData icon, String title, {Widget? trailing}) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: AppTheme.surfaceColor, borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white24),
    ),
  );
}