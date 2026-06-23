import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/jobs/data/job_repository.dart';
import 'package:workmitra/features/jobs/domain/job_model.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) => JobRepository());

// Filter state
class JobFilter {
  final String city;
  final String jobType;

  const JobFilter({this.city = '', this.jobType = ''});

  JobFilter copyWith({String? city, String? jobType}) =>
      JobFilter(city: city ?? this.city, jobType: jobType ?? this.jobType);
}

final jobFilterProvider = StateProvider<JobFilter>((ref) => const JobFilter());

// Jobs list provider
class JobsNotifier extends StateNotifier<AsyncValue<List<JobModel>>> {
  final JobRepository _repo;
  final Ref _ref;

  JobsNotifier(this._repo, this._ref) : super(const AsyncValue.loading()) {
    loadJobs();
  }

  Future<void> loadJobs() async {
    final user = _ref.read(currentUserProvider);
    // Seed sample jobs if employer
    if (user != null) {
      _repo.seedSampleJobs(user.uid, user.name.isEmpty ? 'Demo Employer' : user.name);
    }

    final filter = _ref.read(jobFilterProvider);
    try {
      final jobs = await _repo.getAllOpenJobs(
        city: filter.city,
        jobType: filter.jobType,
      );
      state = AsyncValue.data(jobs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> postJob(JobModel job) async {
    try {
      await _repo.postJob(job);
      await loadJobs();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateStatus(String jobId, String status) async {
    try {
      await _repo.updateJobStatus(jobId, status);
      await loadJobs();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final jobsProvider =
    StateNotifierProvider<JobsNotifier, AsyncValue<List<JobModel>>>((ref) {
  ref.watch(jobFilterProvider); // refresh when filter changes
  return JobsNotifier(ref.read(jobRepositoryProvider), ref);
});

// Employer's own jobs
final employerJobsProvider =
    FutureProvider.autoDispose<List<JobModel>>((ref) async {
  final uid = ref.read(currentUserProvider)?.uid ?? '';
  return ref.read(jobRepositoryProvider).getJobsByEmployer(uid);
});

// Single job provider
final jobDetailProvider =
    FutureProvider.autoDispose.family<JobModel?, String>((ref, jobId) async {
  return ref.read(jobRepositoryProvider).getJobById(jobId);
});

// Helper to create new job
final uuidProvider = Provider<Uuid>((ref) => const Uuid());
