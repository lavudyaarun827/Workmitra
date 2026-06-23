// User model
class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String role;
  final String profileImageUrl;
  final bool isProfileComplete;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.profileImageUrl,
    required this.isProfileComplete,
    required this.createdAt,
  });

  factory UserModel.empty() => UserModel(
        uid: '',
        name: '',
        phone: '',
        email: '',
        role: '',
        profileImageUrl: '',
        isProfileComplete: false,
        createdAt: DateTime.now(),
      );

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'] ?? '',
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        email: map['email'] ?? '',
        role: map['role'] ?? '',
        profileImageUrl: map['profileImageUrl'] ?? '',
        isProfileComplete: map['isProfileComplete'] ?? false,
        createdAt: map['createdAt'] != null
            ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'phone': phone,
        'email': email,
        'role': role,
        'profileImageUrl': profileImageUrl,
        'isProfileComplete': isProfileComplete,
        'createdAt': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? uid,
    String? name,
    String? phone,
    String? email,
    String? role,
    String? profileImageUrl,
    bool? isProfileComplete,
    DateTime? createdAt,
  }) =>
      UserModel(
        uid: uid ?? this.uid,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        role: role ?? this.role,
        profileImageUrl: profileImageUrl ?? this.profileImageUrl,
        isProfileComplete: isProfileComplete ?? this.isProfileComplete,
        createdAt: createdAt ?? this.createdAt,
      );

  bool get isEmpty => uid.isEmpty;
  bool get isWorker => role == 'worker';
  bool get isEmployer => role == 'employer';
}
