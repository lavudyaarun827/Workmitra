import 'package:workmitra/features/ratings/domain/review_model.dart';

/// Mock Review Repository
class ReviewRepository {
  static final List<ReviewModel> _reviews = [];

  Future<List<ReviewModel>> getReviewsForUser(String uid) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _reviews
        .where((r) => r.revieweeId == uid)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> submitReview(ReviewModel review) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _reviews.add(review);
  }

  Future<double> getAverageRating(String uid) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final userReviews = _reviews.where((r) => r.revieweeId == uid).toList();
    if (userReviews.isEmpty) return 0.0;
    final total = userReviews.fold(0.0, (sum, r) => sum + r.rating);
    return total / userReviews.length;
  }

  Future<bool> hasReviewed(String reviewerId, String jobId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _reviews.any((r) => r.reviewerId == reviewerId && r.jobId == jobId);
  }
}
