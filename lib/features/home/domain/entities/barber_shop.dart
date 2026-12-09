import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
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
  final List<TimeBlockEntity> timeBlocks;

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
    this.timeBlocks = const [],
  });
}
