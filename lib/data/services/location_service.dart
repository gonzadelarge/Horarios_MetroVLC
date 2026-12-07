import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../core/geo.dart';

enum LocationAccess { granted, notAsked, denied, serviceOff }

/// Approximate position of the phone. Only used on the device, never sent.
abstract class LocationService {
  Future<LocationAccess> access();

  /// Shows the system dialog. Returns true when access was given.
  Future<bool> request();

  /// Position Android already has, if it is not older than [maxAge]. Instant.
  Future<GeoPoint?> lastKnown({required Duration maxAge});

  /// Fresh position, low accuracy (WiFi / cell) unless [precise]. Null after
  /// [timeout].
  Future<GeoPoint?> current({required Duration timeout, bool precise = false});

  /// Shows the system dialog if the user gave only approximate access.
  Future<void> upgradeToPrecise();
}

/// A position for a button the user is waiting on, as soon as one is good enough:
///
/// 1. A position Android got in the last [recent]: instant. Inicio locates the user on
///    start, so right after opening the app this is the usual case.
/// 2. Otherwise a precise fix and a rough one (WiFi / cell) are asked at the same time.
///    The precise one wins if it comes within [preciseWait]; after that the first one to
///    arrive is used. A GPS fix can take 10 s, a rough one about 1 s.
/// 3. Null after [timeout]; then a position up to [fallbackAge] old.
Future<GeoPoint?> quickPosition(
  LocationService location, {
  Duration recent = const Duration(minutes: 1),
  Duration preciseWait = const Duration(seconds: 3),
  Duration timeout = const Duration(seconds: 10),
  Duration fallbackAge = const Duration(minutes: 5),
}) async {
  final last = await location.lastKnown(maxAge: recent);
  if (last != null) return last;

  final precise = location.current(timeout: timeout, precise: true);
  final rough = location.current(timeout: timeout);
  final early = await precise.timeout(preciseWait, onTimeout: () => null);
  if (early != null) return early;

  final first = Completer<GeoPoint?>();
  var pending = 2;
  for (final fix in [precise, rough]) {
    fix.then((p) {
      pending--;
      if (first.isCompleted) return;
      if (p != null || pending == 0) first.complete(p);
    });
  }
  return await first.future ?? await location.lastKnown(maxAge: fallbackAge);
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationAccess> access() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationAccess.serviceOff;
    return switch (await Geolocator.checkPermission()) {
      LocationPermission.always || LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.denied => LocationAccess.notAsked,
      _ => LocationAccess.denied,
    };
  }

  @override
  Future<bool> request() async {
    final p = await Geolocator.requestPermission();
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  }

  @override
  Future<GeoPoint?> lastKnown({required Duration maxAge}) async {
    try {
      final p = await Geolocator.getLastKnownPosition();
      if (p == null || DateTime.now().difference(p.timestamp) > maxAge) return null;
      return GeoPoint(p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<GeoPoint?> current({required Duration timeout, bool precise = false}) async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: precise ? LocationAccuracy.high : LocationAccuracy.low, timeLimit: timeout),
      );
      return GeoPoint(p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> upgradeToPrecise() async {
    try {
      if (await Geolocator.getLocationAccuracy() == LocationAccuracyStatus.reduced) {
        await Geolocator.requestPermission();
      }
    } catch (_) {
      // Approximate still works.
    }
  }
}
