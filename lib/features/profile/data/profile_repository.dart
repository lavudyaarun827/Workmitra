import 'package:workmitra/features/profile/domain/profile_models.dart';

/// Mock Profile Repository — swap with Firestore after flutterfire configure
class ProfileRepository {
  static final Map<String, WorkerProfile> _workerProfiles = {};
  static final Map<String, EmployerProfile> _employerProfiles = {};

  // ── Worker Profiles ─────────────────────────────────────────
  Future<WorkerProfile?> getWorkerProfile(String uid) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _workerProfiles[uid];
  }

  Future<void> saveWorkerProfile(WorkerProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _workerProfiles[profile.uid] = profile;
  }

  Future<void> updateWorlineStatus(String uid, bool isOnline) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final existing = _workerProfiles[uid];
    if (existing != null) {
      _workerProfiles[uid] = existing.copyWith(isOnline: isOnline);
    }
  }

  Future<List<WorkerProfile>> getOnlineWorkers({String? city, String? skill}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _workerProfiles.values.where((w) {
      if (!w.isOnline) return false;
      if (city != null && city.isNotEmpty && w.city != city) return false;
      if (skill != null && skill.isNotEmpty && !w.skills.contains(skill)) return false;
      return true;
    }).toList();
  }

  // ── Employer Profiles ────────────────────────────────────────
  Future<EmployerProfile?> getEmployerProfile(String uid) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _employerProfiles[uid];
  }

  Future<void> saveEmployerProfile(EmployerProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _employerProfiles[profile.uid] = profile;
  }

  Future<void> updateRating(String uid, double newRating, bool isWorker) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (isWorker) {
      final p = _workerProfiles[uid];
      if (p != null) _workerProfiles[uid] = p.copyWith(rating: newRating);
    } else {
      final p = _employerProfiles[uid];
      if (p != null) _employerProfiles[uid] = p.copyWith(rating: newRating);
    }
  }
}
