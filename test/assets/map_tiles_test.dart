import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/features/sos/map_areas.dart';

/// The standard web map formula: which tile a place falls in.
int _column(double longitude, int zoom) =>
    ((longitude + 180) / 360 * pow(2, zoom)).floor();

int _row(double latitude, int zoom) {
  final angle = latitude * pi / 180;
  return ((1 - log(tan(angle) + 1 / cos(angle)) / pi) / 2 * pow(2, zoom))
      .floor();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final files = {
    for (final file in Directory('assets/tiles').listSync().cast<File>())
      file.uri.pathSegments.last: file.lengthSync(),
  };

  test('every tile the map can ask for is there, and no others', () {
    final expected = <String>{
      for (final area in [ghanaArea, ...townAreas])
        for (var z = area.minZoom; z <= area.maxZoom; z++)
          for (
            var x = _column(area.bounds.west, z);
            x <= _column(area.bounds.east, z);
            x++
          )
            for (
              var y = _row(area.bounds.north, z);
              y <= _row(area.bounds.south, z);
              y++
            )
              '${z}_${x}_$y.webp',
    };
    expect(files.keys.toSet(), expected);
  });

  test('the map stays small', () {
    final total = files.values.reduce((a, b) => a + b);
    expect(total, lessThan(10 * 1024 * 1024));
  });

  test('tiles are listed in pubspec.yaml', () async {
    final tile = await rootBundle.load('assets/tiles/${files.keys.first}');
    expect(tile.lengthInBytes, greaterThan(0));
  });
}
