import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/map_reader.dart';
import 'package:nhap/domain/models/operational_status.dart';

void main() {
  MapReader reader(Object? value) => MapReader({'field': value}, 'Test');

  test('reads whole and decimal numbers as either type', () {
    expect(reader(50).decimal('field'), 50.0);
    expect(reader(50.0).integer('field'), 50);
  });

  test('reads maps with untyped keys, as platform channels return them', () {
    final value = <Object?, Object?>{'01': 'OPEN'};

    expect(reader(value).stringMap('field'), {'01': 'OPEN'});
    expect(reader([value]).mapList('field'), [
      {'01': 'OPEN'},
    ]);
    expect(reader(value).enumMap('field', OperationalStatus.values), {
      '01': OperationalStatus.open,
    });
  });

  test('rejects values of the wrong type', () {
    final reads = <void Function()>[
      () => reader(1).string('field'),
      () => reader(1).stringOrNull('field'),
      () => reader('true').boolean('field'),
      () => reader('1').integer('field'),
      () => reader('1').decimal('field'),
      () => reader('not a date').date('field'),
      () => reader(1).dateOrNull('field'),
      () => reader('open').enumValue('field', OperationalStatus.values),
      () => reader([1]).stringList('field'),
      () => reader(['a']).mapList('field'),
      () => reader({'a': 1}).stringMap('field'),
      () => reader({1: 'a'}).stringMap('field'),
      () => reader({'a': 'X'}).enumMap('field', OperationalStatus.values),
    ];

    for (final read in reads) {
      expect(read, throwsFormatException);
    }
  });

  test('error messages never contain the value', () {
    expect(
      () => reader('private').enumValue('field', OperationalStatus.values),
      throwsA(
        isA<FormatException>().having(
          (e) => e.toString(),
          'text',
          allOf(contains('field'), isNot(contains('private'))),
        ),
      ),
    );
  });
}
