// Worker Profile Model
class WorkerProfile {
  final String uid;
  final List<String> skills;
  final int experienceYears;
  final double dailyWage;
  final bool isOnline;
  final String city;
  final double rating;
  final int totalJobsCompleted;
  final String bio;
  final String verificationStatus;

  const WorkerProfile({
    required this.uid,
    required this.skills,
    required this.experienceYears,
    required this.dailyWage,
    required this.isOnline,
    required this.city,
    required this.rating,
    required this.totalJobsCompleted,
    required this.bio,
    required this.verificationStatus,
  });

  factory WorkerProfile.empty(String uid) => WorkerProfile(
        uid: uid,
        skills: [],
        experienceYears: 0,
        dailyWage: 0,
        isOnline: false,
        city: '',
        rating: 0.0,
        totalJobsCompleted: 0,
        bio: '',
        verificationStatus: 'pending',
      );

  factory WorkerProfile.fromMap(Map<String, dynamic> map) => WorkerProfile(
        uid: map['uid'] ?? '',
        skills: List<String>.from(map['skills'] ?? []),
        experienceYears: (map['experienceYears'] ?? 0).toInt(),
        dailyWage: (map['dailyWage'] ?? 0).toDouble(),
        isOnline: map['isOnline'] ?? false,
        city: map['city'] ?? '',
        rating: (map['rating'] ?? 0.0).toDouble(),
        totalJobsCompleted: (map['totalJobsCompleted'] ?? 0).toInt(),
        bio: map['bio'] ?? '',
        verificationStatus: map['verificationStatus'] ?? 'pending',
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'skills': skills,
        'experienceYears': experienceYears,
        'dailyWage': dailyWage,
        'isOnline': isOnline,
        'city': city,
        'rating': rating,
        'totalJobsCompleted': totalJobsCompleted,
        'bio': bio,
        'verificationStatus': verificationStatus,
      };

  WorkerProfile copyWith({
    String? uid,
    List<String>? skills,
    int? experienceYears,
    double? dailyWage,
    bool? isOnline,
    String? city,
    double? rating,
    int? totalJobsCompleted,
    String? bio,
    String? verificationStatus,
  }) =>
      WorkerProfile(
        uid: uid ?? this.uid,
        skills: skills ?? this.skills,
        experienceYears: experienceYears ?? this.experienceYears,
        dailyWage: dailyWage ?? this.dailyWage,
        isOnline: isOnline ?? this.isOnline,
        city: city ?? this.city,
        rating: rating ?? this.rating,
        totalJobsCompleted: totalJobsCompleted ?? this.totalJobsCompleted,
        bio: bio ?? this.bio,
        verificationStatus: verificationStatus ?? this.verificationStatus,
      );
}

// Employer Profile Model
class EmployerProfile {
  final String uid;
  final String companyName;
  final String city;
  final int totalJobsPosted;
  final double rating;
  final String bio;

  const EmployerProfile({
    required this.uid,
    required this.companyName,
    required this.city,
    required this.totalJobsPosted,
    required this.rating,
    required this.bio,
  });

  factory EmployerProfile.empty(String uid) => EmployerProfile(
        uid: uid,
        companyName: '',
        city: '',
        totalJobsPosted: 0,
        rating: 0.0,
        bio: '',
      );

  factory EmployerProfile.fromMap(Map<String, dynamic> map) => EmployerProfile(
        uid: map['uid'] ?? '',
        companyName: map['companyName'] ?? '',
        city: map['city'] ?? '',
        totalJobsPosted: (map['totalJobsPosted'] ?? 0).toInt(),
        rating: (map['rating'] ?? 0.0).toDouble(),
        bio: map['bio'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'companyName': companyName,
        'city': city,
        'totalJobsPosted': totalJobsPosted,
        'rating': rating,
        'bio': bio,
      };

  EmployerProfile copyWith({
    String? uid,
    String? companyName,
    String? city,
    int? totalJobsPosted,
    double? rating,
    String? bio,
  }) =>
      EmployerProfile(
        uid: uid ?? this.uid,
        companyName: companyName ?? this.companyName,
        city: city ?? this.city,
        totalJobsPosted: totalJobsPosted ?? this.totalJobsPosted,
        rating: rating ?? this.rating,
        bio: bio ?? this.bio,
      );
}
