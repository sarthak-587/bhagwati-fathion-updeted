import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'production_list_screen.dart';
import 'workers_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const ProductionListScreen(),
    const WorkersScreen(),
  ];

  final List<String> _titles = [
    'Dashboard',
    'Production Logs',
    'Workers/Operators',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        elevation: 0,
        backgroundColor: theme.cardColor,
        // Aligned logo image inside the AppBar header
        title: Image.asset(
          'assets/logo.png',
          height: 35,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Text(
              _titles[_currentIndex],
              style: const TextStyle(fontWeight: FontWeight.bold),
            );
          },
        ),
        actions: [
          // Theme toggler action button in the top AppBar
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
            ),
            tooltip: 'Toggle Theme',
            onPressed: () {
              // Trigger theme toggle callback which will be handled in main.dart
              // via a dynamic ThemeMode notifier or inherited widget.
              // For simplicity, we trigger the callback exposed by App state.
              AppThemeNotifier.of(context).toggleTheme();
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: theme.dividerColor,
            height: 1,
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.dividerColor,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          elevation: 0,
          backgroundColor: theme.cardColor,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: theme.unselectedWidgetColor.withOpacity(0.6),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_outlined),
              activeIcon: Icon(Icons.list_alt),
              label: 'Production',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Workers',
            ),
          ],
        ),
      ),
    );
  }
}

// InheritedWidget helper to access state changes from main.dart
class AppThemeNotifier extends InheritedWidget {
  final Function() toggleTheme;

  const AppThemeNotifier({
    Key? key,
    required this.toggleTheme,
    required Widget child,
  }) : super(key: key, child: child);

  static AppThemeNotifier of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<AppThemeNotifier>();
    assert(result != null, 'No AppThemeNotifier found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(AppThemeNotifier oldWidget) => false;
}
