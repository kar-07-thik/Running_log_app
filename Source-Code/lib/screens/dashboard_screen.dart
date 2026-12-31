import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../widgets/run_entry_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.entries,
    required this.onAddRun,
  });

  final List<RunEntry> entries;
  final VoidCallback onAddRun;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - DateTime.monday));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final weeklyEntries = entries
        .where(
          (entry) =>
              !entry.date.isBefore(weekStart) && entry.date.isBefore(weekEnd),
        )
        .toList();
    final weeklyDistance =
        weeklyEntries.fold<double>(0, (total, run) => total + run.distanceKm);
    final weeklyDuration = weeklyEntries.fold<int>(
      0,
      (total, run) => total + run.durationSeconds,
    );
    final dailyDistances = List<double>.generate(7, (day) {
      final date = weekStart.add(Duration(days: day));
      return weeklyEntries
          .where(
            (run) =>
                run.date.year == date.year &&
                run.date.month == date.month &&
                run.date.day == date.day,
          )
          .fold<double>(0, (total, run) => total + run.distanceKm);
    });
    final recentEntries = entries.take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text(
            'Running Log',
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Your miles, your story.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 24),
          _WeekCard(
            weekStart: weekStart,
            distance: weeklyDistance,
            duration: weeklyDuration,
            runCount: weeklyEntries.length,
            dailyDistances: dailyDistances,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAddRun,
            icon: const Icon(Icons.add),
            label: const Text('Log a run'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent runs',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (entries.length > recentEntries.length)
                Text(
                  '${entries.length} total',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (recentEntries.isEmpty)
            const _EmptyRuns()
          else
            ...recentEntries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RunEntryCard(entry: entry),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.weekStart,
    required this.distance,
    required this.duration,
    required this.runCount,
    required this.dailyDistances,
  });

  final DateTime weekStart;
  final double distance;
  final int duration;
  final int runCount;
  final List<double> dailyDistances;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxDistance = dailyDistances.fold<double>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final weekEnd = weekStart.add(const Duration(days: 6));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_outlined, color: colors.primary),
              const SizedBox(width: 8),
              Text(
                'THIS WEEK',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
              ),
              const Spacer(),
              Text(
                '${_shortDate(weekStart)} – ${_shortDate(weekEnd)}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                distance.toStringAsFixed(1),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 4),
                child: Text(
                  'km',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$runCount ${runCount == 1 ? 'run' : 'runs'}  ·  ${formatDuration(duration)} total',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 72,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final value = dailyDistances[index];
                final date = weekStart.add(Duration(days: index));
                final isToday = DateUtils.isSameDay(date, DateTime.now());
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: value == 0
                            ? 5
                            : 8 + (value / (maxDistance == 0 ? 1 : maxDistance)) * 30,
                        width: 14,
                        decoration: BoxDecoration(
                          color: value > 0 ? colors.primary : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: isToday ? colors.primary : colors.onSurfaceVariant,
                              fontWeight: isToday ? FontWeight.w800 : null,
                            ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRuns extends StatelessWidget {
  const _EmptyRuns();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            Icons.directions_run,
            color: Theme.of(context).colorScheme.primary,
            size: 28,
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text('Your first run is waiting. Add it when you’re ready.'),
          ),
        ],
      ),
    );
  }
}

String _shortDate(DateTime date) => '${date.month}/${date.day}';
