import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

enum BarberSortOption {
  relevance,
  nearest,
  highestRated,
  openFirst;

  String get label {
    switch (this) {
      case BarberSortOption.relevance:
        return 'Relevância';
      case BarberSortOption.nearest:
        return 'Mais próxima';
      case BarberSortOption.highestRated:
        return 'Melhor avaliada';
      case BarberSortOption.openFirst:
        return 'Abertas agora';
    }
  }
}

class BarberFilterCriteria {
  final String? category;
  final double minRating;
  final double minDistanceKm;
  final double maxDistanceKm;
  final bool onlyOpenNow;
  final BarberSortOption sortBy;

  const BarberFilterCriteria({
    this.category,
    this.minRating = 1.0,
    this.minDistanceKm = 0.0,
    this.maxDistanceKm = 20.0,
    this.onlyOpenNow = false,
    this.sortBy = BarberSortOption.relevance,
  });

  bool get hasActiveFilters =>
      category != null ||
      minRating > 1.0 ||
      minDistanceKm > 0.0 ||
      maxDistanceKm < 20.0 ||
      onlyOpenNow ||
      sortBy != BarberSortOption.relevance;

  BarberFilterCriteria copyWith({
    String? category,
    bool clearCategory = false,
    double? minRating,
    double? minDistanceKm,
    double? maxDistanceKm,
    bool? onlyOpenNow,
    BarberSortOption? sortBy,
  }) {
    return BarberFilterCriteria(
      category: clearCategory ? null : (category ?? this.category),
      minRating: minRating ?? this.minRating,
      minDistanceKm: minDistanceKm ?? this.minDistanceKm,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      onlyOpenNow: onlyOpenNow ?? this.onlyOpenNow,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

List<BarberShop> filterBarberShops(
  List<BarberShop> shops, {
  String query = '',
  BarberFilterCriteria criteria = const BarberFilterCriteria(),
}) {
  final normalizedQuery = query.trim().toLowerCase();

  final filtered = shops.where((shop) {
    if (criteria.onlyOpenNow && !shop.isCurrentlyOpen()) return false;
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

  switch (criteria.sortBy) {
    case BarberSortOption.relevance:
      break;
    case BarberSortOption.nearest:
      filtered.sort((a, b) {
        final distCmp = a.distanceKm.compareTo(b.distanceKm);
        if (distCmp != 0) return distCmp;
        return b.rating.compareTo(a.rating);
      });
    case BarberSortOption.highestRated:
      filtered.sort((a, b) {
        final ratingCmp = b.rating.compareTo(a.rating);
        if (ratingCmp != 0) return ratingCmp;
        final reviewsCmp = b.reviewsCount.compareTo(a.reviewsCount);
        if (reviewsCmp != 0) return reviewsCmp;
        return a.distanceKm.compareTo(b.distanceKm);
      });
    case BarberSortOption.openFirst:
      filtered.sort((a, b) {
        final openA = a.isCurrentlyOpen() ? 0 : 1;
        final openB = b.isCurrentlyOpen() ? 0 : 1;
        if (openA != openB) return openA.compareTo(openB);
        final distCmp = a.distanceKm.compareTo(b.distanceKm);
        if (distCmp != 0) return distCmp;
        return b.rating.compareTo(a.rating);
      });
  }

  return filtered;
}
