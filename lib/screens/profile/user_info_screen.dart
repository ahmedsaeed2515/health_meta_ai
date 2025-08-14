import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:health_meta/models/user/user_profile.dart';
import 'package:health_meta/screens/health/reminder_bloc_consumer_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:health_meta/providers/user/profile_provider.dart';
import 'package:health_meta/services/auth/user_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:health_meta/providers/settings_provider.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  // final _formKey = GlobalKey<FormState>();
  String? age, height, weight, gender, phone, displayName;
  File? _avatarFile;

  @override
  Widget build(BuildContext context) {
    final String userId = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    return ChangeNotifierProvider(
      create: (_) => ProfileProvider(UserService())..loadInitial(),
      builder: (BuildContext context, _) {
        final ProfileProvider profileProv = context.watch<ProfileProvider>();
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
            elevation: 0,
            title: Text(tr('profile'),
                style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            centerTitle: true,
            actions: <Widget>[
              IconButton(
                icon: Icon(Icons.notifications,
                    color: Theme.of(context).colorScheme.primary),
                tooltip: tr('Reminders'),
                onPressed: () {
                  final String userId =
                      FirebaseAuth.instance.currentUser?.uid ?? 'guest';
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ReminderBlocConsumerScreen(userId: userId),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(Icons.logout,
                    color: Theme.of(context).colorScheme.error),
                onPressed: () {
                  // TODO: FirebaseAuth.instance.signOut();
                  Navigator.of(context).pushReplacementNamed('/auth');
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: <Widget>[
                  // صورة البروفايل + الاسم + البريد
                  GestureDetector(
                    onTap: () async {
                      final ImagePicker picker = ImagePicker();
                      final XFile? picked = await picker.pickImage(
                          source: ImageSource.gallery, maxWidth: 512);
                      if (picked == null) return;
                      setState(() => _avatarFile = File(picked.path));
                      await context
                          .read<ProfileProvider>()
                          .uploadAvatar(_avatarFile!);
                    },
                    child: CircleAvatar(
                      radius: 48,
                      backgroundImage: profileProv.profile?.photoUrl != null
                          ? NetworkImage(profileProv.profile!.photoUrl!)
                          : null,
                      child: profileProv.profile?.photoUrl == null
                          ? Icon(Icons.person,
                              size: 48,
                              color: Theme.of(context).colorScheme.primary)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(profileProv.profile?.displayName ?? 'Guest',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 22,
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold)),
                  Text(profileProv.profile?.email ?? '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 16,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.7))),
                  const SizedBox(height: 18),
                  // بيانات شخصية
                  Card(
                    color:
                        Theme.of(context).colorScheme.surface.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: <Widget>[
                          ListTile(
                              leading: Icon(Icons.person,
                                  color: Theme.of(context).colorScheme.primary),
                              title: Text(
                                  profileProv.profile?.displayName ?? '-',
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface))),
                          ListTile(
                              leading: Icon(Icons.cake,
                                  color: Theme.of(context).colorScheme.primary),
                              title: Text(
                                  '${tr('Age')}: ${profileProv.profile?.age ?? '-'}',
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface))),
                          ListTile(
                              leading: Icon(Icons.height,
                                  color: Theme.of(context).colorScheme.primary),
                              title: Text(
                                  '${tr('Height (cm)')}: ${profileProv.profile?.height ?? '-'}',
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface))),
                          ListTile(
                              leading: Icon(Icons.monitor_weight,
                                  color: Theme.of(context).colorScheme.primary),
                              title: Text(
                                  '${tr('Weight (kg)')}: ${profileProv.profile?.weight ?? '-'}',
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface))),
                          ListTile(
                              leading: Icon(Icons.male,
                                  color: Theme.of(context).colorScheme.primary),
                              title: Text(
                                  '${tr('Gender')}: ${profileProv.profile?.gender ?? '-'}',
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface))),
                          ListTile(
                              leading: Icon(Icons.location_on,
                                  color: Theme.of(context).colorScheme.primary),
                              title: Text('Egypt',
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // أزرار التحكم
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: <Widget>[
                      ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: Text(tr('Edit Profile')),
                        onPressed: () async {
                          final GlobalKey<FormState> formKey =
                              GlobalKey<FormState>();
                          final UserProfile? p = profileProv.profile;
                          displayName = p?.displayName;
                          phone = p?.phone;
                          age = p?.age;
                          height = p?.height;
                          weight = p?.weight;
                          gender = p?.gender;
                          await showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(tr('Edit Profile')),
                              content: Form(
                                key: formKey,
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      TextFormField(
                                        initialValue: displayName,
                                        decoration: InputDecoration(
                                            labelText: tr('Name')),
                                        onSaved: (String? v) => displayName = v,
                                      ),
                                      TextFormField(
                                        initialValue: phone,
                                        decoration: InputDecoration(
                                            labelText: tr('Phone')),
                                        onSaved: (String? v) => phone = v,
                                      ),
                                      TextFormField(
                                        initialValue: age,
                                        decoration: InputDecoration(
                                            labelText: tr('Age')),
                                        onSaved: (String? v) => age = v,
                                      ),
                                      TextFormField(
                                        initialValue: height,
                                        decoration: InputDecoration(
                                            labelText: tr('Height')),
                                        onSaved: (String? v) => height = v,
                                      ),
                                      TextFormField(
                                        initialValue: weight,
                                        decoration: InputDecoration(
                                            labelText: tr('Weight')),
                                        onSaved: (String? v) => weight = v,
                                      ),
                                      TextFormField(
                                        initialValue: gender,
                                        decoration: InputDecoration(
                                            labelText: tr('Gender')),
                                        onSaved: (String? v) => gender = v,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              actions: <Widget>[
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(tr('Cancel')),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    formKey.currentState?.save();
                                    context.read<ProfileProvider>().edit(
                                          displayName: displayName,
                                          phone: phone,
                                          age: age,
                                          height: height,
                                          weight: weight,
                                          gender: gender,
                                        );
                                    await context
                                        .read<ProfileProvider>()
                                        .save();
                                    if (context.mounted) Navigator.pop(context);
                                  },
                                  child: Text(tr('Save')),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.language),
                        label: Text(tr('Change Language')),
                        onPressed: () async {
                          final currentLocale = context.locale;
                          final newLocale = currentLocale.languageCode == 'ar'
                              ? const Locale('en')
                              : const Locale('ar');
                          await context.setLocale(newLocale);
                          // حفظ اللغة في SettingsProvider أيضًا
                          await context
                              .read<SettingsProvider>()
                              .setLanguageCode(newLocale.languageCode);
                        },
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.notifications),
                        label: Text(tr('Notification Settings')),
                        onPressed: () {},
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.lock),
                        label: Text(tr('Privacy & Security')),
                        onPressed: () {},
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.medical_services),
                        label: Text(tr('Health Records')),
                        onPressed: () {},
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.calendar_today),
                        label: Text(tr('Appointments')),
                        onPressed: () {},
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.medication),
                        label: Text(tr('My Medicines')),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // إحصائيات بسيطة
                  Card(
                    color:
                        Theme.of(context).colorScheme.surface.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: <Widget>[
                          Column(children: <Widget>[
                            Text('Steps',
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.primary)),
                            Text('3,200',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface))
                          ]),
                          Column(children: <Widget>[
                            Text('BMI',
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.primary)),
                            Text('22.5',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface))
                          ]),
                          Column(children: <Widget>[
                            Text('Last Check',
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.primary)),
                            Text('2025-08-10',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface))
                          ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
