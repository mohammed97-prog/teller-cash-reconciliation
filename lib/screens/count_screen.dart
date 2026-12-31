import 'package:flutter/material.dart';

import '../format.dart';
import '../src/drawer.dart';

/// The count of one drawer: a line per denomination, the total building as the
/// teller types, and the difference against what the system expects, with the
/// sign off held back until a difference outside the tolerance is explained.
class CountScreen extends StatefulWidget {
  const CountScreen({super.key, required this.drawer});

  final DrawerDay drawer;

  @override
  State<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends State<CountScreen> {
  final Map<double, int> counts = {for (final d in branchDenominations) d: 0};
  final TextEditingController note = TextEditingController();
  static const double tolerance = 10;

  List<Denomination> get countedLines => [
        for (final entry in counts.entries)
          if (entry.value > 0)
            Denomination(value: entry.key, count: entry.value),
      ];

  DrawerDay get draft => DrawerDay(
        teller: widget.drawer.teller,
        date: widget.drawer.date,
        openingFloat: widget.drawer.openingFloat,
        movements: widget.drawer.movements,
        count: countedLines,
        note: note.text,
      );

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drawer = draft;
    final difference = drawer.difference ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text('Count ${widget.drawer.teller}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Expected ${money(widget.drawer.expected)}',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text('Counted ${money(drawer.counted ?? 0)}'),
                  Text(
                    'Difference ${money(difference)}',
                    style: TextStyle(
                      color: difference.abs() <= tolerance
                          ? Colors.green.shade800
                          : Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final value in branchDenominations)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(money(value))),
                  IconButton(
                    onPressed: () => setState(() {
                      counts[value] = (counts[value] ?? 0) - 1;
                      if (counts[value]! < 0) counts[value] = 0;
                    }),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: 40,
                    child: Text('${counts[value]}',
                        textAlign: TextAlign.center),
                  ),
                  IconButton(
                    onPressed: () =>
                        setState(() => counts[value] = (counts[value] ?? 0) + 1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  Expanded(
                    child: Text(
                      money((counts[value] ?? 0) * value),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: note,
            decoration: const InputDecoration(
              labelText: 'Note for the difference',
              helperText: 'A difference outside the tolerance needs a note',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: drawer.canSignOff(tolerance)
                ? () => Navigator.of(context)
                    .pop(drawer.signOff('Head teller', tolerance))
                : null,
            child: const Text('Sign off'),
          ),
        ],
      ),
    );
  }
}
