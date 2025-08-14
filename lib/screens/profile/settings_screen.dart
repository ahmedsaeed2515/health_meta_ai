import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          tr('Settings'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        iconTheme:
            IconThemeData(color: Theme.of(context).colorScheme.onSurface),
      ),
      body: Consumer<SettingsProvider>(
        builder: (BuildContext context, SettingsProvider vm, _) {
          return ListView(
            children: <Widget>[
              ListTile(
                title: Text(tr('Theme')),
                subtitle: Text(vm.themeMode.name),
                trailing: DropdownButton<ThemeMode>(
                  value: vm.themeMode,
                  items: <DropdownMenuItem<ThemeMode>>[
                    DropdownMenuItem(
                        value: ThemeMode.system, child: Text(tr('system'))),
                    DropdownMenuItem(
                        value: ThemeMode.light, child: Text(tr('theme_light'))),
                    DropdownMenuItem(
                        value: ThemeMode.dark, child: Text(tr('theme_dark'))),
                  ],
                  onChanged: (ThemeMode? m) {
                    if (m != null) vm.setThemeMode(m);
                  },
                ),
              ),
              const Divider(height: 0),
              ListTile(
                title: Text(tr('Language')),
                subtitle: Text(context.locale.languageCode),
                trailing: DropdownButton<String>(
                  value: context.locale.languageCode,
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'ar', child: Text('العربية')),
                  ],
                  onChanged: (String? code) async {
                    if (code == null) return;
                    await context.setLocale(Locale(code));
                    // Keep provider in sync
                    // ignore: use_build_context_synchronously
                    context.read<SettingsProvider>().setLanguageCode(code);
                  },
                ),
              ),
              const Divider(height: 0),
              ListTile(
                title: Text(tr('About')),
                subtitle: Text(tr('about_author')),
              ),
              ListTile(
                title: Text(tr('Privacy')),
                onTap: () {},
              ),
              ListTile(
                title: Text(tr('Terms')),
                onTap: () {},
              ),
            ],
          );
        },
      ),
    );
  }
}
