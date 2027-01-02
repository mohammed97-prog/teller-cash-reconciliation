import 'dart:convert';

import 'drawer.dart';

/// The day as JSON, so a count survives a reload: the tellers, their floats,
/// the movements posted to each drawer, the counts entered and who signed off.
String encodeDay(List<DrawerDay> drawers) {
  return jsonEncode([
    for (final drawer in drawers)
      {
        'teller': drawer.teller,
        'date': isoDate(drawer.date),
        'opening_float': drawer.openingFloat,
        'movements': drawer.movements,
        'counts': drawer.count == null
            ? null
            : {
                for (final line in drawer.count!)
                  line.value.toString(): line.count,
              },
        'signed_off_by': drawer.signedOffBy,
        'note': drawer.note,
      },
  ]);
}

/// The day read back from [json], or null when the text is not a day this app
/// wrote. A saved day that cannot be read is dropped rather than half loaded.
List<DrawerDay>? decodeDay(String json) {
  try {
    final rows = jsonDecode(json) as List<dynamic>;
    final drawers = <DrawerDay>[];
    for (final row in rows) {
      final map = row as Map<String, dynamic>;
      final counts = map['counts'] as Map<String, dynamic>?;
      drawers.add(DrawerDay(
        teller: map['teller'] as String,
        date: DateTime.parse(map['date'] as String),
        openingFloat: (map['opening_float'] as num).toDouble(),
        movements: [
          for (final m in (map['movements'] as List<dynamic>))
            (m as num).toDouble(),
        ],
        count: counts == null
            ? null
            : [
                for (final entry in counts.entries)
                  Denomination(
                      value: double.parse(entry.key),
                      count: (entry.value as num).toInt()),
              ],
        signedOffBy: map['signed_off_by'] as String?,
        note: map['note'] as String?,
      ));
    }
    return drawers;
  } catch (_) {
    return null;
  }
}
