import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'barber_service.dart';
import 'barber_review.dart';
import 'team_member.dart';

class BarberShop {
  final String id;
  final String name;
  final String subtitle;
  final String imageUrl;
  final String address;
  final String distance;
  final double distanceKm;
  final String phoneNumber;
  final double? latitude;
  final double? longitude;
  final double rating;
  final int reviewsCount;
  final bool isOpen;
  final List<String> categories;
  final String aboutText;
  final String weekdayHours;
  final String weekendHours;
  final bool isSoloBarber;
  final List<TeamMember> team;
  final List<BarberService> services;
  final List<BarberReview> reviews;
  final List<String> availableTimeSlots;
  final Map<String, DayWorkingHours> workingHours;
  final List<TimeBlockEntity> timeBlocks;
  final int cancellationPolicyHours;
  final bool requireConfirmation;
  final String? manualStatusOverride;
  final String? manualStatusDate;
  final List<String> portfolioImages;

  const BarberShop({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    required this.address,
    required this.distance,
    this.distanceKm = 2.0,
    this.phoneNumber = '',
    this.latitude,
    this.longitude,
    required this.rating,
    required this.reviewsCount,
    required this.isOpen,
    this.categories = const ['Corte básico'],
    required this.aboutText,
    required this.weekdayHours,
    required this.weekendHours,
    required this.isSoloBarber,
    required this.team,
    required this.services,
    required this.reviews,
    required this.availableTimeSlots,
    this.workingHours = const {},
    this.timeBlocks = const [],
    this.cancellationPolicyHours = 2,
    this.requireConfirmation = false,
    this.manualStatusOverride,
    this.manualStatusDate,
    this.portfolioImages = const [],
  });

  bool isCurrentlyOpen([DateTime? now]) =>
      DayWorkingHours.resolveEffectiveOpenStatus(
        schedule: workingHours,
        fallbackIsOpen: isOpen,
        manualOverride: manualStatusOverride,
        manualOverrideDate: manualStatusDate,
        now: now,
      );

  bool isOpenOnDate(DateTime date) {
    if (workingHours.isEmpty) return availableTimeSlots.isNotEmpty;
    final key = DayWorkingHours.keyForWeekday(date.weekday);
    return workingHours[key]?.isOpen ?? false;
  }

  BarberShop copyWithDistance({
    required double distanceKm,
    required String distance,
  }) {
    return BarberShop(
      id: id,
      name: name,
      subtitle: subtitle,
      imageUrl: imageUrl,
      address: address,
      distance: distance,
      distanceKm: distanceKm,
      phoneNumber: phoneNumber,
      latitude: latitude,
      longitude: longitude,
      rating: rating,
      reviewsCount: reviewsCount,
      isOpen: isOpen,
      categories: categories,
      aboutText: aboutText,
      weekdayHours: weekdayHours,
      weekendHours: weekendHours,
      isSoloBarber: isSoloBarber,
      team: team,
      services: services,
      reviews: reviews,
      availableTimeSlots: availableTimeSlots,
      workingHours: workingHours,
      timeBlocks: timeBlocks,
      cancellationPolicyHours: cancellationPolicyHours,
      requireConfirmation: requireConfirmation,
      manualStatusOverride: manualStatusOverride,
      manualStatusDate: manualStatusDate,
      portfolioImages: portfolioImages,
    );
  }

  List<String> slotsForDate(DateTime date, {int intervalMinutes = 30}) {
    if (workingHours.isEmpty) return availableTimeSlots;
    final key = DayWorkingHours.keyForWeekday(date.weekday);
    final day = workingHours[key];
    if (day == null || !day.isOpen) return const [];

    final startMinutes = _toMinutes(day.openTime);
    final endMinutes = _toMinutes(day.closeTime);
    if (startMinutes == null ||
        endMinutes == null ||
        endMinutes <= startMinutes) {
      return const [];
    }

    final breakStart = day.hasBreak ? _toMinutes(day.breakStart) : null;
    final breakEnd = day.hasBreak ? _toMinutes(day.breakEnd) : null;

    final slots = <String>[];
    for (int m = startMinutes; m < endMinutes; m += intervalMinutes) {
      if (breakStart != null &&
          breakEnd != null &&
          m >= breakStart &&
          m < breakEnd) {
        continue;
      }
      final h = (m ~/ 60).toString().padLeft(2, '0');
      final min = (m % 60).toString().padLeft(2, '0');
      slots.add('$h:$min');
    }
    return slots;
  }

  static int? _toMinutes(String value) {
    final parts = value.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59) return null;
    return h * 60 + m;
  }
}
