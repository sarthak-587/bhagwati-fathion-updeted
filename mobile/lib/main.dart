import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getString('themeMode') == 'dark';

  runApp(App(initialIsDark: isDark));
}

class App extends StatefulWidget {
  final bool initialIsDark;

  const App({Key? key, required this.initialIsDark}) : super(key: key);

  @override
  _AppState createState() => _AppState();
}

class _AppState extends State<App> {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.initialIsDark;
  }

  void _toggleTheme() async {
    setState(() {
      _isDark = !_isDark;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', _isDark ? 'dark' : 'light');
  }

  @override
  Widget build(BuildContext context) {
    // Premium custom HSL-tailored Light theme matching the web design system
    final lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: const Color(0xFF4F46E5), // Indigo
      scaffoldBackgroundColor: const Color(0xFFF8FAFC), // Slate 50
      cardColor: Colors.white,
      dividerColor: const Color(0xFFE2E8F0), // Slate 200
      unselectedWidgetColor: const Color(0xFF475569), // Slate 600
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4F46E5),
        primary: const Color(0xFF4F46E5),
        secondary: const Color(0xFF0EA5E9), // Sky Blue
        surface: Colors.white,
        background: const Color(0xFFF8FAFC),
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF0F172A), // Slate 900
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFF0F172A), fontFamily: 'Outfit'),
        bodyMedium: TextStyle(color: Color(0xFF475569), fontFamily: 'Outfit'),
        titleLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontFamily: 'Outfit'),
      ),
    );

    // Premium custom Dark theme matching the web dark mode
    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF818CF8), // Indigo light
      scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900
      cardColor: const Color(0xFF1E293B), // Slate 800
      dividerColor: const Color(0xFF334155), // Slate 700
      unselectedWidgetColor: const Color(0xFF94A3B8), // Slate 400
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF818CF8),
        primary: const Color(0xFF818CF8),
        secondary: const Color(0xFF38BDF8), // Sky Blue light
        surface: const Color(0xFF1E293B),
        background: const Color(0xFF0F172A),
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E293B),
        foregroundColor: Color(0xFFF8FAFC), // Slate 50
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFFF8FAFC), fontFamily: 'Outfit'),
        bodyMedium: TextStyle(color: Color(0xFF94A3B8), fontFamily: 'Outfit'),
        titleLarge: TextStyle(color: Color(0xFFF8FAFC), fontWeight: FontWeight.bold, fontFamily: 'Outfit'),
      ),
    );

    return AppThemeNotifier(
      toggleTheme: _toggleTheme,
      child: MaterialApp(
        title: 'Bhagwati Fashion Production Control',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
        home: const SplashScreen(),
      ),
    );
  }
}
