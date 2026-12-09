import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FavoritesStore persistence', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('loadLocal restores previously saved favorite shop IDs', () async {
      SharedPreferences.setMockInitialValues({
        FavoritesStore.storageKey: ['shop-2', 'shop-5'],
      });

      final store = FavoritesStore();
      await store.loadLocal();

      expect(store.value, {'shop-2', 'shop-5'});
      expect(store.isFavorite('shop-2'), isTrue);
      expect(store.isFavorite('shop-5'), isTrue);
    });

    test('toggleFavorite persists additions and removals to SharedPreferences',
        () async {
      final store = FavoritesStore();
      await store.loadLocal();

      store.toggleFavorite('shop-1');
      await store.pendingPersist;
      store.toggleFavorite('shop-3');
      await store.pendingPersist;

      // Simulate app restart with a brand new store instance
      final restored = FavoritesStore();
      await restored.loadLocal();
      expect(restored.value, {'shop-1', 'shop-3'});

      restored.toggleFavorite('shop-1');
      await restored.pendingPersist;

      final afterRemoval = FavoritesStore();
      await afterRemoval.loadLocal();
      expect(afterRemoval.value, {'shop-3'});
    });

    test('syncWithUser merges guest local favorites with remote favorites',
        () async {
      SharedPreferences.setMockInitialValues({
        FavoritesStore.storageKey: ['guest-shop'],
      });

      final remoteDb = <String, Set<String>>{
        'user-123': {'remote-shop'},
      };

      final store = FavoritesStore(
        remoteReader: (uid) async => remoteDb[uid] ?? const <String>{},
        remoteWriter: (uid, ids) async => remoteDb[uid] = Set<String>.from(ids),
      );

      await store.syncWithUser('user-123');

      expect(store.value, {'guest-shop', 'remote-shop'});
      expect(remoteDb['user-123'], {'guest-shop', 'remote-shop'});

      // Subsequent toggle also syncs to remote
      store.toggleFavorite('new-shop');
      await store.pendingPersist;
      expect(remoteDb['user-123'], {'guest-shop', 'remote-shop', 'new-shop'});
    });

    test('onUserSignedOut preserves guest favorites on unauthenticated start',
        () async {
      SharedPreferences.setMockInitialValues({
        FavoritesStore.storageKey: ['guest-shop'],
      });

      final store = FavoritesStore();
      await store.loadLocal();

      // App starts unauthenticated -> AuthUnauthenticated fires before any login
      await store.onUserSignedOut();

      expect(store.value, {'guest-shop'});
    });

    test('onUserSignedOut clears favorites after an authenticated session',
        () async {
      final remoteDb = <String, Set<String>>{
        'user-a': {'shop-a'},
      };

      final store = FavoritesStore(
        remoteReader: (uid) async => remoteDb[uid] ?? const <String>{},
        remoteWriter: (uid, ids) async => remoteDb[uid] = Set<String>.from(ids),
      );

      await store.syncWithUser('user-a');
      expect(store.value, {'shop-a'});

      await store.onUserSignedOut();
      expect(store.value, isEmpty);

      // Verify local cache was cleared so user-b does not inherit user-a's data
      final nextInstance = FavoritesStore();
      await nextInstance.loadLocal();
      expect(nextInstance.value, isEmpty);
    });
  });
}
