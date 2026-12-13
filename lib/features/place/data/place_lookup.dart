import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';

/// Why a one-time lookup gave no city.
enum LookupFailure { off, denied, notFound }

class PlaceLookupException implements Exception {
  PlaceLookupException(this.reason);
  final LookupFailure reason;
}

/// "Use my location once": one coarse fix, turned into a city name on the
/// phone. The coordinates never leave the device; only the city the user
/// then saves does.
abstract class PlaceLookup {
  Future<String> cityOnce();
}

class DevicePlaceLookup implements PlaceLookup {
  @override
  Future<String> cityOnce() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw PlaceLookupException(LookupFailure.off);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw PlaceLookupException(LookupFailure.denied);
    }
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final marks = await geo.Geocoding().placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      for (final m in marks) {
        final city = [m.locality, m.subAdministrativeArea, m.administrativeArea]
            .firstWhere(
              (s) => s != null && s.trim().isNotEmpty,
              orElse: () => null,
            );
        if (city != null) return city.trim();
      }
    } catch (e) {
      debugPrint('[Chingu] place lookup failed: $e');
    }
    throw PlaceLookupException(LookupFailure.notFound);
  }
}
