// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _workoutReminders = true;
  bool _darkMode = false;
  String _units = 'Metric (kg, cm)';
  bool _shareWorkouts = false;
  bool _publicProfile = true;

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.slate)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                    (route) => false,
              );
            },
            child: const Text('Log out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.slate,
        ),
      ),
    );
  }

  Widget _switchTile(
      IconData icon,
      String title,
      bool value,
      ValueChanged<bool> onChanged,
      ) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.slate),
      title: Text(title, style: const TextStyle(color: AppColors.dark)),
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                ? AppColors.dark
                : AppColors.slate,
          ),
          trackColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                ? AppColors.teal
                : AppColors.border,
          ),
          trackOutlineColor:
          WidgetStateProperty.all(Colors.transparent),
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.dark),
          title: const Text(
            'Settings',
            style: TextStyle(
                color: AppColors.dark, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: ListView(
          children: [
            _sectionTitle('NOTIFICATIONS'),
            _switchTile(
              Icons.notifications_outlined,
              'Push notifications',
              _notifications,
                  (v) => setState(() => _notifications = v),
            ),
            _switchTile(
              Icons.alarm,
              'Workout reminders',
              _workoutReminders,
                  (v) => setState(() => _workoutReminders = v),
            ),

            _sectionTitle('PREFERENCES'),
            _switchTile(
              Icons.dark_mode_outlined,
              'Dark mode',
              _darkMode,
                  (v) => setState(() => _darkMode = v),
            ),
            ListTile(
              leading: const Icon(Icons.straighten, color: AppColors.slate),
              title: const Text('Units',
                  style: TextStyle(color: AppColors.dark)),
              trailing: DropdownButton<String>(
                value: _units,
                underline: const SizedBox(),
                style: const TextStyle(color: AppColors.dark),
                items: const [
                  DropdownMenuItem(
                    value: 'Metric (kg, cm)',
                    child: Text('Metric (kg, cm)'),
                  ),
                  DropdownMenuItem(
                    value: 'Imperial (lb, ft)',
                    child: Text('Imperial (lb, ft)'),
                  ),
                ],
                onChanged: (v) => setState(() => _units = v!),
              ),
            ),

            _sectionTitle('PRIVACY'),
            _switchTile(
              Icons.share_outlined,
              'Share workout activity',
              _shareWorkouts,
                  (v) => setState(() => _shareWorkouts = v),
            ),
            _switchTile(
              Icons.visibility_outlined,
              'Public profile',
              _publicProfile,
                  (v) => setState(() => _publicProfile = v),
            ),

            _sectionTitle('ABOUT'),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined,
                  color: AppColors.slate),
              title: const Text('Privacy policy',
                  style: TextStyle(color: AppColors.dark)),
              trailing:
              const Icon(Icons.chevron_right, color: AppColors.slate),
              onTap: () {},
            ),
            const ListTile(
              leading: Icon(Icons.info_outline, color: AppColors.slate),
              title: Text('App version',
                  style: TextStyle(color: AppColors.dark)),
              trailing:
              Text('1.0.0', style: TextStyle(color: AppColors.slate)),
            ),

            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _confirmLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}