class ReviewItem {
  final String id;
  final String targetUserId;
  final String reviewerName;
  final String reviewerDept;
  final String reviewerAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const ReviewItem({
    required this.id,
    required this.targetUserId,
    required this.reviewerName,
    required this.reviewerDept,
    required this.reviewerAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}
