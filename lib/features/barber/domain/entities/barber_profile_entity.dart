import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:equatable/equatable.dart';

class BarberProfileEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final String subtitle;
  final String aboutText;
  final String imageUrl;
  final String phoneNumber;
  final String address;
  final String neighborhood;
  final String city;
  final String cep;
  final double? latitude;
  final double? longitude;
  final bool isSoloBarber;
  final bool isOpen;
  final bool onboardingCompleted;
  final List<String> categories;
  final Map<String, DayWorkingHours> workingHours;
  final List<ShopServiceEntity> services;
  final List<ShopTeamMemberEntity> team;
  final List<TimeBlockEntity> timeBlocks;
  final Map<String, String> clientNotes;
  final int cancellationPolicyHours;
  final bool requireConfirmation;
  final String? manualStatusOverride;
  final String? manualStatusDate;
  final List<String> portfolioImages;
  final double rating;
  final int reviewsCount;

  const BarberProfileEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    this.subtitle = '',
    this.aboutText = '',
    this.imageUrl = '',
    this.phoneNumber = '',
    this.address = '',
    this.neighborhood = '',
    this.city = '',
    this.cep = '',
    this.latitude,
    this.longitude,
    this.isSoloBarber = true,
    this.isOpen = true,
    this.onboardingCompleted = false,
    this.categories = const ['Corte', 'Barba'],
    required this.workingHours,
    this.services = const [],
    this.team = const [],
    this.timeBlocks = const [],
    this.clientNotes = const {},
    this.cancellationPolicyHours = 2,
    this.requireConfirmation = false,
    this.manualStatusOverride,
    this.manualStatusDate,
    this.portfolioImages = const [],
    this.rating = 0.0,
    this.reviewsCount = 0,
  });

  bool isWithinWorkingHours([DateTime? now]) =>
      DayWorkingHours.isOpenAt(workingHours, now ?? DateTime.now());

  bool hasActiveManualOverride([DateTime? now]) {
    final ref = now ?? DateTime.now();
    return (manualStatusOverride == 'open' ||
            manualStatusOverride == 'closed') &&
        manualStatusDate == DayWorkingHours.dateKeyFor(ref);
  }

  bool isCurrentlyOpen([DateTime? now]) =>
      DayWorkingHours.resolveEffectiveOpenStatus(
        schedule: workingHours,
        fallbackIsOpen: isOpen,
        manualOverride: manualStatusOverride,
        manualOverrideDate: manualStatusDate,
        now: now,
      );

  String get fullAddress {
    final parts = [
      address.trim(),
      neighborhood.trim(),
      city.trim(),
    ].where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? 'Endereço não informado' : parts.join(', ');
  }

  String get operationModelLabel =>
      isSoloBarber ? 'Barbeiro Autônomo' : 'Barbearia com Equipe';

  String get todayHoursLabel {
    final key = DayWorkingHours.keyForWeekday(DateTime.now().weekday);
    final today = workingHours[key];
    if (today == null || !today.isOpen) return 'Fechado hoje';
    return today.formattedRange;
  }

  String get weekdayHoursSummary {
    const weekdayKeys = ['mon', 'tue', 'wed', 'thu', 'fri'];
    for (final key in weekdayKeys) {
      final day = workingHours[key];
      if (day != null && day.isOpen) {
        return day.formattedRange;
      }
    }
    return 'Fechado';
  }

  String get weekendHoursSummary {
    final sat = workingHours['sat'];
    final sun = workingHours['sun'];
    final parts = <String>[];
    if (sat != null && sat.isOpen) {
      parts.add('Sáb: ${sat.formattedRange}');
    }
    if (sun != null && sun.isOpen) {
      parts.add('Dom: ${sun.formattedRange}');
    }
    return parts.isEmpty ? 'Fechado' : parts.join(' | ');
  }

  BarberProfileEntity copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? subtitle,
    String? aboutText,
    String? imageUrl,
    String? phoneNumber,
    String? address,
    String? neighborhood,
    String? city,
    String? cep,
    double? latitude,
    double? longitude,
    bool? isSoloBarber,
    bool? isOpen,
    bool? onboardingCompleted,
    List<String>? categories,
    Map<String, DayWorkingHours>? workingHours,
    List<ShopServiceEntity>? services,
    List<ShopTeamMemberEntity>? team,
    List<TimeBlockEntity>? timeBlocks,
    Map<String, String>? clientNotes,
    int? cancellationPolicyHours,
    bool? requireConfirmation,
    String? manualStatusOverride,
    String? manualStatusDate,
    bool clearManualOverride = false,
    List<String>? portfolioImages,
    double? rating,
    int? reviewsCount,
  }) {
    return BarberProfileEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      aboutText: aboutText ?? this.aboutText,
      imageUrl: imageUrl ?? this.imageUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      cep: cep ?? this.cep,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isSoloBarber: isSoloBarber ?? this.isSoloBarber,
      isOpen: isOpen ?? this.isOpen,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      categories: categories ?? this.categories,
      workingHours: workingHours ?? this.workingHours,
      services: services ?? this.services,
      team: team ?? this.team,
      timeBlocks: timeBlocks ?? this.timeBlocks,
      clientNotes: clientNotes ?? this.clientNotes,
      cancellationPolicyHours:
          cancellationPolicyHours ?? this.cancellationPolicyHours,
      requireConfirmation: requireConfirmation ?? this.requireConfirmation,
      manualStatusOverride: clearManualOverride
          ? null
          : (manualStatusOverride ?? this.manualStatusOverride),
      manualStatusDate: clearManualOverride
          ? null
          : (manualStatusDate ?? this.manualStatusDate),
      portfolioImages: portfolioImages ?? this.portfolioImages,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    ownerId,
    name,
    subtitle,
    aboutText,
    imageUrl,
    phoneNumber,
    address,
    neighborhood,
    city,
    cep,
    latitude,
    longitude,
    isSoloBarber,
    isOpen,
    onboardingCompleted,
    categories,
    workingHours,
    services,
    team,
    timeBlocks,
    clientNotes,
    cancellationPolicyHours,
    requireConfirmation,
    manualStatusOverride,
    manualStatusDate,
    portfolioImages,
    rating,
    reviewsCount,
  ];
}
