import 'dart:io';
import 'package:flutter/foundation.dart';

import '../../models/user/user_profile.dart';
import '../../services/auth/user_service.dart';

class ProfileProvider extends ChangeNotifier {
  final UserService _service;
  ProfileProvider(this._service);

  UserProfile? profile;
  bool isLoading = false;
  bool isSaving = false;

  Future<void> loadInitial() async {
    isLoading = true;
    notifyListeners();
    try {
      profile = await _service.fetchProfile();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void edit({
    String? displayName,
    String? phone,
    String? photoUrl,
    String? age,
    String? height,
    String? weight,
    String? gender,
  }) {
    if (profile == null) return;
    profile = profile!.copyWith(
      displayName: displayName,
      phone: phone,
      photoUrl: photoUrl,
      age: age,
      height: height,
      weight: weight,
      gender: gender,
    );
    notifyListeners();
  }

  Future<void> uploadAvatar(File file) async {
    isSaving = true;
    notifyListeners();
    try {
      final String url = await _service.uploadAvatar(file);
      edit(photoUrl: url);
      if (profile != null) {
        await _service.updateProfile(profile!);
      }
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> save() async {
    if (profile == null) return;
    isSaving = true;
    notifyListeners();
    try {
      await _service.updateProfile(profile!);
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
