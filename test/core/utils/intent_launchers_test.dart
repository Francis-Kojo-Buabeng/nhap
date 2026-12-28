import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/domain/models/coordinates.dart';

void main() {
  test('phone and directions links', () {
    expect('${phoneLink('193')}', 'tel:193');
    final link = directionsLink(
      const Coordinates(latitude: 6.686, longitude: -1.5738),
    );
    expect('$link', startsWith('https://www.google.com/maps/dir/?api=1&'));
    expect(link.queryParameters['destination'], '6.686,-1.5738');
  });
}
