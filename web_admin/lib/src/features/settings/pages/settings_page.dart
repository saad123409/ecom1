/// Settings Page
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/admin_theme.dart';
import '../../auth/providers/auth_provider.dart';

/// Settings page for admin configuration
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminUser = ref.watch(adminUserProvider);

    return Scaffold(
      backgroundColor: AdminTheme.backgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your admin panel settings',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AdminTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 32),

            // Profile section
            _buildSection(
              context,
              title: 'Profile',
              icon: LucideIcons.user,
              children: [
                _buildSettingTile(
                  context,
                  title: 'Email',
                  subtitle: adminUser?.email ?? 'Not logged in',
                  trailing: const Icon(LucideIcons.mail, size: 20),
                ),
                _buildSettingTile(
                  context,
                  title: 'Role',
                  subtitle: _getRoleLabel(adminUser?.role),
                  trailing: const Icon(LucideIcons.shield, size: 20),
                ),
                _buildSettingTile(
                  context,
                  title: 'Change Password',
                  subtitle: 'Update your password',
                  trailing: const Icon(LucideIcons.chevronRight, size: 20),
                  onTap: () => _showChangePasswordDialog(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Notifications section
            _buildSection(
              context,
              title: 'Notifications',
              icon: LucideIcons.bell,
              children: [
                _buildSwitchTile(
                  context,
                  title: 'Low Stock Alerts',
                  subtitle: 'Get notified when products are running low',
                  value: true,
                  onChanged: (value) {
                    // TODO: Implement
                  },
                ),
                _buildSwitchTile(
                  context,
                  title: 'New Order Notifications',
                  subtitle: 'Receive alerts for new orders',
                  value: true,
                  onChanged: (value) {
                    // TODO: Implement
                  },
                ),
                _buildSwitchTile(
                  context,
                  title: 'Daily Summary',
                  subtitle: 'Receive daily sales summary via email',
                  value: false,
                  onChanged: (value) {
                    // TODO: Implement
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Store Settings section
            _buildSection(
              context,
              title: 'Store Settings',
              icon: LucideIcons.store,
              children: [
                _buildSettingTile(
                  context,
                  title: 'Low Stock Threshold',
                  subtitle: 'Alert when stock falls below this number',
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AdminTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('5 units'),
                  ),
                  onTap: () {
                    // TODO: Implement threshold setting
                  },
                ),
                _buildSettingTile(
                  context,
                  title: 'Currency',
                  subtitle: 'Store currency for display',
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AdminTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('INR (₹)'),
                  ),
                  onTap: () {
                    // TODO: Implement currency setting
                  },
                ),
                _buildSettingTile(
                  context,
                  title: 'Tax Rate',
                  subtitle: 'Default tax rate for orders',
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AdminTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('10%'),
                  ),
                  onTap: () {
                    // TODO: Implement tax setting
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Data Management section
            _buildSection(
              context,
              title: 'Data Management',
              icon: LucideIcons.database,
              children: [
                _buildSettingTile(
                  context,
                  title: 'Export All Products',
                  subtitle: 'Download products as CSV',
                  trailing: const Icon(LucideIcons.download, size: 20),
                  onTap: () {
                    // TODO: Implement export
                  },
                ),
                _buildSettingTile(
                  context,
                  title: 'Export All Orders',
                  subtitle: 'Download orders as CSV',
                  trailing: const Icon(LucideIcons.download, size: 20),
                  onTap: () {
                    // TODO: Implement export
                  },
                ),
                _buildSettingTile(
                  context,
                  title: 'Backup Data',
                  subtitle: 'Create a full backup of your store data',
                  trailing: const Icon(LucideIcons.hardDrive, size: 20),
                  onTap: () {
                    // TODO: Implement backup
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Danger Zone
            _buildSection(
              context,
              title: 'Account',
              icon: LucideIcons.alertTriangle,
              isDanger: true,
              children: [
                _buildSettingTile(
                  context,
                  title: 'Sign Out',
                  subtitle: 'Sign out of your admin account',
                  trailing: const Icon(LucideIcons.logOut, size: 20),
                  onTap: () => _showSignOutDialog(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 48),

            // Version info
            Center(
              child: Text(
                'Shopistr Admin v1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AdminTheme.textMuted,
                    ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
    bool isDanger = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AdminTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDanger
              ? AdminTheme.errorColor.withAlpha(50)
              : AdminTheme.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isDanger
                      ? AdminTheme.errorColor
                      : AdminTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDanger ? AdminTheme.errorColor : null,
                      ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  String _getRoleLabel(Map<String, bool>? role) {
    if (role == null) return 'Unknown';
    if (role['superAdmin'] == true) return 'Super Admin';
    if (role['admin'] == true) return 'Admin';
    return 'User';
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AdminTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, WidgetRef ref) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPasswordController,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newPasswordController,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmPasswordController,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              // TODO: Implement password change
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password change coming soon')),
              );
            },
            child: const Text('Update Password'),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(adminAuthProvider.notifier).signOut();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AdminTheme.errorColor,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
