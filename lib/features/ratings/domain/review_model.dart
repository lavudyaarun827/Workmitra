// Review model
class ReviewModel {
  final String reviewId;
  final String jobId;
  final String reviewerId;
  final String reviewerName;
  final String revieweeId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.reviewId,
    required this.jobId,
    required this.reviewerId,
    required this.reviewerName,
    required this.revieweeId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map, String id) =>
      ReviewModel(
        reviewId: id,
        jobId: map['jobId'] ?? '',
        reviewerId: map['reviewerId'] ?? '',
        reviewerName: map['reviewerName'] ?? '',
        revieweeId: map['revieweeId'] ?? '',
        rating: (map['rating'] ?? 0.0).toDouble(),
        comment: map['comment'] ?? '',
        createdAt: map['createdAt'] != null
            ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'jobId': jobId,
        'reviewerId': reviewerId,
        'reviewerName': reviewerName,
        'revieweeId': revieweeId,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };
}
