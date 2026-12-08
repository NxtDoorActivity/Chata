import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/time/clock.dart';
import '../features/content/data/bundled_content.dart';
import '../features/content/data/content_repository.dart';
import '../features/entitlement/data/entitlement_repository.dart';
import '../features/entitlement/domain/entitlement.dart';
import '../features/profile/data/profile_repository.dart';
import '../features/profile/domain/user_profile.dart';

/// Installs bundled content. The splash screen waits on this.
final bootstrapProvider = FutureProvider<void>((ref) async {
  await installPackages(
    ref.read(contentRepositoryProvider),
    await ref.read(bundledPackagesProvider)(),
  );
});

class ProfileController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() => ref.read(profileRepositoryProvider).load();

  Future<void> save(UserProfile profile) async {
    await ref.read(profileRepositoryProvider).save(profile);
    state = AsyncData(profile);
  }

  Future<void> edit(UserProfile Function(UserProfile) change) async {
    final current = state.value;
    if (current == null) return;
    await save(change(current));
  }

  /// Returns to onboarding. Progress, attempts and entitlement are kept.
  Future<void> resetOnboarding() async {
    await ref.read(profileRepositoryProvider).clear();
    state = const AsyncData(null);
  }
}

final profileProvider = AsyncNotifierProvider<ProfileController, UserProfile?>(
  ProfileController.new,
);

class EntitlementController extends AsyncNotifier<Entitlement> {
  @override
  Future<Entitlement> build() => ref.read(entitlementRepositoryProvider).load();

  Future<void> startTrial() async {
    final now = ref.read(clockProvider)();
    state = AsyncData(
      await ref.read(entitlementRepositoryProvider).startTrial(now),
    );
  }
}

final entitlementProvider =
    AsyncNotifierProvider<EntitlementController, Entitlement>(
      EntitlementController.new,
    );
