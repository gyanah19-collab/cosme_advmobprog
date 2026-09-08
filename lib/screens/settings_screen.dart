import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/theme_provider.dart';
import '../services/user_service.dart';
import '../widgets/custom_dialogs.dart';
import 'splash_screen.dart';

class SettingsScreen extends StatelessWidget {
  final User user;
  const SettingsScreen({super.key, required this.user});

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showSignOutDialog(context);
    if (confirmed != true || !context.mounted) return;
    await UserService().clearSession();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SplashScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(backgroundImage: user.image.isNotEmpty ? NetworkImage(user.image) : null, child: user.image.isEmpty ? const Icon(Icons.person) : null),
              title: Text(user.fullName),
              subtitle: Text('@${user.username}\n${user.email}'),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Consumer<ThemeProvider>(
              builder: (_, theme, __) => SwitchListTile(
                secondary: Icon(theme.isDark ? Icons.dark_mode : Icons.light_mode),
                title: const Text('Dark Mode'),
                subtitle: const Text('Save your theme preference locally'),
                value: theme.isDark,
                onChanged: theme.setDarkMode,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(child: ListTile(leading: const Icon(Icons.info_outline), title: const Text('Account ID'), subtitle: Text('${user.id}'))),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: () => _signOut(context), icon: const Icon(Icons.logout), label: const Text('Sign Out')),
        ],
      );
}
