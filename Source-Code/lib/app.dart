import 'package:material_ui/material_ui.dart';

import 'models/run_entry.dart';
import 'models/user_profile.dart';
import 'screens/add_run_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_flow.dart';
import 'screens/profile_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class RunningLogApp extends StatelessWidget {
  const RunningLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Running journal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const JournalShell(),
    );
  }
}

class JournalShell extends StatefulWidget {
  const JournalShell({super.key});

  @override
  State<JournalShell> createState() => _JournalShellState();
}

class _JournalShellState extends State<JournalShell> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final StorageService _storageService = StorageService();
  List<RunEntry> _entries = [];
  UserProfile? _profile;
  int _selectedIndex = 0;
  bool _isLoading = true;
  bool _showWelcome = false;
  bool _showOnboarding = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final decoded = await _storageService.loadRuns();
      final profile = await _storageService.loadUserProfile();
      if (!mounted) return;
      setState(() {
        _entries = decoded;
        _profile = profile;
        // Show onboarding only on first launch (when no profile exists).
        _showWelcome = profile == null;
        _showOnboarding = false;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load your saved runs: $error';
        _isLoading = false;
      });
    }
  }

  void _startOnboarding() {
    setState(() {
      _showWelcome = false;
      _showOnboarding = true;
    });
  }

  Future<void> _completeOnboarding(UserProfile profile) async {
    final profileSaved = await _storageService.saveUserProfile(profile);
    if (!profileSaved) {
      throw StateError('Your profile could not be saved on this device.');
    }
    await _storageService.setWelcomeComplete();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _showOnboarding = false;
      _showWelcome = false;
      _selectedIndex = 0;
    });
  }

  void _backToWelcome() {
    setState(() {
      _showOnboarding = false;
      _showWelcome = true;
    });
  }

  Future<void> _openEditProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => OnboardingFlow(
          initialProfile: _profile,
          onCancel: () => Navigator.of(routeContext).pop(),
          onComplete: (updatedProfile) async {
            final saved = await _storageService.saveUserProfile(updatedProfile);
            if (!saved) {
              throw StateError('Your profile could not be saved.');
            }
            if (!mounted) return;
            setState(() => _profile = updatedProfile);
            if (routeContext.mounted) {
              Navigator.of(routeContext).pop();
            }
          },
        ),
      ),
    );
  }

  Future<void> _saveRun(RunEntry entry) async {
    final updatedEntries = [entry, ..._entries]
      ..sort((a, b) => b.date.compareTo(a.date));
    final saved = await _storageService.saveRuns(updatedEntries);
    if (!saved) {
      throw StateError('Your run could not be saved on this device.');
    }
    if (!mounted) return;
    setState(() {
      _entries = updatedEntries;
      _selectedIndex = 0;
    });
    _messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Run added to your journal')),
    );
  }

  Future<void> _openAddRun({RunEntry? initialRun}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddRunScreen(
          initialRun: initialRun,
          onSave: initialRun == null
              ? _saveRun
              : (updated) async {
                  final updatedEntries =
                      _entries
                          .map((run) => run.id == updated.id ? updated : run)
                          .toList()
                        ..sort((a, b) => b.date.compareTo(a.date));
                  final saved = await _storageService.saveRuns(updatedEntries);
                  if (!saved) {
                    throw StateError(
                      'Your run could not be saved on this device.',
                    );
                  }
                  if (!mounted) return;
                  setState(() {
                    _entries = updatedEntries;
                  });
                },
        ),
      ),
    );
  }

  Future<void> _deleteRun(RunEntry entry) async {
    final updatedEntries = _entries.where((run) => run.id != entry.id).toList();
    final saved = await _storageService.saveRuns(updatedEntries);
    if (!saved) {
      throw StateError('Your run could not be deleted on this device.');
    }
    if (!mounted) return;
    setState(() => _entries = updatedEntries);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _loadError != null) {
      return ScaffoldMessenger(
        key: _messengerKey,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: _loadError == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 40),
                          const SizedBox(height: 12),
                          Text(_loadError!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _loadEntries,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      );
    }

    if (_showWelcome) {
      return WelcomeScreen(onGetStarted: _startOnboarding);
    }
    if (_showOnboarding) {
      return OnboardingFlow(
        initialProfile: _profile,
        onCancel: _backToWelcome,
        onComplete: _completeOnboarding,
      );
    }

    final screens = [
      HomeScreen(
        entries: _entries,
        userName: _profile?.name,
        onAddRun: _openAddRun,
        onEditRun: (entry) => _openAddRun(initialRun: entry),
        onDeleteRun: _deleteRun,
      ),
      StatsScreen(entries: _entries),
      HistoryScreen(
        entries: _entries,
        onAddRun: _openAddRun,
        onEditRun: (entry) => _openAddRun(initialRun: entry),
        onDeleteRun: _deleteRun,
      ),
      ProfileScreen(
        profile: _profile,
        entries: _entries,
        onEditProfile: _openEditProfile,
      ),
    ];

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: _selectedIndex, children: screens),
        bottomNavigationBar: _AppBottomNavigation(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          onAddRun: _openAddRun,
        ),
      ),
    );
  }
}

class _AppBottomNavigation extends StatelessWidget {
  const _AppBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onAddRun,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Future<void> Function() onAddRun;

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
      (
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart,
        label: 'Stats',
      ),
      (
        icon: Icons.history_outlined,
        selectedIcon: Icons.history,
        label: 'History',
      ),
      (
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: 'Profile',
      ),
    ];

    return SizedBox(
      height: 78,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: 78,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                _NavigationTab(
                  item: items[0],
                  selected: selectedIndex == 0,
                  onTap: () => onDestinationSelected(0),
                ),
                _NavigationTab(
                  item: items[1],
                  selected: selectedIndex == 1,
                  onTap: () => onDestinationSelected(1),
                ),
                const SizedBox(width: 64),
                _NavigationTab(
                  item: items[2],
                  selected: selectedIndex == 2,
                  onTap: () => onDestinationSelected(2),
                ),
                _NavigationTab(
                  item: items[3],
                  selected: selectedIndex == 3,
                  onTap: () => onDestinationSelected(3),
                ),
              ],
            ),
          ),
          Positioned(
            top: -20,
            child: Material(
              color: const Color(0xFF29A8E0),
              shape: const CircleBorder(),
              elevation: 0,
              child: InkWell(
                key: const ValueKey('add-run-button'),
                customBorder: const CircleBorder(),
                onTap: onAddRun,
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(Icons.add, color: Colors.white, size: 30),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationTab extends StatelessWidget {
  const _NavigationTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ({IconData icon, IconData selectedIcon, String label}) item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE3F2FB) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 22,
                  color: selected
                      ? const Color(0xFF29A8E0)
                      : const Color(0xFF6B7280),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? const Color(0xFF29A8E0)
                        : const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
