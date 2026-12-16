import 'package:barber_flow/features/barber/data/models/shop_service_model.dart';
import 'package:barber_flow/features/barber/data/models/shop_team_member_model.dart';
import 'package:barber_flow/features/barber/data/models/time_block_model.dart';
import 'package:barber_flow/features/barber/data/models/working_hours_model.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';

class BarberProfileModel extends BarberProfileEntity {
  const BarberProfileModel({
    required super.id,
    required super.ownerId,
    required super.name,
    super.subtitle,
    super.aboutText,
    super.imageUrl,
    super.phoneNumber,
    super.address,
    super.neighborhood,
    super.city,
    super.cep,
    super.latitude,
    super.longitude,
    super.isSoloBarber,
    super.isOpen,
    super.onboardingCompleted,
    super.categories,
    required super.workingHours,
    super.services,
    super.team,
    super.timeBlocks,
    super.clientNotes,
    super.cancellationPolicyHours,
    super.requireConfirmation,
    super.manualStatusOverride,
    super.manualStatusDate,
    super.portfolioImages,
    super.rating,
    super.reviewsCount,
  });

  factory BarberProfileModel.fromEntity(BarberProfileEntity entity) {
    return BarberProfileModel(
      id: entity.id,
      ownerId: entity.ownerId,
      name: entity.name,
      subtitle: entity.subtitle,
      aboutText: entity.aboutText,
      imageUrl: entity.imageUrl,
      phoneNumber: entity.phoneNumber,
      address: entity.address,
      neighborhood: entity.neighborhood,
      city: entity.city,
      cep: entity.cep,
      latitude: entity.latitude,
      longitude: entity.longitude,
      isSoloBarber: entity.isSoloBarber,
      isOpen: entity.isOpen,
      onboardingCompleted: entity.onboardingCompleted,
      categories: entity.categories,
      workingHours: entity.workingHours,
      services: entity.services,
      team: entity.team,
      timeBlocks: entity.timeBlocks,
      clientNotes: entity.clientNotes,
      cancellationPolicyHours: entity.cancellationPolicyHours,
      requireConfirmation: entity.requireConfirmation,
      manualStatusOverride: entity.manualStatusOverride,
      manualStatusDate: entity.manualStatusDate,
      portfolioImages: entity.portfolioImages,
      rating: entity.rating,
      reviewsCount: entity.reviewsCount,
    );
  }

  factory BarberProfileModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final defaults = DayWorkingHours.defaultSchedule();
    final rawHours = map['workingHours'];
    final parsedHours = <String, DayWorkingHours>{};

    for (final key in DayWorkingHours.orderedDayKeys) {
      if (rawHours is Map && rawHours[key] is Map) {
        final model = DayWorkingHoursModel.fromMap(
          Map<String, dynamic>.from(rawHours[key] as Map),
        );
        parsedHours[key] = DayWorkingHours(
          isOpen: model.isOpen,
          openTime: model.openTime,
          closeTime: model.closeTime,
          hasBreak: model.hasBreak,
          breakStart: model.breakStart,
          breakEnd: model.breakEnd,
        );
      } else {
        parsedHours[key] = defaults[key]!;
      }
    }

    final rawCategories = map['categories'];
    final categories = rawCategories is List
        ? rawCategories
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>['Corte', 'Barba'];

    final rawServices = map['services'];
    final services = rawServices is List
        ? rawServices
            .whereType<Map>()
            .map(
              (item) => ShopServiceModel.entityFromMap(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList()
        : const <ShopServiceEntity>[];

    final rawTeam = map['team'];
    final team = rawTeam is List
        ? rawTeam
            .whereType<Map>()
            .map(
              (item) => ShopTeamMemberModel.entityFromMap(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList()
        : const <ShopTeamMemberEntity>[];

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

    final rawClientNotes = map['clientNotes'];
    final clientNotes = <String, String>{};
    if (rawClientNotes is Map) {
      rawClientNotes.forEach((key, value) {
        final k = key.toString().trim();
        final v = value?.toString().trim() ?? '';
        if (k.isNotEmpty && v.isNotEmpty) {
          clientNotes[k] = v;
        }
      });
    }

    final rawPortfolio = map['portfolioImages'];
    final portfolioImages = rawPortfolio is List
        ? rawPortfolio
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .take(6)
            .toList()
        : const <String>[];

    final resolvedId =
        (map['id'] as String?) ?? documentId ?? (map['ownerId'] as String? ?? '');
    final resolvedOwnerId = (map['ownerId'] as String?) ?? resolvedId;

    return BarberProfileModel(
      id: resolvedId,
      ownerId: resolvedOwnerId,
      name: map['name'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      aboutText: map['aboutText'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String? ?? '',
      address: map['address'] as String? ?? '',
      neighborhood: map['neighborhood'] as String? ?? '',
      city: map['city'] as String? ?? '',
      cep: map['cep'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isSoloBarber: map['isSoloBarber'] as bool? ?? true,
      isOpen: map['isOpen'] as bool? ?? true,
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      categories: categories.isEmpty ? const ['Corte'] : categories,
      workingHours: parsedHours,
      services: services,
      team: team,
      timeBlocks: timeBlocks,
      clientNotes: clientNotes,
      cancellationPolicyHours:
          (map['cancellationPolicyHours'] as num?)?.toInt() ?? 2,
      requireConfirmation: map['requireConfirmation'] as bool? ?? false,
      manualStatusOverride: map['manualStatusOverride'] as String?,
      manualStatusDate: map['manualStatusDate'] as String?,
      portfolioImages: portfolioImages,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (map['reviewsCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    final serializedHours = <String, dynamic>{};
    for (final key in DayWorkingHours.orderedDayKeys) {
      final day =
          workingHours[key] ?? DayWorkingHours.defaultSchedule()[key]!;
      serializedHours[key] = DayWorkingHoursModel.fromEntity(day).toMap();
    }

    return {
      'id': id,
      'ownerId': ownerId,
      'name': name.trim(),
      'subtitle': subtitle.trim(),
      'aboutText': aboutText.trim(),
      'imageUrl': imageUrl.trim(),
      'phoneNumber': phoneNumber.trim(),
      'address': address.trim(),
      'neighborhood': neighborhood.trim(),
      'city': city.trim(),
      'cep': cep.trim(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'isSoloBarber': isSoloBarber,
      'isOpen': isOpen,
      'onboardingCompleted': onboardingCompleted,
      'categories': categories,
      'workingHours': serializedHours,
      'services': services
          .map((s) => ShopServiceModel.fromEntity(s).toMap())
          .toList(),
      'team': team
          .map((m) => ShopTeamMemberModel.fromEntity(m).toMap())
          .toList(),
      'timeBlocks': timeBlocks
          .map((b) => TimeBlockModel.fromEntity(b).toMap())
          .toList(),
      'clientNotes': clientNotes,
      'cancellationPolicyHours': cancellationPolicyHours,
      'requireConfirmation': requireConfirmation,
      'manualStatusOverride': manualStatusOverride,
      'manualStatusDate': manualStatusDate,
      'portfolioImages': portfolioImages,
      'weekdayHours': weekdayHoursSummary,
      'weekendHours': weekendHoursSummary,
      'rating': rating,
      'reviewsCount': reviewsCount,
    };
  }
}
