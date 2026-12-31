import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/run_entry.dart';
import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/run_entry_screen.dart';
import 'theme/app_theme.dart';

class RunningLogApp extends StatelessWidget {
  const RunningLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Source Code Run Log',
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
  static const _entriesKey = 'run_entries';

  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  List<RunEntry> _entries = [];
  int _selectedIndex = 0;
  int _formVersion = 0;
  bool _isLoading = true;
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
      final preferences = await SharedPreferences.getInstance();
      final storedEntries = preferences.getString(_entriesKey);
      final decoded = storedEntries == null
          ? <RunEntry>[]
          : (jsonDecode(storedEntries) as List<dynamic>)
              .map((item) =>
                  RunEntry.fromJson(item as Map<String, dynamic>))
              .toList();
      if (!mounted) return;
      setState(() {
        _entries = decoded;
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

  Future<void> _saveRun(RunEntry entry) async {
    final updatedEntries = [entry, ..._entries]
      ..sort((a, b) => b.date.compareTo(a.date));
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _entriesKey,
      jsonEncode(updatedEntries.map((run) => run.toJson()).toList()),
    );
    if (!saved) {
      throw StateError('Your run could not be saved on this device.');
    }
    if (!mounted) return;
    setState(() {
      _entries = updatedEntries;
      _formVersion++;
      _selectedIndex = 0;
    });
    _messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Run added to your journal')),
    );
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

    final screens = [
      DashboardScreen(
        entries: _entries,
        onAddRun: () => setState(() => _selectedIndex = 2),
      ),
      HistoryScreen(
        entries: _entries,
        onAddRun: () => setState(() => _selectedIndex = 2),
      ),
      RunEntryScreen(
        key: ValueKey(_formVersion),
        onSave: _saveRun,
      ),
    ];

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Journal',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Log a run',
            ),
          ],
        ),
      ),
    );
  }
}
