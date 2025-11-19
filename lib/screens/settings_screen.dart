import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:smarthomex3/providers/theme_provider.dart';
import 'package:smarthomex3/screens/login_screen.dart';
import 'package:smarthomex3/services/auth_service.dart';
import 'package:smarthomex3/services/firebase_services.dart';
import 'package:smarthomex3/utils/app_helpers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _enableNotifications = true;
  final TextEditingController _electricityRateController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserSettings();
  }

  @override
  void dispose() {
    _electricityRateController.dispose();
    super.dispose();
  }

  /// Loads the current user's settings from Firestore.
  Future<void> _loadUserSettings() async {
    final user = auth.currentUser;
    if (user != null) {
      final doc = await firestore.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          _enableNotifications = doc.data()!['enableNotifications'] ?? true;
          _electricityRateController.text =
              (doc.data()!['electricityRate'] as num? ?? 0.15)
                  .toStringAsFixed(2);
        });
      }
    }
  }

  /// Saves a single user setting to Firestore immediately.
  Future<void> _updateUserSetting(String key, dynamic value) async {
    final user = auth.currentUser;
    if (user != null) {
      try {
        await firestore.collection('users').doc(user.uid).set(
          {key: value},
          SetOptions(merge: true),
        );
      } catch (e) {
        print('Error saving setting: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save setting: $e')),
          );
        }
      }
    }
  }

  /// Opens the Google Account password change page.
  Future<void> _changePassword() async {
    final Uri url = Uri.parse('https://myaccount.google.com/signinoptions/password');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open password change page.')),
        );
      }
    }
  }

  /// Handles notification permission requests.
  Future<void> _handleNotificationToggle(bool value) async {
    setState(() {
      _enableNotifications = value;
    });

    if (value) {
      // Request notification permission when toggled on
      PermissionStatus status = await Permission.notification.request();
      if (status.isDenied || status.isPermanentlyDenied) {
        setState(() {
          _enableNotifications = false;
        });
        // Optionally, show a dialog to open app settings
        openAppSettings();
      }
    }
    _updateUserSetting('enableNotifications', _enableNotifications);
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            _buildSectionHeader('Profile'),
            Card(
              child: Column(
                children: [
                  _buildSettingsTile(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    subtitle: user?.email ?? 'Not signed in',
                  ),
                  _buildSettingsTile(
                    icon: Icons.lock_outline,
                    title: 'Change Password',
                    onTap: _changePassword,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Preferences Section
            _buildSectionHeader('Preferences'),
            Card(
              child: Column(
                children: [
                  _buildSettingsTile(
                    icon: Icons.notifications_outlined,
                    title: 'Enable Notifications',
                    trailing: Switch(
                      value: _enableNotifications,
                      onChanged: _handleNotificationToggle,
                      activeColor: Theme.of(context).primaryColor,
                    ),
                  ),
                  _buildSettingsTile(
                    icon: Icons.palette_outlined,
                    title: 'App Theme',
                    subtitle: themeProvider.themeMode.name[0].toUpperCase() + themeProvider.themeMode.name.substring(1),
                    onTap: () => _showThemeDialog(themeProvider),
                  ),
                  _buildSettingsTile(
                    icon: Icons.monetization_on_outlined,
                    title: 'Electricity Rate (per kWh)',
                    subtitle: "Updates when connected to sensors",
                    trailing: SizedBox(
                      width: 80,
                      child: TextFormField(
                        controller: _electricityRateController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          prefixText: '\$',
                        ),
                        onEditingComplete: () {
                          _updateUserSetting('electricityRate', double.tryParse(_electricityRateController.text) ?? 0.15);
                          FocusScope.of(context).unfocus(); // Dismiss keyboard
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // About Section
            _buildSectionHeader('About'),
            Card(
              child: Column(
                children: [
                  _buildSettingsTile(
                    icon: Icons.description_outlined,
                    title: 'Terms of Service',
                    onTap: () => _showTermsOfService(context),
                  ),
                  _buildSettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    onTap: () => _showPrivacyPolicy(context),
                  ),
                  _buildSettingsTile(
                    icon: Icons.info_outline,
                    title: 'App Version',
                    subtitle: '1.0.0',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Account Management Section
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await signOut();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      createRoute(const LoginScreen()),
                          (Route<dynamic> route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _showAccountDeletionConfirmation(context);
                },
                icon: const Icon(Icons.person_remove),
                label: const Text('Delete Account'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper to build a section header.
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  /// Helper to build a consistent list tile for settings.
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).iconTheme.color),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: subtitle != null
          ? Text(subtitle, style: Theme.of(context).textTheme.bodySmall)
          : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null),
      onTap: onTap,
    );
  }

  /// Shows a dialog to select the app theme.
  void _showThemeDialog(ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Choose Theme'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<ThemeMode>(
                title: const Text('Light'),
                value: ThemeMode.light,
                groupValue: themeProvider.themeMode,
                onChanged: (value) {
                  if (value != null) themeProvider.setTheme(value);
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Dark'),
                value: ThemeMode.dark,
                groupValue: themeProvider.themeMode,
                onChanged: (value) {
                  if (value != null) themeProvider.setTheme(value);
                  Navigator.of(context).pop();
                },
              ),
              RadioListTile<ThemeMode>(
                title: const Text('System Default'),
                value: ThemeMode.system,
                groupValue: themeProvider.themeMode,
                onChanged: (value) {
                  if (value != null) themeProvider.setTheme(value);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows the Terms of Service in a dialog.
  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Terms of Service'),
          content: const SingleChildScrollView(
            child: Text(
                'Welcome to SmartHomeX.\n\nBy using this application, you agree to these terms. '
                    'The SmartHomeX application, including all its features, branding, and code, '
                    'is the exclusive property of the SmartHomeX development team. '
                    'All rights reserved.\n\nReproduction, redistribution, or modification of this '
                    'application, in whole or in part, is strictly prohibited without prior written permission. '
                    'We are not liable for any damages or malfunctions that may occur from the use of this app.'
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Close'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  /// Shows the Privacy Policy in a dialog.
  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Privacy Policy'),
          content: const SingleChildScrollView(
            child: Text(
                'Your privacy is important to us.\n\nSmartHomeX collects minimal data necessary for '
                    'functionality, such as your email for authentication and device states for control. '
                    'This data is securely stored and is not shared with third parties.\n\nWe may collect '
                    'anonymous usage data to improve the application experience. By using SmartHomeX, you '
                    'consent to this data collection.'
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Close'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  /// Shows a confirmation dialog before deleting the user's account.
  void _showAccountDeletionConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Account',
              style: Theme.of(context).textTheme.titleLarge),
          content: Text(
              'Are you sure you want to delete your account? This action is irreversible and will remove all your data.',
              style: Theme.of(context).textTheme.bodyMedium),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel',
                  style: Theme.of(context).textTheme.labelLarge),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                try {
                  final user = auth.currentUser;
                  if (user != null) {
                    await user.delete();
                    await firestore.collection('users').doc(user.uid).delete();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Account deleted successfully.')),
                      );
                      Navigator.of(context).pushAndRemoveUntil(
                        createRoute(const LoginScreen()),
                            (Route<dynamic> route) => false,
                      );
                    }
                  }
                } catch (e) {
                  print('Error deleting account: $e');
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Failed to delete account: $e. Please re-authenticate and try again.')),
                    );
                  }
                }
              },
              child: Text('Delete',
                  style: Theme.of(context).textTheme.labelLarge),
            ),
          ],
        );
      },
    );
  }
}
