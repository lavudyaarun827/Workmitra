// Job model
class JobModel {
  final String jobId;
  final String employerId;
  final String employerName;
  final String title;
  final String description;
  final String location;
  final String city;
  final String jobType;
  final int workersNeeded;
  final double dailyWage;
  final String urgency;
  final String status;
  final DateTime startDate;
  final String duration;
  final int applicantCount;
  final DateTime createdAt;

  const JobModel({
    required this.jobId,
    required this.employerId,
    required this.employerName,
    required this.title,
    required this.description,
    required this.location,
    required this.city,
    required this.jobType,
    required this.workersNeeded,
    required this.dailyWage,
    required this.urgency,
    required this.status,
    required this.startDate,
    required this.duration,
    required this.applicantCount,
    required this.createdAt,
  });

  factory JobModel.fromMap(Map<String, dynamic> map, String id) => JobModel(
        jobId: id,
        employerId: map['employerId'] ?? '',
        employerName: map['employerName'] ?? '',
        title: map['title'] ?? '',
        description: map['description'] ?? '',
        location: map['location'] ?? '',
        city: map['city'] ?? '',
        jobType: map['jobType'] ?? '',
        workersNeeded: (map['workersNeeded'] ?? 1).toInt(),
        dailyWage: (map['dailyWage'] ?? 0).toDouble(),
        urgency: map['urgency'] ?? 'Low',
        status: map['status'] ?? 'open',
        startDate: map['startDate'] != null
            ? DateTime.tryParse(map['startDate'].toString()) ?? DateTime.now()
            : DateTime.now(),
        duration: map['duration'] ?? '',
        applicantCount: (map['applicantCount'] ?? 0).toInt(),
        createdAt: map['createdAt'] != null
            ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'employerId': employerId,
        'employerName': employerName,
        'title': title,
        'description': description,
        'location': location,
        'city': city,
        'jobType': jobType,
        'workersNeeded': workersNeeded,
        'dailyWage': dailyWage,
        'urgency': urgency,
        'status': status,
        'startDate': startDate.toIso8601String(),
        'duration': duration,
        'applicantCount': applicantCount,
        'createdAt': createdAt.toIso8601String(),
      };

  JobModel copyWith({
    String? jobId,
    String? employerId,
    String? employerName,
    String? title,
    String? description,
    String? location,
    String? city,
    String? jobType,
    int? workersNeeded,
    double? dailyWage,
    String? urgency,
    String? status,
    DateTime? startDate,
    String? duration,
    int? applicantCount,
    DateTime? createdAt,
  }) =>
      JobModel(
        jobId: jobId ?? this.jobId,
        employerId: employerId ?? this.employerId,
        employerName: employerName ?? this.employerName,
        title: title ?? this.title,
        description: description ?? this.description,
        location: location ?? this.location,
        city: city ?? this.city,
        jobType: jobType ?? this.jobType,
        workersNeeded: workersNeeded ?? this.workersNeeded,
        dailyWage: dailyWage ?? this.dailyWage,
        urgency: urgency ?? this.urgency,
        status: status ?? this.status,
        startDate: startDate ?? this.startDate,
        duration: duration ?? this.duration,
        applicantCount: applicantCount ?? this.applicantCount,
        createdAt: createdAt ?? this.createdAt,
      );

  bool get isOpen => status == 'open';
  bool get isUrgent => urgency == 'Urgent' || urgency == 'High';

  double get totalWage {
    final days = int.tryParse(duration.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
    return dailyWage * days;
  }
}
