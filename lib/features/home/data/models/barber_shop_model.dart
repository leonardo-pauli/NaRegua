import 'package:barber_flow/features/barber/data/models/time_block_model.dart';
import 'package:barber_flow/features/barber/data/models/working_hours_model.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/home/domain/entities/barber_review.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/entities/team_member.dart';

class BarberShopModel {
  static BarberShop fromFirestoreMap(
    Map<String, dynamic> map, {
    required String documentId,
  }) {
    final addressParts = [
      (map['address'] as String? ?? '').trim(),
      (map['neighborhood'] as String? ?? '').trim(),
      (map['city'] as String? ?? '').trim(),
    ].where((p) => p.isNotEmpty).toList();

    final resolvedImage = (map['imageUrl'] as String? ?? '').trim();

    final rawCategories = map['categories'];
    final categories = rawCategories is List
        ? rawCategories
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>['Corte', 'Barba'];

    final rawServices = map['services'];
    final services = <BarberService>[];
    if (rawServices is List) {
      for (final item in rawServices.whereType<Map>()) {
        final m = Map<String, dynamic>.from(item);
        if (m['isActive'] == false) continue;
        final svcImg = (m['imageUrl'] as String? ?? '').trim();
        services.add(
          BarberService(
            id: m['id'] as String? ?? '',
            name: m['name'] as String? ?? 'Serviço',
            description: m['description'] as String? ?? '',
            price: (m['price'] as num?)?.toDouble() ?? 0.0,
            durationMinutes: (m['durationMinutes'] as num?)?.toInt() ?? 30,
            imageUrl: svcImg,
          ),
        );
      }
    }

    final rawTeam = map['team'];
    final team = <TeamMember>[];
    if (rawTeam is List) {
      for (final item in rawTeam.whereType<Map>()) {
        final m = Map<String, dynamic>.from(item);
        if (m['isActive'] == false) continue;
        final memberImg = (m['imageUrl'] as String? ?? '').trim();
        team.add(
          TeamMember(
            id: m['id'] as String? ?? '',
            name: m['name'] as String? ?? 'Barbeiro',
            role: m['role'] as String? ?? 'Barbeiro',
            rating: (m['rating'] as num?)?.toDouble() ?? 5.0,
            imageUrl: memberImg,
          ),
        );
      }
    }

    final rawTimeBlocks = map['timeBlocks'];
    final timeBlocks = rawTimeBlocks is List
        ? rawTimeBlocks
            .whereType<Map>()
            .map(
              (item) => TimeBlockModel.entityFromMap(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList()
        : const <TimeBlockEntity>[];

    final rawReviews = map['reviews'];
    final reviews = <BarberReview>[];
    if (rawReviews is List) {
      for (final item in rawReviews.whereType<Map>()) {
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
        reviews.add(
          BarberReview(
            id: m['id'] as String? ?? '',
            authorName: (m['authorName'] as String? ?? 'Cliente').trim(),
            rating: (m['rating'] as num?)?.toDouble() ?? 5.0,
            comment: (m['comment'] as String? ?? '').trim(),
            authorImageUrl: (m['authorImageUrl'] as String? ?? '').trim(),
            barberReply: (m['barberReply'] as String?)?.trim(),
            barberReplyAt: m['barberReplyAt'] as String?,
            createdAt: m['createdAt'] as String?,
            replies: replies,
          ),
        );
      }
    }

    final rawPortfolio = map['portfolioImages'];
    final portfolioImages = rawPortfolio is List
        ? rawPortfolio
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .take(6)
            .toList()
        : const <String>[];

    final parsedWorkingHours = _parseWorkingHours(map['workingHours']);
    final timeSlots = _generateTimeSlots(map['workingHours']);
    final manualOverride = map['manualStatusOverride'] as String?;
    final manualOverrideDate = map['manualStatusDate'] as String?;
    final effectiveIsOpen = DayWorkingHours.resolveEffectiveOpenStatus(
      schedule: parsedWorkingHours,
      fallbackIsOpen: map['isOpen'] as bool? ?? true,
      manualOverride: manualOverride,
      manualOverrideDate: manualOverrideDate,
    );

    return BarberShop(
      id: (map['id'] as String?) ?? documentId,
      name: (map['name'] as String? ?? 'Barbearia').trim(),
      subtitle: (map['subtitle'] as String? ?? '').trim().isNotEmpty
          ? (map['subtitle'] as String).trim()
          : (categories.isNotEmpty ? categories.join(' & ') : 'Barbearia'),
      imageUrl: resolvedImage,
      address: addressParts.isNotEmpty
          ? addressParts.join(', ')
          : 'Endereço não informado',
      distance: 'Próximo',
      distanceKm: 1.0,
      phoneNumber: (map['phoneNumber'] as String? ?? '').trim(),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      reviewsCount: (map['reviewsCount'] as num?)?.toInt() ?? 0,
      isOpen: effectiveIsOpen,
      categories: categories.isEmpty ? const ['Corte'] : categories,
      aboutText: (map['aboutText'] as String? ?? '').trim().isNotEmpty
          ? (map['aboutText'] as String).trim()
          : 'Agende seu horário pelo Barber Flow.',
      weekdayHours: (map['weekdayHours'] as String? ?? '09:00 - 19:00'),
      weekendHours: (map['weekendHours'] as String? ?? 'Sáb: 09:00 - 17:00'),
      isSoloBarber: map['isSoloBarber'] as bool? ?? true,
      team: team,
      services: services,
      reviews: reviews,
      availableTimeSlots: timeSlots,
      workingHours: parsedWorkingHours,
      timeBlocks: timeBlocks,
      cancellationPolicyHours:
          (map['cancellationPolicyHours'] as num?)?.toInt() ?? 2,
      requireConfirmation: map['requireConfirmation'] as bool? ?? false,
      manualStatusOverride: manualOverride,
      manualStatusDate: manualOverrideDate,
      portfolioImages: portfolioImages,
    );
  }

  static Map<String, DayWorkingHours> _parseWorkingHours(
    dynamic rawWorkingHours,
  ) {
    if (rawWorkingHours is! Map) return const {};
    final parsed = <String, DayWorkingHours>{};
    for (final key in DayWorkingHours.orderedDayKeys) {
      final rawDay = rawWorkingHours[key];
      if (rawDay is Map) {
        final model = DayWorkingHoursModel.fromMap(
          Map<String, dynamic>.from(rawDay),
        );
        parsed[key] = DayWorkingHours(
          isOpen: model.isOpen,
          openTime: model.openTime,
          closeTime: model.closeTime,
          hasBreak: model.hasBreak,
          breakStart: model.breakStart,
          breakEnd: model.breakEnd,
        );
      }
    }
    return parsed;
  }

  static List<String> _generateTimeSlots(dynamic rawWorkingHours) {
    String openStr = '09:00';
    String closeStr = '18:00';
    bool hasBreak = false;
    String breakStartStr = '12:00';
    String breakEndStr = '13:00';

    if (rawWorkingHours is Map) {
      for (final key in const ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun']) {
        final day = rawWorkingHours[key];
        if (day is Map && day['isOpen'] == true) {
          openStr = (day['openTime'] as String?) ?? openStr;
          closeStr = (day['closeTime'] as String?) ?? closeStr;
          hasBreak = day['hasBreak'] == true;
          breakStartStr = (day['breakStart'] as String?) ?? breakStartStr;
          breakEndStr = (day['breakEnd'] as String?) ?? breakEndStr;
          break;
        }
      }
    }

    final startMinutes = _toMinutes(openStr) ?? (9 * 60);
    final endMinutes = _toMinutes(closeStr) ?? (18 * 60);
    if (endMinutes <= startMinutes) {
      return const ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00', '17:00'];
    }

    final breakStartMinutes = hasBreak ? _toMinutes(breakStartStr) : null;
    final breakEndMinutes = hasBreak ? _toMinutes(breakEndStr) : null;

    final slots = <String>[];
    for (int m = startMinutes; m < endMinutes; m += 30) {
      if (breakStartMinutes != null &&
          breakEndMinutes != null &&
          m >= breakStartMinutes &&
          m < breakEndMinutes) {
        continue;
      }
      final h = (m ~/ 60).toString().padLeft(2, '0');
      final min = (m % 60).toString().padLeft(2, '0');
      slots.add('$h:$min');
    }
    return slots;
  }

  static int? _toMinutes(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }
}
