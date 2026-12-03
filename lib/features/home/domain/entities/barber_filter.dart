import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

class BarberFilterCriteria {
  final String? category;
  final double minRating;
  final double minDistanceKm;
  final double maxDistanceKm;
  final bool onlyOpenNow;

  const BarberFilterCriteria({
    this.category,
    this.minRating = 1.0,
    this.minDistanceKm = 0.0,
    this.maxDistanceKm = 20.0,
    this.onlyOpenNow = false,
  });

  bool get hasActiveFilters =>
      category != null ||
      minRating > 1.0 ||
      minDistanceKm > 0.0 ||
      maxDistanceKm < 20.0 ||
      onlyOpenNow;

  BarberFilterCriteria copyWith({
    String? category,
    bool clearCategory = false,
    double? minRating,
    double? minDistanceKm,
    double? maxDistanceKm,
    bool? onlyOpenNow,
  }) {
    return BarberFilterCriteria(
      category: clearCategory ? null : (category ?? this.category),
      minRating: minRating ?? this.minRating,
      minDistanceKm: minDistanceKm ?? this.minDistanceKm,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      onlyOpenNow: onlyOpenNow ?? this.onlyOpenNow,
    );
  }
}

List<BarberShop> filterBarberShops(
  List<BarberShop> shops, {
  String query = '',
  BarberFilterCriteria criteria = const BarberFilterCriteria(),
}) {
  final normalizedQuery = query.trim().toLowerCase();

  return shops.where((shop) {
    if (criteria.onlyOpenNow && !shop.isOpen) return false;
    if (shop.rating < criteria.minRating) return false;
    if (shop.distanceKm < criteria.minDistanceKm ||
        shop.distanceKm > criteria.maxDistanceKm) {
      return false;
    }
    if (criteria.category != null &&
        !shop.categories.contains(criteria.category)) {
      return false;
    }
    if (normalizedQuery.isNotEmpty) {
      final matchesName = shop.name.toLowerCase().contains(normalizedQuery);
      final matchesSubtitle =
          shop.subtitle.toLowerCase().contains(normalizedQuery);
      final matchesAddress =
          shop.address.toLowerCase().contains(normalizedQuery);
      final matchesService = shop.services.any(
        (service) => service.name.toLowerCase().contains(normalizedQuery),
      );
      if (!matchesName &&
          !matchesSubtitle &&
          !matchesAddress &&
          !matchesService) {
        return false;
      }
    }
    return true;
  }).toList();
}
