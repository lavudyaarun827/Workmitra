import 'package:workmitra/features/applications/domain/application_model.dart';

/// Mock Application Repository
class ApplicationRepository {
  static final List<ApplicationModel> _applications = [];

  Future<List<ApplicationModel>> getApplicationsForJob(String jobId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _applications.where((a) => a.jobId == jobId).toList()
      ..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
  }

  Future<List<ApplicationModel>> getApplicationsByWorker(String workerId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _applications.where((a) => a.workerId == workerId).toList()
      ..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
  }

  Future<ApplicationModel?> getApplicationByWorkerAndJob(
      String workerId, String jobId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _applications
          .firstWhere((a) => a.workerId == workerId && a.jobId == jobId);
    } catch (_) {
      return null;
    }
  }

  Future<String> applyForJob(ApplicationModel application) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _applications.add(application);
    return application.applicationId;
  }

  Future<void> updateApplicationStatus(String applicationId, String status) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _applications.indexWhere((a) => a.applicationId == applicationId);
    if (idx >= 0) {
      _applications[idx] = _applications[idx].copyWith(status: status);
    }
  }
}
