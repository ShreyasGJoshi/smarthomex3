import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:smarthomex3/screens/activity_log_screen.dart';
import 'package:smarthomex3/screens/login_screen.dart';
import 'package:smarthomex3/screens/settings_screen.dart';
import 'package:smarthomex3/services/auth_service.dart';
import 'package:smarthomex3/services/firebase_services.dart';
import 'package:smarthomex3/utils/app_helpers.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final user = auth.currentUser;

  @override
  void initState() {
    super.initState();
    // Pre-fill the text field with the user's current display name
    _nameController.text = user?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Updates the user's profile information in Firebase.
  Future<void> _updateUserProfile() async {
    if (user != null && _nameController.text.isNotEmpty) {
      try {
        // Update display name in Firebase Auth
        await user!.updateDisplayName(_nameController.text);
        // Update name in Firestore user document
        await firestore.collection('users').doc(user!.uid).set(
          {'displayName': _nameController.text},
          SetOptions(merge: true),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully!')),
          );
          // Refresh the user object to get the latest data
          await user!.reload();
          setState(() {}); // Rebuild the widget to show the new name
        }
      } catch (e) {
        print('Error updating profile: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update profile: $e')),
          );
        }
      }
    }
  }

  /// Fetches the total number of devices for the current user.
  Future<int> _getDeviceCount() async {
    if (user == null) return 0;
    // **FIXED**: Filter devices by the current user's ID
    final snapshot = await firestore
        .collection('devices')
        .where('userId', isEqualTo: user!.uid)
        .get();
    return snapshot.docs.length;
  }

  /// Fetches the total number of scenes for the current user.
  Future<int> _getSceneCount() async {
    if (user == null) return 0;
    // **FIXED**: Filter scenes by the current user's ID
    final snapshot = await firestore
        .collection('scenes')
        .where('userId', isEqualTo: user!.uid)
        .get();
    return snapshot.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    // Format the creation date
    final String memberSince = user?.metadata.creationTime != null
        ? DateFormat('MMMM d, yyyy').format(user!.metadata.creationTime!)
        : 'N/A';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Picture Avatar
            CircleAvatar(
              radius: 60,
              backgroundColor: Theme.of(context).cardColor,
              backgroundImage:
              user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
              child: user?.photoURL == null
                  ? Icon(
                Icons.person,
                size: 60,
                color: Theme.of(context).primaryColor,
              )
                  : null,
            ),
            const SizedBox(height: 16),

            // User's Display Name
            Text(
              user?.displayName ?? 'No Name',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),

            // User's Email
            Text(
              user?.email ?? 'No email available',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 32),

            // Activity Stats Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn('Devices', _getDeviceCount()),
                    _buildStatColumn('Scenes', _getSceneCount()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // User Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoRow(
                      icon: Icons.calendar_today_outlined,
                      title: 'Member Since',
                      value: memberSince,
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      icon: Icons.vpn_key_outlined,
                      title: 'User ID',
                      value: user?.uid ?? 'N/A',
                      isValueSelectable: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Text field to update user's name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Update Display Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 24),

            // Save Changes Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _updateUserProfile,
                child: const Text('Save Changes'),
              ),
            ),
            const SizedBox(height: 24),

            // Quick Links Section
            _buildSectionHeader('Quick Links'),
            Card(
              child: Column(
                children: [
                  _buildSettingsTile(
                    icon: Icons.settings_outlined,
                    title: 'App Settings',
                    onTap: () => Navigator.push(context, createRoute(const SettingsScreen())),
                  ),
                  _buildSettingsTile(
                    icon: Icons.history_outlined,
                    title: 'View Activity Log',
                    onTap: () => Navigator.push(context, createRoute(const ActivityLogScreen())),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Prominent Logout Button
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
          ],
        ),
      ),
    );
  }

  /// Helper widget to build a stat column for the activity card.
  Widget _buildStatColumn(String title, Future<int> futureCount) {
    return Column(
      children: [
        FutureBuilder<int>(
          future: futureCount,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            }
            return Text(
              snapshot.data?.toString() ?? '0',
              style: Theme.of(context).textTheme.headlineSmall,
            );
          },
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  /// Helper widget to build a section header.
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

  /// Helper widget to build a consistent list tile for settings.
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).iconTheme.color),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      trailing: onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
      onTap: onTap,
    );
  }

  /// Helper widget to build a consistent row for user information.
  Widget _buildInfoRow({required IconData icon, required String title, required String value, bool isValueSelectable = false}) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor, size: 20),
        const SizedBox(width: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const Spacer(),
        Expanded(
          child: isValueSelectable
              ? SelectableText(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          )
              : Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
