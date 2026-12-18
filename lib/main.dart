import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/items_screen.dart';
import 'screens/profile_screen.dart';
import 'services/item_service.dart';
import 'state/items_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LabFinalApp());
}

class LabFinalApp extends StatefulWidget {
  const LabFinalApp({super.key});

  @override
  State<LabFinalApp> createState() => _LabFinalAppState();
}

class _LabFinalAppState extends State<LabFinalApp> {
  late final ItemsStore _store;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _store = ItemsStore(ItemService());
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString('theme_mode');
      if (!mounted) return;
      setState(() {
        _themeMode = saved == 'dark'
            ? ThemeMode.dark
            : saved == 'light'
                ? ThemeMode.light
                : ThemeMode.system;
      });
    } catch (_) {
      // Keep the system theme if local preferences are unavailable.
    }
  }

  Future<void> _toggleTheme() async {
    final next = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    setState(() => _themeMode = next);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'theme_mode',
        next == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (_) {
      // The theme still changes for this session if saving fails.
    }
  }

  ThemeData _buildTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF008577),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: ThemeData(brightness: brightness)
          .textTheme
          .apply(fontFamily: 'Roboto'),
      appBarTheme: const AppBarTheme(centerTitle: false),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beauty Products Manager',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _themeMode,
      home: HomeShell(
        store: _store,
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.store,
    required this.themeMode,
    required this.onToggleTheme,
  });

  final ItemsStore store;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ProfileScreen(
        themeMode: widget.themeMode,
        onToggleTheme: widget.onToggleTheme,
      ),
      ItemsScreen(store: widget.store),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag),
            label: 'Products',
          ),
        ],
      ),
    );
  }
}