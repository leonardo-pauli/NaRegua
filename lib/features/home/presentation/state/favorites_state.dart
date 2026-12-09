import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

typedef FavoritesRemoteReader = Future<Set<String>> Function(String uid);
typedef FavoritesRemoteWriter = Future<void> Function(
  String uid,
  Set<String> ids,
);

class FavoritesStore extends ValueNotifier<Set<String>> {
  FavoritesStore({
    this.remoteReader,
    this.remoteWriter,
  }) : super(const <String>{});

  static const String storageKey = 'favorite_barber_shop_ids';
  static const String _firestoreField = 'favoriteShopIds';

  @visibleForTesting
  final FavoritesRemoteReader? remoteReader;

  @visibleForTesting
  final FavoritesRemoteWriter? remoteWriter;

  String? _activeUid;
  bool _localLoaded = false;
  Future<void> _pendingPersist = Future<void>.value();

  @visibleForTesting
  Future<void> get pendingPersist => _pendingPersist;

  bool isFavorite(String barberShopId) => value.contains(barberShopId);

  Future<void> loadLocal() async {
    final prefs = await _getPrefs();
    _localLoaded = true;
    if (prefs == null) return;

    final saved = prefs.getStringList(storageKey);
    if (saved == null || saved.isEmpty) return;

    final merged = {...value, ...saved};
    if (!setEquals(value, merged)) {
      value = merged;
    }
  }

  Future<void> syncWithUser(String uid) async {
    if (uid.trim().isEmpty) return;
    _activeUid = uid;

    if (!_localLoaded) {
      await loadLocal();
    }

    try {
      final remoteIds = await _readRemote(uid);
      final merged = {...value, ...remoteIds};

      if (!setEquals(value, merged)) {
        value = merged;
      }

      await _saveLocal(merged);

      if (!setEquals(remoteIds, merged)) {
        await _writeRemote(uid, merged);
      }
    } catch (e) {
      debugPrint('Failed to sync favorites for user $uid: $e');
    }
  }

  Future<void> onUserSignedOut() async {
    // Only clear when transitioning out of an authenticated session so guest
    // favorites remain intact on initial unauthenticated startup.
    if (_activeUid == null) return;
    _activeUid = null;
    value = const <String>{};
    await _saveLocal(const <String>{});
  }

  void toggleFavorite(String barberShopId) {
    final next = Set<String>.from(value);
    if (!next.remove(barberShopId)) {
      next.add(barberShopId);
    }
    value = next;
    _pendingPersist = _persist(next);
  }

  List<BarberShop> favoriteShops(List<BarberShop> allShops) {
    return allShops.where((shop) => value.contains(shop.id)).toList();
  }

  Future<void> _persist(Set<String> ids) async {
    await _saveLocal(ids);
    final uid = _activeUid;
    if (uid != null) {
      try {
        await _writeRemote(uid, ids);
      } catch (e) {
        debugPrint('Failed to persist remote favorites: $e');
      }
    }
  }

  Future<void> _saveLocal(Set<String> ids) async {
    final prefs = await _getPrefs();
    if (prefs == null) return;
    try {
      await prefs.setStringList(storageKey, ids.toList()..sort());
    } catch (e) {
      debugPrint('Failed to save local favorites: $e');
    }
  }

  Future<SharedPreferences?> _getPrefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<Set<String>> _readRemote(String uid) async {
    if (remoteReader != null) {
      return remoteReader!(uid);
    }
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final raw = doc.data()?[_firestoreField];
    if (raw is List) {
      return raw.map((item) => item.toString()).toSet();
    }
    return const <String>{};
  }

  Future<void> _writeRemote(String uid, Set<String> ids) async {
    if (remoteWriter != null) {
      await remoteWriter!(uid, ids);
      return;
    }
    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {
        _firestoreField: ids.toList()..sort(),
      },
      SetOptions(merge: true),
    );
  }
}

final FavoritesStore favoritesStore = FavoritesStore();
