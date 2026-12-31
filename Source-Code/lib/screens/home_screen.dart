import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../widgets/run_entry_card.dart';

const Color _skyBlueBarColor = Color(0xFF29A8E0);
const Color _emptyDayBarColor = Color(0xFFE5E7EB);

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.entries,
    this.userName,
    this.onAddRun,
    this.onEditRun,
    this.onDeleteRun,
    this.now,
  });

  final List<RunEntry> entries;
  final String? userName;
  final VoidCallback? onAddRun;
  final void Function(RunEntry entry)? onEditRun;
  final void Function(RunEntry entry)? onDeleteRun;
  final DateTime? now;

  Future<void> _confirmDelete(BuildContext context, RunEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete run?'),
        content: const Text(
          'Are you sure you want to delete this run? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onDeleteRun?.call(entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final reference = now ?? DateTime.now();
    final weekStart = DateTime(
      reference.year,
      reference.month,
      reference.day,
    ).subtract(Duration(days: reference.weekday - DateTime.monday));
    final weekEnd = weekStart.add(const Duration(days: 7));

    final weeklyEntries = entries
        .where(
          (entry) =>
              !entry.date.isBefore(weekStart) && entry.date.isBefore(weekEnd),
        )
        .toList();

    final weeklyDistance = weeklyEntries.fold<double>(
      0,
      (total, run) => total + run.distanceKm,
    );
    final weeklyDurationSeconds = weeklyEntries.fold<int>(
      0,
      (total, run) => total + run.durationSeconds,
    );
    final averagePaceSecondsPerKm =
        weeklyDistance > 0 && weeklyDurationSeconds > 0
        ? weeklyDurationSeconds / weeklyDistance
        : null;

    final dailyDistances = List<double>.generate(7, (dayOffset) {
      final day = weekStart.add(Duration(days: dayOffset));
      return weeklyEntries
          .where(
            (run) =>
                run.date.year == day.year &&
                run.date.month == day.month &&
                run.date.day == day.day,
          )
          .fold<double>(0, (total, run) => total + run.distanceKm);
    });

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              (userName != null && userName!.trim().isNotEmpty)
                  ? 'Hi, ${userName!.trim()}'
                  : 'Running Journal',
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'A little better every run',
              style: textTheme.titleMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _WeeklySummaryCard(
              totalDistanceKm: weeklyDistance,
              totalDurationSeconds: weeklyDurationSeconds,
              runCount: weeklyEntries.length,
              averagePaceSecondsPerKm: averagePaceSecondsPerKm,
            ),
            const SizedBox(height: 16),
            _WeeklyBarChartCard(
              weekStart: weekStart,
              today: reference,
              dailyDistances: dailyDistances,
            ),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              _EmptyState(onAddRun: onAddRun)
            else ...[
              Text(
                'Your runs',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              ...entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: RunEntryCard(
                    entry: entry,
                    onEdit: onEditRun == null ? null : () => onEditRun!(entry),
                    onDelete: onDeleteRun == null
                        ? null
                        : () => _confirmDelete(context, entry),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: entries.isNotEmpty && onAddRun != null
          ? FloatingActionButton.extended(
              onPressed: onAddRun,
              icon: const Icon(Icons.add),
              label: const Text('Log a run'),
            )
          : null,
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.totalDistanceKm,
    required this.totalDurationSeconds,
    required this.runCount,
    required this.averagePaceSecondsPerKm,
  });

  final double totalDistanceKm;
  final int totalDurationSeconds;
  final int runCount;
  final double? averagePaceSecondsPerKm;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      key: const ValueKey('weekly-summary-card'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This week',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  icon: Icons.route_outlined,
                  label: 'Distance',
                  value: '${totalDistanceKm.toStringAsFixed(2)} km',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SummaryStat(
                  icon: Icons.schedule_outlined,
                  label: 'Time',
                  value: formatDuration(totalDurationSeconds),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  icon: Icons.directions_run_outlined,
                  label: 'Runs',
                  value: '$runCount',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SummaryStat(
                  icon: Icons.speed_outlined,
                  label: 'Avg pace',
                  value: averagePaceSecondsPerKm == null
                      ? '— min/km'
                      : '${formatPace(averagePaceSecondsPerKm!)} min/km',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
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
          child: Icon(icon, color: colors.primary, size: 22),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyBarChartCard extends StatelessWidget {
  const _WeeklyBarChartCard({
    required this.weekStart,
    required this.today,
    required this.dailyDistances,
  });

  final DateTime weekStart;
  final DateTime today;
  final List<double> dailyDistances;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxDistance = dailyDistances.fold<double>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    const maxBarHeight = 76.0;
    const minEmptyBarHeight = 6.0;

    return Container(
      key: const ValueKey('weekly-bar-chart'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Distance per day (km)',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 122,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final distance = dailyDistances[index];
                final hasRun = distance > 0;
                final dayDate = weekStart.add(Duration(days: index));
                final isToday = DateUtils.isSameDay(dayDate, today);
                final barHeight = hasRun
                    ? 12 +
                          (distance / (maxDistance == 0 ? 1 : maxDistance)) *
                              (maxBarHeight - 12)
                    : minEmptyBarHeight;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (hasRun)
                        Text(
                          distance % 1 == 0
                              ? distance.toStringAsFixed(0)
                              : distance.toStringAsFixed(1),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Container(
                        key: ValueKey('day-bar-$index'),
                        height: barHeight,
                        width: 22,
                        decoration: BoxDecoration(
                          color: hasRun ? _skyBlueBarColor : _emptyDayBarColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                        style: textTheme.labelSmall?.copyWith(
                          color: isToday
                              ? colors.primary
                              : colors.onSurfaceVariant,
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.onAddRun});

  final VoidCallback? onAddRun;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.directions_run_outlined, size: 48, color: colors.primary),
          const SizedBox(height: 12),
          Text(
            'No runs yet',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first run to see your date, distance, duration, and pace here.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (onAddRun != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAddRun,
              icon: const Icon(Icons.add),
              label: const Text('Log a run'),
            ),
          ],
        ],
      ),
    );
  }
}
