import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/login_page.dart';
import 'screens/loading_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TvShowApp());
}

class TvShowApp extends StatelessWidget {
  const TvShowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TV Shows Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1113),
        cardColor: const Color(0xFF1A1E22),
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          secondary: Colors.amber,
          surface: Color(0xFF1A1E22),
        ),
      ),
      home: const SplashRouter(),
    );
  }
}

/// Mengecek status login di SharedPreferences dan meneruskan ke LoadingScreen
class SplashRouter extends StatefulWidget {
  const SplashRouter({super.key});

  @override
  State<SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<SplashRouter> {
  bool _isLoggedIn = false;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token')?.trim() ?? '';
    if (!mounted) return;
    setState(() {
      _isLoggedIn = token.isNotEmpty;
      _checked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const Scaffold(
        backgroundColor: Color(0xFF0E1113),
        body: Center(
          child: CircularProgressIndicator(color: Colors.amber),
        ),
      );
    }

    return LoadingScreen(
      duration: const Duration(milliseconds: 2200),
      nextBuilder: () =>
          _isLoggedIn ? const MainShell() : const LoginPage(),
    );
  }
}