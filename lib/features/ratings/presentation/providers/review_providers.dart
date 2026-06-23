import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/ratings/data/review_repository.dart';
import 'package:workmitra/features/ratings/domain/review_model.dart';

final reviewRepositoryProvider =
    Provider<ReviewRepository>((ref) => ReviewRepository());

// Reviews for a user
final userReviewsProvider =
    FutureProvider.autoDispose.family<List<ReviewModel>, String>((ref, uid) async {
  return ref.read(reviewRepositoryProvider).getReviewsForUser(uid);
});

// Submit review notifier
class ReviewNotifier extends StateNotifier<AsyncValue<void>> {
  final ReviewRepository _repo;

  ReviewNotifier(this._repo) : super(const AsyncValue.data(null));

  Future<bool> submitReview({
    required String jobId,
    required String reviewerId,
    required String reviewerName,
    required String revieweeId,
    required double rating,
    required String comment,
  }) async {
    state = const AsyncValue.loading();
    try {
      final review = ReviewModel(
        reviewId: 'review_${DateTime.now().millisecondsSinceEpoch}',
        jobId: jobId,
        reviewerId: reviewerId,
        reviewerName: reviewerName,
        revieweeId: revieweeId,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );
      await _repo.submitReview(review);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final reviewNotifierProvider =
    StateNotifierProvider<ReviewNotifier, AsyncValue<void>>((ref) {
  return ReviewNotifier(ref.read(reviewRepositoryProvider));
});
