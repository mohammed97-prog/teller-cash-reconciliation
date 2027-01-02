import 'package:flutter/material.dart';

import 'format.dart';
import 'src/day_json.dart';
import 'storage.dart';
import 'screens/close_screen.dart';
import 'screens/count_screen.dart';
import 'src/drawer.dart';

void main() => runApp(const TellerApp());

/// The drawers a branch opens with today, as the app starts. The sample keeps
/// three tellers with different floats and movements so the screens have
/// something real to reconcile.
final List<DrawerDay> sampleDrawers = [
  DrawerDay(
    teller: 'Amal',
    date: DateTime(2026, 12, 31),
    openingFloat: 1000,
    movements: const [500, -200, 150],
  ),
  DrawerDay(
    teller: 'Omar',
    date: DateTime(2026, 12, 31),
    openingFloat: 2000,
    movements: const [-1200, 300],
  ),
  DrawerDay(
    teller: 'Sara',
    date: DateTime(2026, 12, 31),
    openingFloat: 1500,
    movements: const [400, -650],
  ),
];

/// The tolerance the branch allows before a difference has to be explained.
const double branchTolerance = 10;

class TellerApp extends StatelessWidget {
  const TellerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teller cash reconciliation',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1F5F5B)),
      home: const DrawersScreen(),
    );
  }
}

/// The drawers of the day: each teller, what the system expects, and whether it
/// has been counted and signed off yet.
class DrawersScreen extends StatefulWidget {
  const DrawersScreen({super.key});

  @override
  State<DrawersScreen> createState() => _DrawersScreenState();
}

class _DrawersScreenState extends State<DrawersScreen> {
  late List<DrawerDay> drawers = _savedOrSample();

  /// The day the browser remembers, or the sample day on a first visit.
  static List<DrawerDay> _savedOrSample() {
    final saved = readSavedDay();
    if (saved != null) {
      final day = decodeDay(saved);
      if (day != null && day.isNotEmpty) return day;
    }
    return List.of(sampleDrawers);
  }

  void _save() => writeDay(encodeDay(drawers));

  BranchDay get day => BranchDay(drawers: drawers);

  Future<void> _openCount(int index) async {
    final counted = await Navigator.of(context).push<DrawerDay>(
      MaterialPageRoute(builder: (_) => CountScreen(drawer: drawers[index])),
    );
    if (counted != null) {
      setState(() {
        drawers[index] = counted;
        _save();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teller cash reconciliation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            day.canClose
                ? 'Every drawer is signed off, the day can close'
                : '${day.open.length} of ${drawers.length} drawers still open, '
                    'the day cannot close yet',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Differences today: ${money(day.totalDifference)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => CloseScreen(day: day)),
              ),
              icon: const Icon(Icons.event_available_outlined, size: 18),
              label: const Text('Day close'),
            ),
          ),
          for (var i = 0; i < drawers.length; i++)
            Card(
              child: ListTile(
                title: Text(drawers[i].teller),
                subtitle: Text(
                  drawers[i].isCounted
                      ? 'Expected ${money(drawers[i].expected)} · counted '
                          '${money(drawers[i].counted ?? 0)} · difference '
                          '${money(drawers[i].difference ?? 0)}'
                      : 'Expected ${money(drawers[i].expected)} · not counted',
                ),
                trailing: drawers[i].isSignedOff
                    ? const Icon(Icons.verified_outlined)
                    : const Icon(Icons.chevron_right),
                onTap: () => _openCount(i),
              ),
            ),
        ],
      ),
    );
  }
}
