import 'package:teller_cash_reconciliation/src/drawer.dart';
import 'package:test/test.dart';

void main() {
  DrawerDay drawer({
    double openingFloat = 1000,
    List<double> movements = const [500, -200],
    List<Denomination>? count,
    String? signedOffBy,
    String? note,
  }) =>
      DrawerDay(
        teller: 'Amal',
        date: DateTime(2026, 12, 27),
        openingFloat: openingFloat,
        movements: movements,
        count: count,
        signedOffBy: signedOffBy,
        note: note,
      );

  test('the expected figure is the float plus receipts less payments', () {
    expect(drawer().expected, 1300);
  });

  test('the counted figure is the count times the value of each line', () {
    final count = [
      const Denomination(value: 200, count: 5),
      const Denomination(value: 50, count: 6),
    ];
    expect(countedTotal(count), 1300);
  });

  test('a short drawer has a negative difference', () {
    final d = drawer(count: [const Denomination(value: 100, count: 12)]);
    expect(d.counted, 1200);
    expect(d.difference, -100);
  });

  test('an over drawer has a positive difference', () {
    final d = drawer(count: [const Denomination(value: 100, count: 14)]);
    expect(d.difference, 100);
  });

  test('an open drawer has no counted figure and no difference', () {
    final d = drawer();
    expect(d.isCounted, isFalse);
    expect(d.counted, isNull);
    expect(d.difference, isNull);
    expect(d.canSignOff(10), isFalse);
  });

  test('a drawer inside the tolerance signs off without a note', () {
    final d = drawer(count: [const Denomination(value: 100, count: 13)]);
    expect(d.withinTolerance(10), isTrue);
    expect(d.canSignOff(10), isTrue);
    expect(d.signOff('Head teller', 10).isSignedOff, isTrue);
  });

  test('a drawer outside the tolerance needs a note first', () {
    final d = drawer(count: [const Denomination(value: 100, count: 12)]);
    expect(d.canSignOff(10), isFalse);
    final explained = drawer(
      count: [const Denomination(value: 100, count: 12)],
      note: 'short, counting again in the morning',
    );
    expect(explained.canSignOff(10), isTrue);
    expect(explained.signOff('Head teller', 10).isSignedOff, isTrue);
  });

  test('a signed off drawer cannot be signed off again', () {
    final d = drawer(
      count: [const Denomination(value: 100, count: 13)],
      signedOffBy: 'Head teller',
    );
    expect(d.canSignOff(10), isFalse);
    expect(d.signOff('Branch manager', 10).signedOffBy, 'Head teller');
  });

  test('the branch adds the differences up, over and short cancelling', () {
    final branch = BranchDay(drawers: [
      drawer(count: [const Denomination(value: 100, count: 14)]),
      drawer(count: [const Denomination(value: 100, count: 12)]),
    ]);
    expect(branch.totalDifference, 0);
  });

  test('the branch counts the drawers still open and those needing a note', () {
    final branch = BranchDay(drawers: [
      drawer(count: [const Denomination(value: 100, count: 13)]),
      drawer(count: [const Denomination(value: 100, count: 10)]),
      drawer(),
    ]);
    expect(branch.countedCount, 2);
    expect(branch.open.length, 3);
    expect(branch.needingNote(10).length, 1);
    final after = BranchDay(drawers: [
      drawer(count: [const Denomination(value: 100, count: 13)], signedOffBy: 'H'),
      drawer(count: [const Denomination(value: 100, count: 10)]),
      drawer(),
    ]);
    expect(after.signedOff.length, 1);
    expect(after.open.length, 2);
  });
}
