import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/post_service_review_checker.dart';
import 'package:barber_flow/features/home/domain/entities/barber_review.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewService {
  ReviewService({this.firestore});

  static final ReviewService instance = ReviewService();

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  Future<void> submitReview({
    required AppointmentEntity appointment,
    required double rating,
    required String comment,
    required String authorName,
    String authorImageUrl = '',
  }) async {
    final shopRef = _db.collection('barbers').doc(appointment.barberShopId);
    final appointmentRef = _db.collection('appointments').doc(appointment.id);

    await _db.runTransaction((transaction) async {
      final shopSnapshot = await transaction.get(shopRef);

      if (shopSnapshot.exists) {
        final data = shopSnapshot.data() ?? const <String, dynamic>{};
        final currentRating = (data['rating'] as num?)?.toDouble() ?? 0.0;
        final currentCount = (data['reviewsCount'] as num?)?.toInt() ?? 0;

        final updated = PostServiceReviewChecker.calculateUpdatedRating(
          currentRating: currentRating,
          currentCount: currentCount,
          newRating: rating,
        );

        final existingReviews = <Map<String, dynamic>>[];
        final rawReviews = data['reviews'];
        if (rawReviews is List) {
          for (final item in rawReviews.whereType<Map>()) {
            existingReviews.add(Map<String, dynamic>.from(item));
          }
        }

        final newReview = <String, dynamic>{
          'id': 'rev_${appointment.id}',
          'appointmentId': appointment.id,
          'authorId': appointment.clientId,
          'authorName': authorName.trim().isNotEmpty
              ? authorName.trim()
              : appointment.clientName,
          'authorImageUrl': authorImageUrl.trim(),
          'rating': rating,
          'comment': comment.trim(),
          'createdAt': DateTime.now().toIso8601String(),
        };

        final updatedReviews = [newReview, ...existingReviews].take(50).toList();

        transaction.update(shopRef, {
          'rating': updated.rating,
          'reviewsCount': updated.reviewsCount,
          'reviews': updatedReviews,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      transaction.update(appointmentRef, {
        'reviewed': true,
        'reviewRating': rating,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> dismissReview(String appointmentId) async {
    await _db.collection('appointments').doc(appointmentId).update({
      'reviewDismissed': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<BarberReview>> watchShopReviews(String barberShopId) {
    return _db
        .collection('barbers')
        .doc(barberShopId)
        .snapshots()
        .map((snapshot) {
          final rawReviews = snapshot.data()?['reviews'];
          if (rawReviews is! List) return const <BarberReview>[];
          return rawReviews.whereType<Map>().map((item) {
            final m = Map<String, dynamic>.from(item);
            final rawReplies = m['replies'];
            final replies = rawReplies is List
                ? rawReplies
                    .whereType<Map>()
                    .map(
                      (r) => BarberReviewReply.fromMap(
                        Map<String, dynamic>.from(r),
                      ),
                    )
                    .where((r) => r.text.isNotEmpty)
                    .toList()
                : const <BarberReviewReply>[];
            return BarberReview(
              id: m['id'] as String? ?? '',
              authorName: (m['authorName'] as String? ?? 'Cliente').trim(),
              rating: (m['rating'] as num?)?.toDouble() ?? 5.0,
              comment: (m['comment'] as String? ?? '').trim(),
              authorImageUrl: (m['authorImageUrl'] as String? ?? '').trim(),
              barberReply: (m['barberReply'] as String?)?.trim(),
              barberReplyAt: m['barberReplyAt'] as String?,
              createdAt: m['createdAt'] as String?,
              replies: replies,
            );
          }).toList();
        });
  }

  Future<void> replyToReview({
    required String barberShopId,
    required String reviewId,
    required String reply,
  }) async {
    final shopRef = _db.collection('barbers').doc(barberShopId);
    final trimmedReply = reply.trim();

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(shopRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() ?? const <String, dynamic>{};
      final rawReviews = data['reviews'];
      if (rawReviews is! List) return;

      final updatedReviews = rawReviews.whereType<Map>().map((item) {
        final m = Map<String, dynamic>.from(item);
        if (m['id'] == reviewId) {
          if (trimmedReply.isEmpty) {
            m.remove('barberReply');
            m.remove('barberReplyAt');
          } else {
            m['barberReply'] = trimmedReply;
            m['barberReplyAt'] = DateTime.now().toIso8601String();
          }
        }
        return m;
      }).toList();

      transaction.update(shopRef, {
        'reviews': updatedReviews,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> addCommentReply({
    required String barberShopId,
    required String reviewId,
    required String authorId,
    required String authorName,
    String authorImageUrl = '',
    required String text,
    required bool isShopOwner,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final shopRef = _db.collection('barbers').doc(barberShopId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(shopRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() ?? const <String, dynamic>{};
      final rawReviews = data['reviews'];
      if (rawReviews is! List) return;

      final newReply = <String, dynamic>{
        'id': 'rep_${DateTime.now().microsecondsSinceEpoch}',
        'authorId': authorId,
        'authorName': authorName.trim().isNotEmpty
            ? authorName.trim()
            : 'Usuário',
        'authorImageUrl': authorImageUrl.trim(),
        'text': trimmed,
        'isShopOwner': isShopOwner,
        'createdAt': DateTime.now().toIso8601String(),
      };

      final updatedReviews = rawReviews.whereType<Map>().map((item) {
        final m = Map<String, dynamic>.from(item);
        if (m['id'] == reviewId) {
          final existing = <Map<String, dynamic>>[];
          final rawReplies = m['replies'];
          if (rawReplies is List) {
            for (final r in rawReplies.whereType<Map>()) {
              existing.add(Map<String, dynamic>.from(r));
            }
          }
          m['replies'] = [...existing, newReply].take(30).toList();
        }
        return m;
      }).toList();

      transaction.update(shopRef, {
        'reviews': updatedReviews,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
