import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../widgets/run_entry_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.entries,
    this.onAddRun,
  });

  final List<RunEntry> entries;
  final VoidCallback? onAddRun;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: entries.isEmpty
            ? _EmptyState(onAddRun: onAddRun)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Running Log',
                          style: textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${entries.length} ${entries.length == 1 ? 'run' : 'runs'} saved',
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          RunEntryCard(entry: entries[index]),
                    ),
                  ),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.onAddRun});

  final VoidCallback? onAddRun;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.directions_run_outlined,
              size: 56,
              color: colors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No runs yet',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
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
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAddRun,
                icon: const Icon(Icons.add),
                label: const Text('Log a run'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
