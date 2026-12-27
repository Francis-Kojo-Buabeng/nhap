import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/utils/haversine_calculator.dart';
import 'package:nhap/domain/models/coordinates.dart';

Coordinates _at(double latitude, double longitude) =>
    Coordinates(latitude: latitude, longitude: longitude);

void main() {
  test('the same place is 0 km away', () {
    expect(haversineKm(_at(6.686, -1.5738), _at(6.686, -1.5738)), 0);
  });

  test('one degree of latitude is a 360th of the way round the Earth', () {
    expect(haversineKm(_at(0, 0), _at(1, 0)), closeTo(111.195, 0.001));
  });

  test('one degree of longitude is half as long at 60 degrees north', () {
    expect(haversineKm(_at(60, 0), _at(60, 1)), closeTo(55.6, 0.01));
  });

  test('London to Paris is about 344 km', () {
    expect(
      haversineKm(_at(51.5074, -0.1278), _at(48.8566, 2.3522)),
      closeTo(343.6, 0.5),
    );
  });

  test('works across the Greenwich line, which passes through Ghana', () {
    expect(haversineKm(_at(0, -0.5), _at(0, 0.5)), closeTo(111.195, 0.001));
  });

  test('works across the 180 degree line', () {
    expect(haversineKm(_at(0, 179.5), _at(0, -179.5)), closeTo(111.195, 0.001));
  });

  test('opposite sides of the Earth give half its circumference', () {
    expect(haversineKm(_at(0, 0), _at(0, 180)), closeTo(20015.1, 0.1));
  });

  test('is the same in both directions', () {
    final knust = _at(6.686, -1.5738);
    final prestea = _at(5.433, -2.143);
    expect(
      haversineKm(knust, prestea),
      closeTo(haversineKm(prestea, knust), 1e-9),
    );
  });
}
