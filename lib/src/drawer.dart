/// The cash rules of a teller drawer: what should be in it, what was counted,
/// and whether the two agree closely enough to sign the day off.

/// A note or coin as the teller counts it: what it is worth and how many.
class Denomination {
  const Denomination({required this.value, required this.count});

  final double value;
  final int count;

  double get amount => round2(value * count);
}

/// The denominations a branch counts, largest first. A count is entered against
/// each of these, and anything not on the list is not a drawer count.
const List<double> branchDenominations = [
  200.0,
  100.0,
  50.0,
  20.0,
  10.0,
  5.0,
  1.0,
  0.5,
  0.25,
];

/// What the counted denominations come to.
double countedTotal(Iterable<Denomination> count) =>
    round2(count.fold(0.0, (sum, d) => sum + d.amount));

/// One teller's drawer for one day.
///
/// The expected figure is the float the drawer started with plus every receipt
/// and less every payment posted to it, so it is what the system says should be
/// in the drawer when the teller stops. The counted figure is the count the
/// teller enters. The difference is counted less expected: positive is over,
/// negative is short, and both have to be explained.
class DrawerDay {
  const DrawerDay({
    required this.teller,
    required this.date,
    required this.openingFloat,
    this.movements = const [],
    this.count,
    this.signedOffBy,
    this.note,
  });

  final String teller;
  final DateTime date;

  /// The cash the drawer started the shift with.
  final double openingFloat;

  /// Receipts as positive amounts and payments as negative ones, in the order
  /// they were posted.
  final List<double> movements;

  /// The count, once the teller has entered it. Null while the drawer is open.
  final List<Denomination>? count;

  /// Who signed the day off, or null while it is still open.
  final String? signedOffBy;

  /// What the teller wrote to explain a difference.
  final String? note;

  double get expected =>
      round2(openingFloat + movements.fold(0.0, (sum, m) => sum + m));

  bool get isCounted => count != null;

  bool get isSignedOff => signedOffBy != null;

  double? get counted => count == null ? null : countedTotal(count!);

  /// Counted less expected: positive is over, negative is short.
  double? get difference =>
      counted == null ? null : round2(counted! - expected);

  /// Whether the difference is inside the tolerance the branch allows.
  bool withinTolerance(double tolerance) {
    final d = difference;
    return d != null && d.abs() <= tolerance;
  }

  /// A drawer can be signed off when it has been counted, and when a
  /// difference outside the tolerance has a note explaining it. A drawer
  /// already signed off cannot be signed off again.
  bool canSignOff(double tolerance) {
    if (!isCounted || isSignedOff) return false;
    if (withinTolerance(tolerance)) return true;
    return (note ?? '').trim().isNotEmpty;
  }

  /// A drawer that was signed off and has to be counted again: the sign-off is
  /// cleared and the count kept until the new one is entered. The reason is
  /// kept, because a reopened drawer is what an auditor asks about.
  DrawerDay reopen(String by, String reason) => isSignedOff
      ? DrawerDay(
          teller: teller,
          date: date,
          openingFloat: openingFloat,
          movements: movements,
          count: count,
          note: 'reopened by $by: $reason',
        )
      : this;

  /// The drawer as signed off, or the same drawer when it cannot be.
  DrawerDay signOff(String by, double tolerance) => canSignOff(tolerance)
      ? DrawerDay(
          teller: teller,
          date: date,
          openingFloat: openingFloat,
          movements: movements,
          count: count,
          signedOffBy: by,
          note: note,
        )
      : this;
}

/// The branch's drawers for one day.
///
/// The day closes only when every drawer has been counted and signed off: a
/// drawer still open is cash nobody has vouched for, and the close is the point
/// the branch takes responsibility for the cash it holds.
class BranchDay {
  const BranchDay({required this.drawers});

  final List<DrawerDay> drawers;

  List<DrawerDay> get open =>
      drawers.where((d) => !d.isSignedOff).toList(growable: false);

  List<DrawerDay> get signedOff =>
      drawers.where((d) => d.isSignedOff).toList(growable: false);

  /// The drawers counted, whether or not they are signed off yet.
  int get countedCount => drawers.where((d) => d.isCounted).length;

  /// Every difference added up, over and short cancelling, which is what the
  /// branch is out or up for the day. Uncounted drawers add nothing.
  double get totalDifference => round2(
      drawers.fold(0.0, (sum, d) => sum + (d.difference ?? 0.0)));

  /// Whether the day can be closed: every drawer counted and signed off.
  bool get canClose => drawers.isNotEmpty && open.isEmpty;

  /// The drawers still to be counted or signed off when the day is closed.
  List<DrawerDay> get stillOpenAtClose => open;

  /// The drawers over the tolerance that still need a note before they can be
  /// signed off.
  List<DrawerDay> needingNote(double tolerance) => drawers
      .where((d) =>
          d.isCounted && !d.isSignedOff && !d.withinTolerance(tolerance))
      .toList(growable: false);
}

/// Money to two places, which is the unit the count is entered in.
double round2(double value) => (value * 100).roundToDouble() / 100;

/// The day as a CSV for the cash office: one line per drawer with what the
/// system expected, what was counted, the difference and who signed it off,
/// then the branch total of the differences.
String dayCsv(BranchDay day) {
  final buffer = StringBuffer('teller,date,opening_float,expected,counted,'
      'difference,signed_off_by,note\n');
  for (final d in day.drawers) {
    buffer.writeln([
      csvField(d.teller),
      isoDate(d.date),
      d.openingFloat.toStringAsFixed(2),
      d.expected.toStringAsFixed(2),
      d.counted == null ? '' : d.counted!.toStringAsFixed(2),
      d.difference == null ? '' : d.difference!.toStringAsFixed(2),
      csvField(d.signedOffBy ?? ''),
      csvField(d.note ?? ''),
    ].join(','));
  }
  buffer.writeln([
    'TOTAL',
    '',
    '',
    '',
    '',
    day.totalDifference.toStringAsFixed(2),
    '',
    '',
  ].join(','));
  return buffer.toString();
}

/// A field quoted only when it holds a comma or a quote, which is what a
/// spreadsheet needs and no more.
String csvField(String value) => value.contains(',') || value.contains('"')
    ? '"${value.replaceAll('"', '""')}"'
    : value;

/// A date as YYYY-MM-DD, the shape a spreadsheet sorts.
String isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
