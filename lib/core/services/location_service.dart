import 'dart:convert';
import 'dart:math';

import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class UserLocation {
  final double latitude;
  final double longitude;
  final String cityLabel;

  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.cityLabel,
  });
}

class CepAddress {
  final String cep;
  final String street;
  final String neighborhood;
  final String city;
  final String uf;

  const CepAddress({
    required this.cep,
    required this.street,
    required this.neighborhood,
    required this.city,
    required this.uf,
  });

  String get cityWithUf =>
      uf.isNotEmpty ? '$city - $uf' : city;
}

class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();

  final ValueNotifier<UserLocation?> currentLocation =
      ValueNotifier<UserLocation?>(null);
  final ValueNotifier<String> displayLocation = ValueNotifier<String>(
    'São Paulo, SP',
  );

  bool _hasAttemptedInitialFetch = false;

  static double distanceKmBetween({
    required double lat1,
    required double lng1,
    required double lat2,
    required double lng2,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degToRad(double deg) => deg * (pi / 180.0);

  static String formatDistance(double km) {
    if (km < 1.0) {
      final meters = (km * 1000).round();
      return '$meters m';
    }
    if (km < 10.0) {
      return '${km.toStringAsFixed(1)} km';
    }
    return '${km.round()} km';
  }

  static List<BarberShop> applyRealDistances(
    List<BarberShop> shops,
    UserLocation? userLoc,
  ) {
    if (userLoc == null) return shops;

    final enriched = shops.map((shop) {
      if (shop.latitude == null || shop.longitude == null) return shop;
      final km = distanceKmBetween(
        lat1: userLoc.latitude,
        lng1: userLoc.longitude,
        lat2: shop.latitude!,
        lng2: shop.longitude!,
      );
      return shop.copyWithDistance(
        distanceKm: km,
        distance: formatDistance(km),
      );
    }).toList();

    enriched.sort((a, b) {
      final aHasCoords = a.latitude != null && a.longitude != null;
      final bHasCoords = b.latitude != null && b.longitude != null;
      if (aHasCoords && !bHasCoords) return -1;
      if (!aHasCoords && bHasCoords) return 1;
      return a.distanceKm.compareTo(b.distanceKm);
    });

    return enriched;
  }

  static Future<CepAddress?> fetchAddressByCep(
    String cep, {
    http.Client? client,
  }) async {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) return null;

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final uri = Uri.https('viacep.com.br', '/ws/$digits/json/');
      final response = await httpClient
          .get(uri)
          .timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) return null;
      if (data['erro'] == true || data['erro'] == 'true') return null;

      return CepAddress(
        cep: (data['cep'] as String? ?? cep).trim(),
        street: (data['logradouro'] as String? ?? '').trim(),
        neighborhood: (data['bairro'] as String? ?? '').trim(),
        city: (data['localidade'] as String? ?? '').trim(),
        uf: (data['uf'] as String? ?? '').trim(),
      );
    } catch (_) {
      return null;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  Future<UserLocation?> fetchInitialLocationOnce() async {
    if (_hasAttemptedInitialFetch) return currentLocation.value;
    _hasAttemptedInitialFetch = true;
    return requestAndFetchCurrentLocation();
  }

  Future<UserLocation?> requestAndFetchCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      final label = await reverseGeocodeLabel(
        position.latitude,
        position.longitude,
      );

      final resolved = UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        cityLabel: label ?? displayLocation.value,
      );
      currentLocation.value = resolved;
      displayLocation.value = resolved.cityLabel;
      return resolved;
    } catch (e) {
      debugPrint('LocationService.requestAndFetchCurrentLocation error: $e');
      return null;
    }
  }

  /// Parses an OpenStreetMap Nominatim `/search` JSON response body.
  static ({double latitude, double longitude})? parseNominatimSearchResponse(
    String responseBody,
  ) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is! List || decoded.isEmpty) return null;
      final first = decoded.first;
      if (first is! Map) return null;
      final lat = double.tryParse(first['lat']?.toString() ?? '');
      final lon = double.tryParse(first['lon']?.toString() ?? '');
      if (lat == null || lon == null) return null;
      return (latitude: lat, longitude: lon);
    } catch (_) {
      return null;
    }
  }

  /// Parses an OpenStreetMap Nominatim `/reverse` JSON response body into a
  /// concise `Neighborhood, City` or `City, State` label.
  static String? parseNominatimReverseResponse(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is! Map) return null;
      final address = decoded['address'];
      if (address is! Map) return null;

      final neighborhood =
          (address['suburb'] ??
                  address['neighbourhood'] ??
                  address['quarter'] ??
                  '')
              .toString()
              .trim();
      final city =
          (address['city'] ??
                  address['town'] ??
                  address['village'] ??
                  address['municipality'] ??
                  '')
              .toString()
              .trim();
      final state = (address['state'] ?? '').toString().trim();

      if (neighborhood.isNotEmpty && city.isNotEmpty) {
        return '$neighborhood, $city';
      }
      if (city.isNotEmpty && state.isNotEmpty) {
        return '$city, $state';
      }
      if (city.isNotEmpty) return city;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> reverseGeocodeLabel(
    double lat,
    double lng, {
    http.Client? client,
  }) async {
    if (!PlatformCapabilities.supportsNativeGeocoding) {
      final httpClient = client ?? http.Client();
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
          'format': 'json',
          'lat': lat.toString(),
          'lon': lng.toString(),
          'accept-language': 'pt-BR',
        });
        final response = await httpClient
            .get(uri, headers: const {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 6));
        if (response.statusCode != 200) return null;
        return parseNominatimReverseResponse(response.body);
      } catch (_) {
        return null;
      } finally {
        if (client == null) httpClient.close();
      }
    }

    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return null;
      final place = placemarks.first;
      final neighborhood = (place.subLocality ?? '').trim();
      final city = (place.locality ?? place.subAdministrativeArea ?? '').trim();
      final state = (place.administrativeArea ?? '').trim();

      if (neighborhood.isNotEmpty && city.isNotEmpty) {
        return '$neighborhood, $city';
      }
      if (city.isNotEmpty && state.isNotEmpty) {
        return '$city, $state';
      }
      if (city.isNotEmpty) return city;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<({double latitude, double longitude})?> geocodeAddress(
    String fullAddress, {
    http.Client? client,
  }) async {
    final trimmed = fullAddress.trim();
    if (trimmed.isEmpty) return null;

    if (!PlatformCapabilities.supportsNativeGeocoding) {
      final httpClient = client ?? http.Client();
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'format': 'json',
          'q': trimmed,
          'limit': '1',
        });
        final response = await httpClient
            .get(uri, headers: const {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 6));
        if (response.statusCode != 200) return null;
        return parseNominatimSearchResponse(response.body);
      } catch (_) {
        return null;
      } finally {
        if (client == null) httpClient.close();
      }
    }

    try {
      final locations = await Geocoding().locationFromAddress(trimmed);
      if (locations.isEmpty) return null;
      return (
        latitude: locations.first.latitude,
        longitude: locations.first.longitude,
      );
    } catch (_) {
      return null;
    }
  }

  void setManualCity(String city) {
    final trimmed = city.trim();
    if (trimmed.isNotEmpty) {
      displayLocation.value = trimmed;
    }
  }
}
