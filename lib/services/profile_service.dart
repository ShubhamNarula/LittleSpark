import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/models/child_profile_model.dart';
import 'progress_service.dart';

enum AgeGroup {
  age2_3, // 2-3
  age3_4, // 3-4
  age4_5, // 4-5
  age5_6, // 5-6
  age6_8, // 6-8
}

class ProfileService extends GetxService {
  static ProfileService get to => Get.find();

  late Box _profilesBox;
  final RxList<ChildProfile> _profiles = <ChildProfile>[].obs;
  final Rx<ChildProfile?> _activeProfile = Rx<ChildProfile?>(null);

  List<ChildProfile> get profiles => _profiles;
  ChildProfile? get activeProfile => _activeProfile.value;
  bool get hasProfiles => _profiles.isNotEmpty;

  AgeGroup get currentAgeGroup {
    final age = _activeProfile.value?.age ?? 4;
    if (age <= 3) return AgeGroup.age2_3;
    if (age == 4) return AgeGroup.age3_4;
    if (age == 5) return AgeGroup.age4_5;
    if (age == 6) return AgeGroup.age5_6;
    return AgeGroup.age6_8;
  }

  Future<ProfileService> init() async {
    _profilesBox = Hive.box('profiles');

    // Load profiles
    final rawProfiles = _profilesBox.get('child_profiles', defaultValue: <dynamic>[]);
    if (rawProfiles is List) {
      _profiles.value = rawProfiles.map((item) {
        if (item is Map) {
          return ChildProfile.fromJson(item);
        }
        return null;
      }).whereType<ChildProfile>().toList();
    }

    // Determine active profile
    final activeId = _profilesBox.get('active_profile_id', defaultValue: null) as String?;
    if (activeId != null && _profiles.any((p) => p.id == activeId)) {
      _activeProfile.value = _profiles.firstWhere((p) => p.id == activeId);
    } else if (_profiles.isNotEmpty) {
      _activeProfile.value = _profiles.first;
      await _profilesBox.put('active_profile_id', _activeProfile.value!.id);
    }

    return this;
  }

  Future<ChildProfile> createProfile({
    required String name,
    required int age,
    String avatar = '🧑‍🚀',
    String companion = '🦁',
    String themeId = 'default',
  }) async {
    final newId = 'profile_${DateTime.now().millisecondsSinceEpoch}';
    final profile = ChildProfile(
      id: newId,
      name: name.trim().isEmpty ? 'Sparky' : name.trim(),
      age: age.clamp(2, 8),
      avatar: avatar,
      companion: companion,
      themeId: themeId,
      createdAt: DateTime.now(),
    );

    _profiles.add(profile);
    await _saveProfiles();
    await switchProfile(profile.id);
    return profile;
  }

  Future<void> updateProfile(ChildProfile updated) async {
    final index = _profiles.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _profiles[index] = updated;
      if (_activeProfile.value?.id == updated.id) {
        _activeProfile.value = updated;
        if (Get.isRegistered<ProgressService>()) {
          ProgressService.to.updateAvatar(updated.avatar);
        }
      }
      await _saveProfiles();
    }
  }

  Future<void> deleteProfile(String id) async {
    if (_profiles.length <= 1) return; // Keep at least 1 profile
    _profiles.removeWhere((p) => p.id == id);
    await _saveProfiles();

    if (_activeProfile.value?.id == id) {
      if (_profiles.isNotEmpty) {
        await switchProfile(_profiles.first.id);
      } else {
        _activeProfile.value = null;
        await _profilesBox.delete('active_profile_id');
      }
    }
  }

  Future<void> switchProfile(String id) async {
    final profile = _profiles.firstWhereOrNull((p) => p.id == id);
    if (profile != null) {
      _activeProfile.value = profile;
      await _profilesBox.put('active_profile_id', id);

      if (Get.isRegistered<ProgressService>()) {
        ProgressService.to.updateAvatar(profile.avatar);
      }
    }
  }

  Future<void> _saveProfiles() async {
    final list = _profiles.map((p) => p.toJson()).toList();
    await _profilesBox.put('child_profiles', list);
  }
}
