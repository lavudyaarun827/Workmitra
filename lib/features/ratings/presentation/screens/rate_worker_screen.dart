import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/ratings/presentation/providers/review_providers.dart';

class RateWorkerScreen extends ConsumerStatefulWidget {
  final String jobId;
  final String revieweeId;
  final String applicationId;

  const RateWorkerScreen({
    super.key,
    required this.jobId,
    required this.revieweeId,
    required this.applicationId,
  });

  @override
  ConsumerState<RateWorkerScreen> createState() => _RateWorkerScreenState();
}

class _RateWorkerScreenState extends ConsumerState<RateWorkerScreen> {
  final _commentController = TextEditingController();
  double _rating = 4.0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final user = ref.read(currentUserProvider)!;
    final success = await ref.read(reviewNotifierProvider.notifier).submitReview(
          jobId: widget.jobId,
          reviewerId: user.uid,
          reviewerName: user.name,
          revieweeId: widget.revieweeId,
          rating: _rating,
          comment: _commentController.text.trim(),
        );

    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted! Thank you 🙏'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewState = ref.watch(reviewNotifierProvider);
    final isLoading = reviewState.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Rate & Review')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: AppTheme.accentGradient,
                shape: BoxShape.circle,
                boxShadow: AppTheme.glowShadow,
              ),
              child: const Icon(Icons.star_rounded, size: 52, color: Colors.white),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 24),
            Text(
              'How was the work?',
              style: Theme.of(context).textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 8),
            Text(
              'Your honest review helps others in the community',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 36),

            // Star Rating
            RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              itemCount: 5,
              itemSize: 50,
              glow: true,
              glowColor: AppTheme.accentColor.withValues(alpha: 0.3),
              itemPadding: const EdgeInsets.symmetric(horizontal: 6),
              itemBuilder: (context, _) => const Icon(
                Icons.star_rounded,
                color: AppTheme.accentColor,
              ),
              onRatingUpdate: (r) => setState(() => _rating = r),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 12),

            Text(
              _ratingLabel,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentColor,
              ),
            ).animate(key: ValueKey(_rating)).fadeIn(duration: 200.ms),
            const SizedBox(height: 32),

            Align(
              alignment: Alignment.centerLeft,
              child: AppTextField(
                label: 'Write a Review (Optional)',
                hint: 'Share your experience working with them...',
                controller: _commentController,
                maxLines: 4,
                prefixIcon: Icons.rate_review_rounded,
              ).animate().fadeIn(delay: 500.ms),
            ),
            const SizedBox(height: 32),

            GradientButton(
              text: 'Submit Review',
              icon: Icons.check_circle_rounded,
              gradient: AppTheme.accentGradient,
              isLoading: isLoading,
              onPressed: _submitReview,
            ).animate().fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }

  String get _ratingLabel {
    if (_rating >= 5) return '⭐ Excellent!';
    if (_rating >= 4) return '👍 Very Good';
    if (_rating >= 3) return '😊 Good';
    if (_rating >= 2) return '😐 Fair';
    return '👎 Poor';
  }
}
