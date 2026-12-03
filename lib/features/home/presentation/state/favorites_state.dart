import 'package:flutter/foundation.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

class FavoritesStore extends ValueNotifier<Set<String>> {
  FavoritesStore() : super(const <String>{});

  bool isFavorite(String barberShopId) => value.contains(barberShopId);

  void toggleFavorite(String barberShopId) {
    final next = Set<String>.from(value);
    if (!next.remove(barberShopId)) {
      next.add(barberShopId);
    }
    value = next;
  }

  List<BarberShop> favoriteShops(List<BarberShop> allShops) {
    return allShops.where((shop) => value.contains(shop.id)).toList();
  }
}

final FavoritesStore favoritesStore = FavoritesStore();
