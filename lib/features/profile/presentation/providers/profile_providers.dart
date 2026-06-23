import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/profile/data/profile_repository.dart';
import 'package:workmitra/features/profile/domain/profile_models.dart';

// Repository provider
final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) => ProfileRepository());

// Worker Profile Notifier
class WorkerProfileNotifier extends StateNotifier<AsyncValue<WorkerProfile?>> {
  final ProfileRepository _repo;
  final Ref _ref;

  WorkerProfileNotifier(this._repo, this._ref)
      : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    final uid = _ref.read(currentUserProvider)?.uid;
    if (uid == null) {
      state = const AsyncValue.data(null);
      return;
    }
    try {
      final profile = await _repo.getWorkerProfile(uid);
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> saveProfile(WorkerProfile profile) async {
    state = const AsyncValue.loading();
    try {
      await _repo.saveWorkerProfile(profile);
      await _ref.read(authNotifierProvider.notifier).markProfileComplete();
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleOnline() async {
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current.copyWith(isOnline: !current.isOnline);
    await _repo.updateWorlineStatus(current.uid, updated.isOnline);
    state = AsyncValue.data(updated);
  }
}

final workerProfileProvider =
    StateNotifierProvider<WorkerProfileNotifier, AsyncValue<WorkerProfile?>>(
        (ref) {
  return WorkerProfileNotifier(ref.read(profileRepositoryProvider), ref);
});

// Employer Profile Notifier
class EmployerProfileNotifier
    extends StateNotifier<AsyncValue<EmployerProfile?>> {
  final ProfileRepository _repo;
  final Ref _ref;

  EmployerProfileNotifier(this._repo, this._ref)
      : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    final uid = _ref.read(currentUserProvider)?.uid;
    if (uid == null) {
      state = const AsyncValue.data(null);
      return;
    }
    try {
      final profile = await _repo.getEmployerProfile(uid);
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> saveProfile(EmployerProfile profile) async {
    state = const AsyncValue.loading();
    try {
      await _repo.saveEmployerProfile(profile);
      await _ref.read(authNotifierProvider.notifier).markProfileComplete();
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final employerProfileProvider =
    StateNotifierProvider<EmployerProfileNotifier, AsyncValue<EmployerProfile?>>(
        (ref) {
  return EmployerProfileNotifier(ref.read(profileRepositoryProvider), ref);
});
