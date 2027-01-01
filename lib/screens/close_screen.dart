import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../src/drawer.dart';

/// The day close: every drawer of the day with its difference, the branch total,
/// the day as a CSV for the cash office, and the close held back until every
/// drawer is signed off.
class CloseScreen extends StatelessWidget {
  const CloseScreen({super.key, required this.day});

  final BranchDay day;

  @override
  Widget build(BuildContext context) {
    final csv = dayCsv(day);
    return Scaffold(
      appBar: AppBar(title: const Text('Day close')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.canClose
                        ? 'Every drawer is signed off'
                        : '${day.open.length} of ${day.drawers.length} drawers '
                            'still open',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text('Differences added up: ${money(day.totalDifference)}'),
                  const SizedBox(height: 4),
                  Text(
                    day.canClose
                        ? 'The day can close.'
                        : 'The day cannot close while a drawer is open.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final drawer in day.drawers)
            ListTile(
              dense: true,
              title: Text(drawer.teller),
              subtitle: Text(
                drawer.isCounted
                    ? 'Expected ${money(drawer.expected)} · counted '
                        '${money(drawer.counted ?? 0)}'
                    : 'Expected ${money(drawer.expected)} · not counted',
              ),
              trailing: Text(
                drawer.difference == null
                    ? '—'
                    : money(drawer.difference ?? 0),
                style: TextStyle(
                  color: (drawer.difference ?? 0).abs() <= 10
                      ? Colors.green.shade800
                      : Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('The day as CSV',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    'One line per drawer with the expected figure, the count, '
                    'the difference and who signed it off, then the branch total.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    csv,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: csv));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Day CSV copied')),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copy CSV'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: day.canClose
                ? () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Day closed')),
                    )
                : null,
            child: const Text('Close the day'),
          ),
        ],
      ),
    );
  }
}
