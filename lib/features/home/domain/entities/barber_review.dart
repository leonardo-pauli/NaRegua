class BarberReviewReply {
  final String id;
  final String authorId;
  final String authorName;
  final String authorImageUrl;
  final String text;
  final bool isShopOwner;
  final String? createdAt;

  const BarberReviewReply({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorImageUrl = '',
    required this.text,
    this.isShopOwner = false,
    this.createdAt,
  });

  factory BarberReviewReply.fromMap(Map<String, dynamic> map) {
    return BarberReviewReply(
      id: (map['id'] as String? ?? '').trim(),
      authorId: (map['authorId'] as String? ?? '').trim(),
      authorName: (map['authorName'] as String? ?? 'Usuário').trim(),
      authorImageUrl: (map['authorImageUrl'] as String? ?? '').trim(),
      text: (map['text'] as String? ?? '').trim(),
      isShopOwner: map['isShopOwner'] == true,
      createdAt: map['createdAt'] as String?,
    );
  }
}

class BarberReview {
  final String id;
  final String authorName;
  final double rating;
  final String comment;
  final String authorImageUrl;
  final String? barberReply;
  final String? barberReplyAt;
  final String? createdAt;
  final List<BarberReviewReply> replies;

  const BarberReview({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.authorImageUrl,
    this.barberReply,
    this.barberReplyAt,
    this.createdAt,
    this.replies = const [],
  });

  bool get hasReply => (barberReply ?? '').trim().isNotEmpty;

  /// Unified list of replies combining the shop owner's legacy `barberReply`
  /// field and any nested thread replies.
  List<BarberReviewReply> get allReplies {
    final result = <BarberReviewReply>[];
    if (hasReply) {
      result.add(
        BarberReviewReply(
          id: 'owner_reply_$id',
          authorId: '',
          authorName: 'Barbearia',
          text: barberReply!.trim(),
          isShopOwner: true,
          createdAt: barberReplyAt,
        ),
      );
    }
    result.addAll(replies.where((r) => r.text.trim().isNotEmpty));
    return result;
  }
}
