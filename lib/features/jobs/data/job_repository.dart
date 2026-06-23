import 'package:workmitra/features/jobs/domain/job_model.dart';

/// Mock Job Repository — swap with Firestore after flutterfire configure
class JobRepository {
  static final List<JobModel> _jobs = [];

  Future<List<JobModel>> getAllOpenJobs({String? city, String? jobType}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _jobs.where((j) {
      if (j.status != 'open') return false;
      if (city != null && city.isNotEmpty && j.city != city) return false;
      if (jobType != null && jobType.isNotEmpty && j.jobType != jobType) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<List<JobModel>> getJobsByEmployer(String employerId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _jobs
        .where((j) => j.employerId == employerId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<JobModel?> getJobById(String jobId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _jobs.firstWhere((j) => j.jobId == jobId);
    } catch (_) {
      return null;
    }
  }

  Future<String> postJob(JobModel job) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _jobs.add(job);
    return job.jobId;
  }

  Future<void> updateJobStatus(String jobId, String status) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _jobs.indexWhere((j) => j.jobId == jobId);
    if (idx >= 0) {
      _jobs[idx] = _jobs[idx].copyWith(status: status);
    }
  }

  Future<void> incrementApplicantCount(String jobId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = _jobs.indexWhere((j) => j.jobId == jobId);
    if (idx >= 0) {
      _jobs[idx] = _jobs[idx].copyWith(
        applicantCount: _jobs[idx].applicantCount + 1,
      );
    }
  }

  // Seed with sample jobs for demo
  void seedSampleJobs(String employerId, String employerName) {
    if (_jobs.isNotEmpty) return;
    final now = DateTime.now();
    _jobs.addAll([
      JobModel(
        jobId: 'job_001',
        employerId: employerId,
        employerName: employerName,
        title: 'Senior Plumber Needed',
        description: 'Need an experienced plumber for bathroom renovation. Must have tools.',
        location: 'Koramangala, Bangalore',
        city: 'Bangalore',
        jobType: 'Plumbing',
        workersNeeded: 2,
        dailyWage: 800,
        urgency: 'High',
        status: 'open',
        startDate: now.add(const Duration(days: 1)),
        duration: '3 days',
        applicantCount: 4,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      JobModel(
        jobId: 'job_002',
        employerId: employerId,
        employerName: employerName,
        title: 'House Painter Required',
        description: '2BHK apartment painting, 3 floors. Materials provided by owner.',
        location: 'Indiranagar, Bangalore',
        city: 'Bangalore',
        jobType: 'Painting',
        workersNeeded: 3,
        dailyWage: 600,
        urgency: 'Medium',
        status: 'open',
        startDate: now.add(const Duration(days: 3)),
        duration: '5 days',
        applicantCount: 7,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      JobModel(
        jobId: 'job_003',
        employerId: 'other_employer',
        employerName: 'Raj Constructions',
        title: 'Electrician for Office Wiring',
        description: 'New office setup needs complete electrical wiring. Urgent!',
        location: 'MG Road, Bangalore',
        city: 'Bangalore',
        jobType: 'Electrical',
        workersNeeded: 1,
        dailyWage: 1000,
        urgency: 'Urgent',
        status: 'open',
        startDate: now,
        duration: '2 days',
        applicantCount: 2,
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
      JobModel(
        jobId: 'job_004',
        employerId: 'other_employer2',
        employerName: 'BuildIt Pvt Ltd',
        title: 'Mason for Boundary Wall',
        description: 'Construct 50-meter boundary wall. Experience in brickwork required.',
        location: 'Whitefield, Bangalore',
        city: 'Bangalore',
        jobType: 'Masonry',
        workersNeeded: 4,
        dailyWage: 700,
        urgency: 'Low',
        status: 'open',
        startDate: now.add(const Duration(days: 7)),
        duration: '10 days',
        applicantCount: 1,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ]);
  }
}
