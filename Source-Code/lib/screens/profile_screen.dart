import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../models/run_entry.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.profile,
    this.entries = const [],
    this.onEditProfile,
  });

  final UserProfile? profile;
  final List<RunEntry> entries;
  final VoidCallback? onEditProfile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = profile;

    final totalDistance = entries.fold<double>(
      0,
      (total, run) => total + run.distanceKm,
    );
    final totalDuration = entries.fold<int>(
      0,
      (total, run) => total + run.durationSeconds,
    );
    final bestPace = entries.isEmpty
        ? null
        : entries
              .map((run) => run.paceSecondsPerKm)
              .reduce((a, b) => b < a ? b : a);

    final age = user?.ageAt();
    final metaParts = <String>[
      if (age != null) '$age years old',
      if (user?.gender != null && user!.gender!.trim().isNotEmpty)
        user.gender!,
      if (user?.weightKg != null)
        '${user!.weightKg! % 1 == 0 ? user.weightKg!.toStringAsFixed(0) : user.weightKg!.toStringAsFixed(1)} kg',
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text(
            'Profile',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          // Avatar + Name header
          Center(
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: AppTheme.skyBlue,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user?.initials ?? '?',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.name ?? 'Runner',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textBlack,
                  ),
                ),
                if (metaParts.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    metaParts.join('  ·  '),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Stats row of 4 cards
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  label: 'Total runs',
                  value: '${entries.length}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStatCard(
                  label: 'Distance',
                  value:
                      '${totalDistance % 1 == 0 ? totalDistance.toStringAsFixed(0) : totalDistance.toStringAsFixed(1)} km',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStatCard(
                  label: 'Total time',
                  value: formatDuration(totalDuration),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStatCard(
                  label: 'Best pace',
                  value: bestPace == null ? '—' : '${formatPace(bestPace)} min/km',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Running profile card
          _InfoCard(
            title: 'Running profile',
            rows: [
              ('Runner type', user?.runnerType),
              ('Experience', user?.experienceDuration),
              ('How often', user?.runFrequency),
              ('Goal', user?.primaryGoal),
              ('Usually runs at', user?.usualLocation),
              ('Injuries', user?.injuries),
            ],
          ),
          const SizedBox(height: 16),
          // Personal details card
          _InfoCard(
            title: 'Personal details',
            rows: [
              (
                'Date of birth',
                user?.dateOfBirth == null
                    ? null
                    : _formatDate(user!.dateOfBirth!),
              ),
              ('Gender', user?.gender),
              (
                'Weight',
                user?.weightKg == null
                    ? null
                    : '${user!.weightKg! % 1 == 0 ? user.weightKg!.toStringAsFixed(0) : user.weightKg!.toStringAsFixed(1)} kg',
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Edit profile button
          FilledButton.icon(
            key: const ValueKey('edit-profile-button'),
            onPressed: onEditProfile,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit profile'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.skyBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.lightBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.skyBlue,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.rows,
  });

  final String title;
  final List<(String, String?)> rows;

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
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    (rows[i].$2 == null || rows[i].$2!.trim().isEmpty)
                        ? 'Not set'
                        : rows[i].$2!,
                    textAlign: TextAlign.end,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          (rows[i].$2 == null || rows[i].$2!.trim().isEmpty)
                              ? FontWeight.w400
                              : FontWeight.w600,
                      color:
                          (rows[i].$2 == null || rows[i].$2!.trim().isEmpty)
                              ? AppTheme.secondaryText
                              : AppTheme.textBlack,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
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
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
