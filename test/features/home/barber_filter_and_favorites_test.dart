import 'package:barber_flow/features/home/domain/entities/barber_filter.dart';
import 'package:barber_flow/features/home/domain/entities/mock_barber_data.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('filterBarberShops', () {
    test('filters by text query across name, address, and services', () {
      final byName = filterBarberShops(mockBarberShops, query: 'vintage');
      expect(byName.length, 1);
      expect(byName.first.id, '2');

      final byAddress = filterBarberShops(mockBarberShops, query: 'moema');
      expect(byAddress.length, 1);
      expect(byAddress.first.id, '4');
    });

    test('filters by category, minimum rating, distance, and open status', () {
      final openOnly = filterBarberShops(
        mockBarberShops,
        criteria: const BarberFilterCriteria(onlyOpenNow: true),
      );
      expect(openOnly.every((shop) => shop.isOpen), isTrue);
      expect(openOnly.length, 4);

      final treatmentAndClose = filterBarberShops(
        mockBarberShops,
        criteria: const BarberFilterCriteria(
          category: 'Tratamento',
          minRating: 4.8,
          maxDistanceKm: 3.0,
        ),
      );
      expect(treatmentAndClose.map((s) => s.id), containsAll(['1', '3']));
      expect(treatmentAndClose.length, 2);
    });
  });

  group('FavoritesStore', () {
    test('toggles favorites and resolves favorite barbershops', () {
      final store = FavoritesStore();
      expect(store.isFavorite('1'), isFalse);

      store.toggleFavorite('1');
      store.toggleFavorite('3');
      expect(store.isFavorite('1'), isTrue);
      expect(
        store.favoriteShops(mockBarberShops).map((s) => s.id),
        containsAll(['1', '3']),
      );

      store.toggleFavorite('1');
      expect(store.isFavorite('1'), isFalse);
      expect(store.favoriteShops(mockBarberShops).length, 1);
    });
  });
}
