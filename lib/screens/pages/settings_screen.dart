import 'package:flutter/material.dart';
import 'package:nav_bars/l10n/app_localizations.dart';
import 'package:nav_bars/main.dart';
import 'package:nav_bars/services/supabase_service.dart';
import 'package:nav_bars/widgets/change_password_dialog.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen({super.key});

  final _supabase = SupabaseService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      children: [
        _buildSection(
          context,
          l10n.account,
          [
            ListTile(
              leading: const Icon(Icons.security),
              title: Text(l10n.passwordAndSecurity),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => const ChangePasswordDialog(),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_none),
              title: Text(l10n.notifications),
              subtitle: Text(l10n.comingSoon),
              enabled: false,
            ),
          ],
        ),
        _buildSection(
          context,
          l10n.application,
          [
            ListTile(
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(l10n.darkTheme),
              trailing: Switch(
                value: Theme.of(context).brightness == Brightness.dark,
                onChanged: (val) {
                  MainApp.setThemeMode(
                    context,
                    val ? ThemeMode.dark : ThemeMode.light,
                  );
                },
              ),
            ),
            ExpansionTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.language),
              subtitle: Text(l10n.languageName),
              children: [
                ListTile(
                  title: const Text('Polski'),
                  trailing: Localizations.localeOf(context).languageCode == 'pl'
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    MainApp.setLocale(context, const Locale('pl'));
                  },
                ),
                ListTile(
                  title: const Text('English'),
                  trailing: Localizations.localeOf(context).languageCode == 'en'
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    MainApp.setLocale(context, const Locale('en'));
                  },
                ),
              ],
            ),
          ],
        ),
        _buildSection(
          context,
          l10n.accountSettings,
          [
            _buildSettingTile(
              context,
              l10n.logout,
              Icons.logout,
              onTap: () async {
                await _supabase.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              },
              isDestructive: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        ...children,
        const Divider(height: 32),
      ],
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    IconData icon, {
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Theme.of(context).colorScheme.error : null;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: isDestructive ? FontWeight.bold : null),
      ),
      onTap: onTap,
    );
  }
}
