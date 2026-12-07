import 'package:horarios_metro_vlc/core/geo.dart';
import 'package:horarios_metro_vlc/data/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers after set delays, as a phone would.
class _Scripted implements LocationService {
  _Scripted({
    this.recent,
    this.old,
    this.precise,
    this.rough,
    this.preciseAfter = Duration.zero,
  });

  final GeoPoint? recent;
  final GeoPoint? old;
  final GeoPoint? precise;
  final GeoPoint? rough;
  final Duration preciseAfter;
  final asked = <String>[];

  @override
  Future<GeoPoint?> lastKnown({required Duration maxAge}) async =>
      maxAge <= const Duration(minutes: 1) ? recent : (recent ?? old);

  @override
  Future<GeoPoint?> current({required Duration timeout, bool precise = false}) {
    asked.add(precise ? 'precise' : 'rough');
    return Future.delayed(precise ? preciseAfter : Duration.zero, () => precise ? this.precise : rough);
  }

  @override
  Future<LocationAccess> access() async => LocationAccess.granted;

  @override
  Future<bool> request() async => true;

  @override
  Future<void> upgradeToPrecise() async {}
}

void main() {
  const a = GeoPoint(39.47, -0.37);
  const b = GeoPoint(39.48, -0.36);
  const c = GeoPoint(39.49, -0.35);
  const wait = Duration(milliseconds: 50);

  Future<GeoPoint?> run(_Scripted l) => quickPosition(l, preciseWait: wait, timeout: const Duration(seconds: 1));

  test('a recent position answers at once, with no new fix', () async {
    final l = _Scripted(recent: a, precise: b, rough: c);
    expect(await run(l), a);
    expect(l.asked, isEmpty);
  });

  test('a precise fix in time wins over a rough one', () async {
    final l = _Scripted(precise: b, rough: c, preciseAfter: const Duration(milliseconds: 10));
    expect(await run(l), b);
    expect(l.asked, containsAll(['precise', 'rough']));
  });

  test('a slow precise fix gives way to the rough one', () async {
    final l = _Scripted(precise: b, rough: c, preciseAfter: const Duration(milliseconds: 500));
    final watch = Stopwatch()..start();
    expect(await run(l), c);
    expect(watch.elapsed, lessThan(const Duration(milliseconds: 400)));
  });

  test('without any fix, an older position', () async {
    expect(await run(_Scripted(old: a)), a);
    expect(await run(_Scripted()), isNull);
  });

  test('a missing rough fix waits for the precise one', () async {
    final l = _Scripted(precise: b, preciseAfter: const Duration(milliseconds: 150));
    expect(await run(l), b);
  });
}
