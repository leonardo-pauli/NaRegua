class BarberReview {
  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final String authorImageUrl;
  final String? barberReply;
  final String? barberReplyAt;
  final String? createdAt;

  const BarberReview({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.authorImageUrl,
    this.barberReply,
    this.barberReplyAt,
    this.createdAt,
  });

  bool get hasReply => (barberReply ?? '').trim().isNotEmpty;
}
