import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import 'repository_providers.dart';

final profileProvider = AsyncNotifierProvider<ProfileNotifier, UserProfile?>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final repository = ref.watch(profileRepositoryProvider);

    return repository.getProfile();
  }

  Future<void> saveProfile(UserProfile profile) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(profileRepositoryProvider);

      await repository.saveProfile(profile);

      return repository.getProfile();
    });
  }

  Future<void> refreshProfile() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      return ref.read(profileRepositoryProvider).getProfile();
    });
  }
}

final hasProfileProvider = Provider<bool>((ref) {
  final profile = ref.watch(profileProvider);

  return profile.asData?.value != null;
});
