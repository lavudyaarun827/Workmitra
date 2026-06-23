import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmitra/features/auth/data/auth_repository.dart';
import 'package:workmitra/features/auth/domain/user_model.dart';

// Repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

// Current user provider
final currentUserProvider = StateProvider<UserModel?>((ref) => null);

// Auth state notifier
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _repo;
  final Ref _ref;

  AuthNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  Future<void> sendOtp(String phone) async {
    state = const AsyncValue.loading();
    try {
      await _repo.sendOtp(phone);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> verifyOtp({
    required String phone,
    required String otp,
    required String name,
    required String role,
  }) async {
    state = const AsyncValue.loading();
    try {
      UserModel? user = await _repo.signInWithPhone(phone: phone, otp: otp);
      if (user == null) {
        // New user — register
        user = await _repo.registerUser(phone: phone, name: name, role: role);
      }
      _ref.read(currentUserProvider.notifier).state = user;
      state = AsyncValue.data(user);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> updateRole(String role) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;
    final updated = user.copyWith(role: role);
    await _repo.updateUser(updated);
    _ref.read(currentUserProvider.notifier).state = updated;
    state = AsyncValue.data(updated);
  }

  Future<void> markProfileComplete() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;
    final updated = user.copyWith(isProfileComplete: true);
    await _repo.updateUser(updated);
    _ref.read(currentUserProvider.notifier).state = updated;
    state = AsyncValue.data(updated);
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _ref.read(currentUserProvider.notifier).state = null;
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider), ref);
});

// Phone input state
final phoneProvider = StateProvider<String>((ref) => '');
final otpSentProvider = StateProvider<bool>((ref) => false);
