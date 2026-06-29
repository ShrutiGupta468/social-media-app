import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/providers/theme_provider.dart';

class PrivacySettingsScreen extends ConsumerStatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  ConsumerState<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends ConsumerState<PrivacySettingsScreen> {
  bool _isPrivateAccount = false;
  bool _showActivityStatus = true;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).value;
    if (user != null) {
      _isPrivateAccount = user.isPrivate;
    }
  }

  void _onTogglePrivate(bool val) async {
    final user = ref.read(authControllerProvider).value;
    if (user != null) {
      setState(() => _isPrivateAccount = val);
      final updatedUser = user.copyWith(isPrivate: val);
      await ref.read(authControllerProvider.notifier).updateProfileDetails(updatedUser);
    }
  }

  void _onLogout() async {
    await ref.read(authControllerProvider.notifier).logout();
    if (mounted) {
      context.go('/onboarding');
    }
  }

  void _onDeleteAccount() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Account?', style: TextStyle(color: Colors.red)),
          content: const Text('This action is permanent and will remove all your posts, chats, and records. Are you sure you want to proceed?'),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                context.pop();
                await ref.read(authControllerProvider.notifier).deleteAccount();
                if (mounted) {
                  context.go('/onboarding');
                }
              },
              child: const Text('Delete Account', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Settings', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: AppStyles.paddingMD,
        children: [
          // Account Privacy header block
          _buildSectionHeader('Account Privacy'),
          
          SwitchListTile(
            title: const Text('Private Account'),
            subtitle: const Text('Only approved followers can see your posts, stories, and reels.'),
            value: _isPrivateAccount,
            onChanged: _onTogglePrivate,
          ),
          
          SwitchListTile(
            title: const Text('Show Activity Status'),
            subtitle: const Text('Allow accounts you follow to see when you were last active.'),
            value: _showActivityStatus,
            onChanged: (val) => setState(() => _showActivityStatus = val),
          ),
          
          const Divider(height: 32),

          // Theme & Appearance block
          _buildSectionHeader('Appearance'),
          
          SwitchListTile(
            title: const Text('Dark Theme Mode'),
            subtitle: const Text('Toggle between sleek dark and clean light themes.'),
            value: ref.watch(themeModeProvider) == ThemeMode.dark,
            onChanged: (val) {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          
          const Divider(height: 32),

          // Interactivity controls block
          _buildSectionHeader('Interactions'),
          
          _buildListTile(Icons.comment_outlined, 'Comments', 'Everyone can comment on your posts.'),
          _buildListTile(Icons.alternate_email_rounded, 'Mentions & Tags', 'Approved followers can tag you.'),
          _buildListTile(Icons.block_flipped, 'Blocked Accounts', 'No accounts currently blocked.'),
          _buildListTile(Icons.notifications_active_outlined, 'Restricted Accounts', 'Limit interaction from specific users.'),

          const Divider(height: 32),

          // Core account operations block
          _buildSectionHeader('Session Actions'),
          
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.blueAccent),
            title: const Text('Log Out', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            onTap: _onLogout,
          ),
          
          ListTile(
            leading: const Icon(Icons.delete_forever_rounded, color: Colors.red),
            title: const Text('Delete Account', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: _onDeleteAccount,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
      onTap: () {
        // Detailed setting sub-views mock
      },
    );
  }
}
