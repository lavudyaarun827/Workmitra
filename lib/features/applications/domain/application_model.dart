// Application model
class ApplicationModel {
  final String applicationId;
  final String jobId;
  final String jobTitle;
  final String workerId;
  final String workerName;
  final String workerPhone;
  final String status;
  final DateTime appliedAt;
  final String message;

  const ApplicationModel({
    required this.applicationId,
    required this.jobId,
    required this.jobTitle,
    required this.workerId,
    required this.workerName,
    required this.workerPhone,
    required this.status,
    required this.appliedAt,
    required this.message,
  });

  factory ApplicationModel.fromMap(Map<String, dynamic> map, String id) =>
      ApplicationModel(
        applicationId: id,
        jobId: map['jobId'] ?? '',
        jobTitle: map['jobTitle'] ?? '',
        workerId: map['workerId'] ?? '',
        workerName: map['workerName'] ?? '',
        workerPhone: map['workerPhone'] ?? '',
        status: map['status'] ?? 'pending',
        appliedAt: map['appliedAt'] != null
            ? DateTime.tryParse(map['appliedAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        message: map['message'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'jobId': jobId,
        'jobTitle': jobTitle,
        'workerId': workerId,
        'workerName': workerName,
        'workerPhone': workerPhone,
        'status': status,
        'appliedAt': appliedAt.toIso8601String(),
        'message': message,
      };

  ApplicationModel copyWith({
    String? applicationId,
    String? jobId,
    String? jobTitle,
    String? workerId,
    String? workerName,
    String? workerPhone,
    String? status,
    DateTime? appliedAt,
    String? message,
  }) =>
      ApplicationModel(
        applicationId: applicationId ?? this.applicationId,
        jobId: jobId ?? this.jobId,
        jobTitle: jobTitle ?? this.jobTitle,
        workerId: workerId ?? this.workerId,
        workerName: workerName ?? this.workerName,
        workerPhone: workerPhone ?? this.workerPhone,
        status: status ?? this.status,
        appliedAt: appliedAt ?? this.appliedAt,
        message: message ?? this.message,
      );

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isCompleted => status == 'completed';
}
