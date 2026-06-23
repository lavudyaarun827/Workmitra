import 'package:workmitra/features/auth/domain/user_model.dart';

/// Mock Auth Repository — swap Firebase implementations here after flutterfire configure
class AuthRepository {
  // Singleton mock user store
  static UserModel? _currentUser;
  static final List<UserModel> _mockUsers = [];

  UserModel? get currentUser => _currentUser;

  Future<UserModel?> signInWithPhone({
    required String phone,
    required String otp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    // OTP check: any 6-digit code accepted in mock mode
    if (otp.length != 6) throw Exception('Invalid OTP');

    final existing = _mockUsers.where((u) => u.phone == phone).firstOrNull;
    if (existing != null) {
      _currentUser = existing;
      return existing;
    }
    return null; // new user — needs registration
  }

  Future<UserModel> registerUser({
    required String phone,
    required String name,
    required String role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final uid = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = UserModel(
      uid: uid,
      name: name,
      phone: phone,
      email: '',
      role: role,
      profileImageUrl: '',
      isProfileComplete: false,
      createdAt: DateTime.now(),
    );
    _mockUsers.add(user);
    _currentUser = user;
    return user;
  }

  Future<void> updateUser(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = _mockUsers.indexWhere((u) => u.uid == user.uid);
    if (idx >= 0) {
      _mockUsers[idx] = user;
    }
    if (_currentUser?.uid == user.uid) {
      _currentUser = user;
    }
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
  }

  Future<void> sendOtp(String phone) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    // In real implementation: FirebaseAuth.instance.verifyPhoneNumber(...)
  }
}
