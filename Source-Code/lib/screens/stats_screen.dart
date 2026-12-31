import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../theme/app_theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.entries,
    this.now,
  });

  final List<RunEntry> entries;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (entries.isEmpty) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bar_chart_outlined,
                  size: 56,
                  color: AppTheme.skyBlue,
                ),
                const SizedBox(height: 16),
                Text(
                  'No stats yet. Add your first run to see your progress.',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final reference = now ?? DateTime.now();
    final totalDistance = entries.fold<double>(
      0,
      (total, run) => total + run.distanceKm,
    );
    final totalDuration = entries.fold<int>(
      0,
      (total, run) => total + run.durationSeconds,
    );
    final avgPace = totalDistance > 0 ? totalDuration / totalDistance : null;

    // Monday–Sunday week calculations
    final thisWeekStart = _startOfWeek(reference);
    final nextWeekStart = thisWeekStart.add(const Duration(days: 7));
    final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));

    final thisWeekDistance = _distanceInRange(
      entries,
      thisWeekStart,
      nextWeekStart,
    );
    final lastWeekDistance = _distanceInRange(
      entries,
      lastWeekStart,
      thisWeekStart,
    );

    // Last 4 weeks (oldest to newest)
    final fourWeekTotals = List<({DateTime start, double distance})>.generate(
      4,
      (index) {
        final offsetWeeks = 3 - index;
        final start = thisWeekStart.subtract(Duration(days: 7 * offsetWeeks));
        final end = start.add(const Duration(days: 7));
        return (start: start, distance: _distanceInRange(entries, start, end));
      },
    );

    // Personal bests
    final longestRun = entries.reduce(
      (a, b) => b.distanceKm > a.distanceKm ? b : a,
    );
    final fastestPaceRun = entries.reduce(
      (a, b) => b.paceSecondsPerKm < a.paceSecondsPerKm ? b : a,
    );
    final longestDurationRun = entries.reduce(
      (a, b) => b.durationSeconds > a.durationSeconds ? b : a,
    );
    final weeklyTotalsMap = <DateTime, double>{};
    for (final run in entries) {
      final weekStart = _startOfWeek(run.date);
      weeklyTotalsMap[weekStart] =
          (weeklyTotalsMap[weekStart] ?? 0) + run.distanceKm;
    }
    final bestWeekEntry = weeklyTotalsMap.entries.reduce(
      (a, b) => b.value > a.value ? b : a,
    );

    // Monthly summary (latest month first)
    final monthlyMap = <DateTime, List<RunEntry>>{};
    for (final run in entries) {
      final monthKey = DateTime(run.date.year, run.date.month);
      monthlyMap.putIfAbsent(monthKey, () => []).add(run);
    }
    final sortedMonths = monthlyMap.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text(
            'Stats',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your running totals and progress',
            style: textTheme.titleMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          // 2x2 overview cards
          Row(
            children: [
              Expanded(
                child: _OverviewCard(
                  icon: Icons.route_outlined,
                  label: 'Total distance',
                  value: '${_fmtKm(totalDistance)} km',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OverviewCard(
                  icon: Icons.schedule_outlined,
                  label: 'Total time',
                  value: formatDuration(totalDuration),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _OverviewCard(
                  icon: Icons.directions_run_outlined,
                  label: 'Total runs',
                  value: '${entries.length}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OverviewCard(
                  icon: Icons.speed_outlined,
                  label: 'Average pace',
                  value: avgPace == null
                      ? '— min/km'
                      : '${formatPace(avgPace)} min/km',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _WeekComparisonCard(
            thisWeekDistance: thisWeekDistance,
            lastWeekDistance: lastWeekDistance,
          ),
          const SizedBox(height: 16),
          _FourWeekBarChartCard(weeks: fourWeekTotals),
          const SizedBox(height: 16),
          _PersonalBestsCard(
            longestRun: longestRun,
            fastestPaceRun: fastestPaceRun,
            longestDurationRun: longestDurationRun,
            bestWeekStart: bestWeekEntry.key,
            bestWeekDistance: bestWeekEntry.value,
          ),
          const SizedBox(height: 20),
          Text(
            'Monthly summary',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...sortedMonths.map((monthKey) {
            final monthRuns = monthlyMap[monthKey]!;
            final monthDist = monthRuns.fold<double>(
              0,
              (total, r) => total + r.distanceKm,
            );
            final monthDur = monthRuns.fold<int>(
              0,
              (total, r) => total + r.durationSeconds,
            );
            final monthPace = monthDist > 0 ? monthDur / monthDist : null;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatMonthYear(monthKey),
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${monthRuns.length} ${monthRuns.length == 1 ? 'run' : 'runs'}  ·  ${formatDuration(monthDur)}  ·  ${monthPace == null ? '—' : formatPace(monthPace)} min/km',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${_fmtKm(monthDist)} km',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.skyBlue,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.lightBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.skyBlue, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _WeekComparisonCard extends StatelessWidget {
  const _WeekComparisonCard({
    required this.thisWeekDistance,
    required this.lastWeekDistance,
  });

  final double thisWeekDistance;
  final double lastWeekDistance;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    String changeLabel;
    Color changeColor;
    if (lastWeekDistance == 0 && thisWeekDistance == 0) {
      changeLabel = '0%';
      changeColor = colors.onSurfaceVariant;
    } else if (lastWeekDistance == 0) {
      changeLabel = '+100%';
      changeColor = const Color(0xFF067647);
    } else {
      final pct =
          ((thisWeekDistance - lastWeekDistance) / lastWeekDistance) * 100;
      final sign = pct >= 0 ? '+' : '';
      changeLabel = '$sign${pct.round()}%';
      changeColor = pct >= 0
          ? const Color(0xFF067647)
          : const Color(0xFFB42318);
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.lightBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This week vs last week',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_fmtKm(thisWeekDistance)} km vs ${_fmtKm(lastWeekDistance)} km',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              changeLabel,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: changeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FourWeekBarChartCard extends StatelessWidget {
  const _FourWeekBarChartCard({required this.weeks});

  final List<({DateTime start, double distance})> weeks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxDistance = weeks.fold<double>(
      0,
      (maxVal, w) => w.distance > maxVal ? w.distance : maxVal,
    );
    const maxBarHeight = 84.0;

    return Container(
      key: const ValueKey('four-week-bar-chart'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last 4 weeks (km)',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 128,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: weeks.map((week) {
                final hasRuns = week.distance > 0;
                final barHeight = hasRuns
                    ? 14 +
                          (week.distance /
                                  (maxDistance == 0 ? 1 : maxDistance)) *
                              (maxBarHeight - 14)
                    : 6.0;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (hasRuns)
                        Text(
                          _fmtKm(week.distance),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Container(
                        height: barHeight,
                        width: 34,
                        decoration: BoxDecoration(
                          color: hasRuns
                              ? AppTheme.skyBlue
                              : AppTheme.cardBorder,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${week.start.day}/${week.start.month}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalBestsCard extends StatelessWidget {
  const _PersonalBestsCard({
    required this.longestRun,
    required this.fastestPaceRun,
    required this.longestDurationRun,
    required this.bestWeekStart,
    required this.bestWeekDistance,
  });

  final RunEntry longestRun;
  final RunEntry fastestPaceRun;
  final RunEntry longestDurationRun;
  final DateTime bestWeekStart;
  final double bestWeekDistance;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined, color: AppTheme.skyBlue),
              const SizedBox(width: 8),
              Text(
                'Personal bests',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _BestRow(
            label: 'Longest run',
            value: '${_fmtKm(longestRun.distanceKm)} km',
            date: _formatShortDate(longestRun.date),
          ),
          const Divider(height: 20),
          _BestRow(
            label: 'Fastest pace',
            value: '${formatPace(fastestPaceRun.paceSecondsPerKm)} min/km',
            date: _formatShortDate(fastestPaceRun.date),
          ),
          const Divider(height: 20),
          _BestRow(
            label: 'Longest duration',
            value: formatDuration(longestDurationRun.durationSeconds),
            date: _formatShortDate(longestDurationRun.date),
          ),
          const Divider(height: 20),
          _BestRow(
            label: 'Most distance in one week',
            value: '${_fmtKm(bestWeekDistance)} km',
            date: 'Week of ${_formatShortDate(bestWeekStart)}',
          ),
        ],
      ),
    );
  }
}

class _BestRow extends StatelessWidget {
  const _BestRow({
    required this.label,
    required this.value,
    required this.date,
  });

  final String label;
  final String value;
  final String date;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                date,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.skyBlue,
          ),
        ),
      ],
    );
  }
}

DateTime _startOfWeek(DateTime date) =>
    DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: date.weekday - DateTime.monday));

double _distanceInRange(
  List<RunEntry> entries,
  DateTime startInclusive,
  DateTime endExclusive,
) => entries
    .where(
      (run) =>
          !run.date.isBefore(startInclusive) &&
          run.date.isBefore(endExclusive),
    )
    .fold<double>(0, (total, run) => total + run.distanceKm);

String _fmtKm(double value) =>
    value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

String _formatShortDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _formatMonthYear(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.year}';
}
