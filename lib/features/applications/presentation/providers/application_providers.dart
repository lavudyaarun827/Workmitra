import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmitra/features/applications/data/application_repository.dart';
import 'package:workmitra/features/applications/domain/application_model.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';

final applicationRepositoryProvider =
    Provider<ApplicationRepository>((ref) => ApplicationRepository());

// Worker's applications
final workerApplicationsProvider =
    FutureProvider.autoDispose<List<ApplicationModel>>((ref) async {
  final uid = ref.read(currentUserProvider)?.uid ?? '';
  return ref.read(applicationRepositoryProvider).getApplicationsByWorker(uid);
});

// Applications for a specific job
final jobApplicationsProvider =
    FutureProvider.autoDispose.family<List<ApplicationModel>, String>(
        (ref, jobId) async {
  return ref.read(applicationRepositoryProvider).getApplicationsForJob(jobId);
});

// Check if worker already applied
final hasAppliedProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, jobId) async {
  final uid = ref.read(currentUserProvider)?.uid ?? '';
  final app = await ref
      .read(applicationRepositoryProvider)
      .getApplicationByWorkerAndJob(uid, jobId);
  return app != null;
});

// Applications notifier
class ApplicationsNotifier extends StateNotifier<AsyncValue<void>> {
  final ApplicationRepository _repo;

  ApplicationsNotifier(this._repo) : super(const AsyncValue.data(null));

  Future<bool> apply({
    required String jobId,
    required String jobTitle,
    required String workerId,
    required String workerName,
    required String workerPhone,
    required String message,
  }) async {
    state = const AsyncValue.loading();
    try {
      final application = ApplicationModel(
        applicationId: 'app_${DateTime.now().millisecondsSinceEpoch}',
        jobId: jobId,
        jobTitle: jobTitle,
        workerId: workerId,
        workerName: workerName,
        workerPhone: workerPhone,
        status: 'pending',
        appliedAt: DateTime.now(),
        message: message,
      );
      await _repo.applyForJob(application);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> updateStatus(String applicationId, String status) async {
    state = const AsyncValue.loading();
    try {
      await _repo.updateApplicationStatus(applicationId, status);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final applicationsNotifierProvider =
    StateNotifierProvider<ApplicationsNotifier, AsyncValue<void>>((ref) {
  return ApplicationsNotifier(ref.read(applicationRepositoryProvider));
});
