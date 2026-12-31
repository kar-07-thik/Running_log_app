import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.entries});

  final List<RunEntry> entries;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final distance = entries.fold<double>(
      0,
      (total, run) => total + run.distanceKm,
    );
    final duration = entries.fold<int>(
      0,
      (total, run) => total + run.durationSeconds,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            'Stats',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your running totals',
            style: textTheme.titleMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              children: [
                _StatRow(
                  icon: Icons.route_outlined,
                  label: 'Total distance',
                  value: '${distance.toStringAsFixed(2)} km',
                ),
                const SizedBox(height: 16),
                _StatRow(
                  icon: Icons.schedule_outlined,
                  label: 'Total time',
                  value: formatDuration(duration),
                ),
                const SizedBox(height: 16),
                _StatRow(
                  icon: Icons.directions_run_outlined,
                  label: 'Runs',
                  value: '${entries.length}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
