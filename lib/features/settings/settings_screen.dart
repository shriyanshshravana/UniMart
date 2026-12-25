import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../data/state/app_providers.dart';

/// Screen 34: Settings screen with Dark Mode toggle persisted locally.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionLabel('Appearance'),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: AppColors.accent(context),
                ),
                title: const Text('Dark Mode'),
                subtitle: const Text('Switch between light and dark themes'),
                value: isDark,
                activeThumbColor: AppColors.accent(context),
                onChanged: (v) =>
                    ref.read(themeModeProvider.notifier).setDark(v),
              ),
              const Divider(indent: 56),
              ListTile(
                leading: const Icon(Icons.language_rounded),
                title: const Text('Language'),
                subtitle: Text(settings.language),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  final picked = await showDialog<String>(
                    context: context,
                    builder: (ctx) => SimpleDialog(
                      title: const Text('Select Language'),
                      children: ['English', 'Hindi', 'Tamil']
                          .map(
                            (lang) => SimpleDialogOption(
                              onPressed: () => Navigator.pop(ctx, lang),
                              child: Text(lang),
                            ),
                          )
                          .toList(),
                    ),
                  );
                  if (picked != null) notifier.setLanguage(picked);
                },
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionLabel('Notifications'),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('Push Alerts'),
                value: settings.pushEnabled,
                activeThumbColor: AppColors.accent(context),
                onChanged: notifier.togglePush,
              ),
              const Divider(indent: 56),
              SwitchListTile(
                secondary: const Icon(Icons.local_offer_outlined),
                title: const Text('Campus Deal Alerts'),
                value: settings.dealsEnabled,
                activeThumbColor: AppColors.accent(context),
                onChanged: notifier.toggleDeals,
              ),
              const Divider(indent: 56),
              SwitchListTile(
                secondary: const Icon(Icons.chat_bubble_outline_rounded),
                title: const Text('Message Notifications'),
                value: settings.chatEnabled,
                activeThumbColor: AppColors.accent(context),
                onChanged: notifier.toggleChat,
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionLabel('Privacy'),
          _SettingsCard(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.phone_outlined),
                title: const Text('Show Phone Number'),
                subtitle: const Text('Visible on your seller profile'),
                value: settings.showPhone,
                activeThumbColor: AppColors.accent(context),
                onChanged: notifier.toggleShowPhone,
              ),
              const Divider(indent: 56),
              SwitchListTile(
                secondary: const Icon(Icons.circle_outlined),
                title: const Text('Show Online Status'),
                value: settings.showOnline,
                activeThumbColor: AppColors.accent(context),
                onChanged: notifier.toggleShowOnline,
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionLabel('Support & Info'),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text('Help & Support'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Demo Support: support@unimart-campus.edu'),
                    ),
                  );
                },
              ),
              const Divider(indent: 56),
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('About Application'),
                subtitle: const Text('UniMart v1.0.0 · Local UI Demo'),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'UniMart',
                    applicationVersion: '1.0.0',
                    children: [
                      Text(
                        'Your Campus Marketplace — Frontend-only Flutter Material 3 application using local sample data.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 22),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.45)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout (Demo)'),
            onPressed: () async {
              final ok = await ConfirmationDialog.show(
                context,
                title: 'Logout of Demo?',
                message:
                    'This returns to the splash screen. Your local sample changes remain available.',
                confirmLabel: 'Logout',
                isDestructive: true,
                icon: Icons.logout_rounded,
              );
              if (ok && context.mounted) {
                ref.read(authProvider.notifier).logout();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (route) => false,
                );
              }
            },
          ),
        ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
