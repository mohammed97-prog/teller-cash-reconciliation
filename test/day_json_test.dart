import 'package:teller_cash_reconciliation/src/day_json.dart';
import 'package:teller_cash_reconciliation/src/drawer.dart';
import 'package:test/test.dart';

void main() {
  final day = [
    DrawerDay(
      teller: 'Amal',
      date: DateTime(2027, 1, 2),
      openingFloat: 1000,
      movements: const [500, -200],
      count: const [
        Denomination(value: 100, count: 13),
        Denomination(value: 0.5, count: 4),
      ],
      note: 'counted twice',
    ),
    DrawerDay(
      teller: 'Omar',
      date: DateTime(2027, 1, 2),
      openingFloat: 2000,
      movements: const [-1200],
    ),
  ];

  test('a day survives the round trip through JSON', () {
    final back = decodeDay(encodeDay(day))!;
    expect(back.length, 2);
    expect(back[0].teller, 'Amal');
    expect(back[0].expected, 1300);
    expect(back[0].counted, 1302);
    expect(back[0].difference, 2);
    expect(back[0].note, 'counted twice');
    expect(back[1].isCounted, isFalse);
    expect(back[1].expected, 800);
  });

  test('text that is not a day is dropped rather than half loaded', () {
    expect(decodeDay('not json'), isNull);
    expect(decodeDay('{"a": 1}'), isNull);
  });
}
