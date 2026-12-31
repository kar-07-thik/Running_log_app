import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/run_entry_card.dart';

enum _HistoryFilter { all, thisWeek, thisMonth }

enum _HistorySort { newest, oldest, longestDistance, fastestPace }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.entries,
    required this.onAddRun,
    this.onEditRun,
    this.onDeleteRun,
    this.now,
  });

  final List<RunEntry> entries;
  final VoidCallback onAddRun;
  final void Function(RunEntry entry)? onEditRun;
  final void Function(RunEntry entry)? onDeleteRun;
  final DateTime? now;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  _HistoryFilter _filter = _HistoryFilter.all;
  _HistorySort _sort = _HistorySort.newest;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
      widget.onDeleteRun?.call(entry);
    }
  }

  List<RunEntry> _filteredAndSorted() {
    final reference = widget.now ?? DateTime.now();
    final weekStart = DateTime(reference.year, reference.month, reference.day)
        .subtract(Duration(days: reference.weekday - DateTime.monday));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final query = _searchQuery.trim().toLowerCase();

    final list = widget.entries.where((entry) {
      switch (_filter) {
        case _HistoryFilter.all:
          break;
        case _HistoryFilter.thisWeek:
          if (entry.date.isBefore(weekStart) || !entry.date.isBefore(weekEnd)) {
            return false;
          }
          break;
        case _HistoryFilter.thisMonth:
          if (entry.date.year != reference.year ||
              entry.date.month != reference.month) {
            return false;
          }
          break;
      }

      if (query.isNotEmpty) {
        final note = (entry.note ?? '').toLowerCase();
        if (!note.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _HistorySort.newest:
        list.sort((a, b) => b.date.compareTo(a.date));
        break;
      case _HistorySort.oldest:
        list.sort((a, b) => a.date.compareTo(b.date));
        break;
      case _HistorySort.longestDistance:
        list.sort((a, b) => b.distanceKm.compareTo(a.distanceKm));
        break;
      case _HistorySort.fastestPace:
        list.sort((a, b) => a.paceSecondsPerKm.compareTo(b.paceSecondsPerKm));
        break;
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (widget.entries.isEmpty) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.history_outlined,
                  size: 56,
                  color: AppTheme.skyBlue,
                ),
                const SizedBox(height: 16),
                Text(
                  'No runs yet. Tap + to add your first run.',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: widget.onAddRun,
                  icon: const Icon(Icons.add),
                  label: const Text('Add run'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final filtered = _filteredAndSorted();

    // Group by month (latest month first)
    final grouped = <DateTime, List<RunEntry>>{};
    for (final run in filtered) {
      final monthKey = DateTime(run.date.year, run.date.month);
      grouped.putIfAbsent(monthKey, () => []).add(run);
    }
    final monthKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'History',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.entries.length} ${widget.entries.length == 1 ? 'run' : 'runs'} logged',
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HistorySort>(
                key: const ValueKey('history-sort-button'),
                initialValue: _sort,
                tooltip: 'Sort runs',
                onSelected: (value) => setState(() => _sort = value),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _HistorySort.newest,
                    child: Text('Newest'),
                  ),
                  PopupMenuItem(
                    value: _HistorySort.oldest,
                    child: Text('Oldest'),
                  ),
                  PopupMenuItem(
                    value: _HistorySort.longestDistance,
                    child: Text('Longest distance'),
                  ),
                  PopupMenuItem(
                    value: _HistorySort.fastestPace,
                    child: Text('Fastest pace'),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.sort,
                        size: 18,
                        color: AppTheme.skyBlue,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _sortLabel(_sort),
                        style: textTheme.labelMedium?.copyWith(
                          color: AppTheme.skyBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('history-search-input'),
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Search by note...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _FilterChip(
                label: 'All',
                selected: _filter == _HistoryFilter.all,
                onTap: () => setState(() => _filter = _HistoryFilter.all),
              ),
              _FilterChip(
                label: 'This week',
                selected: _filter == _HistoryFilter.thisWeek,
                onTap: () =>
                    setState(() => _filter = _HistoryFilter.thisWeek),
              ),
              _FilterChip(
                label: 'This month',
                selected: _filter == _HistoryFilter.thisMonth,
                onTap: () =>
                    setState(() => _filter = _HistoryFilter.thisMonth),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No runs match your filter.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...monthKeys.expand((monthKey) {
              final monthRuns = grouped[monthKey]!;
              final monthDistance = monthRuns.fold<double>(
                0,
                (total, r) => total + r.distanceKm,
              );
              return [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10, top: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatMonthYear(monthKey),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${monthDistance % 1 == 0 ? monthDistance.toStringAsFixed(0) : monthDistance.toStringAsFixed(2)} km  ·  ${monthRuns.length} ${monthRuns.length == 1 ? 'run' : 'runs'}',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ...monthRuns.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: widget.onEditRun == null
                          ? null
                          : () => widget.onEditRun!(entry),
                      child: RunEntryCard(
                        entry: entry,
                        onEdit: widget.onEditRun == null
                            ? null
                            : () => widget.onEditRun!(entry),
                        onDelete: widget.onDeleteRun == null
                            ? null
                            : () => _confirmDelete(context, entry),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ];
            }),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.lightBlue,
      labelStyle: TextStyle(
        color: selected ? AppTheme.skyBlue : AppTheme.textBlack,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected ? AppTheme.skyBlue : AppTheme.cardBorder,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}

String _sortLabel(_HistorySort sort) => switch (sort) {
  _HistorySort.newest => 'Newest',
  _HistorySort.oldest => 'Oldest',
  _HistorySort.longestDistance => 'Longest',
  _HistorySort.fastestPace => 'Fastest',
};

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
