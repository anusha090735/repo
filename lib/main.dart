// lib/main.dart
import 'package:flutter/material.dart';
import 'login_page.dart';
import 'signup_page.dart';
import 'forgot_password_page.dart';
import 'home_page.dart';
import 'auth_service.dart';
import 'settings.dart'; // <-- for themeController

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    // Listen to themeController and rebuild MaterialApp when theme changes
    return AnimatedBuilder(
      animation: themeController,


      builder: (context, _) {
        return MaterialApp(
          title: 'Pasupu & kumkum',
          debugShowCheckedModeBanner: false,

          // LIGHT THEME (your design)
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor:
                const Color(0xFFC21807), // Red color for Kumkum theme
            scaffoldBackgroundColor:
                const Color(0xFFFFFDD0), // Cream background
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFC21807),
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.white),
              titleTextStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            inputDecorationTheme: const InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC21807),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              ),
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFC21807),
              brightness: Brightness.light,
            ),
          ),

          // DARK THEME
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFFC21807),
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.white),
              titleTextStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            inputDecorationTheme: const InputDecorationTheme(
              filled: true,
              fillColor: Color(0xFF1E1E1E),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC21807),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              ),
            ),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFC21807),
              brightness: Brightness.dark,
            ),
          ),

          // 👇 Controlled from SettingsPage switch
          themeMode: themeController.themeMode,

          initialRoute: '/',
          routes: {
            '/': (context) => SplashPage(authService: _authService),
            '/login': (context) => LoginPage(authService: _authService),
            '/signup': (context) => SignupPage(authService: _authService),
            '/forgot': (context) =>
                ForgotPasswordPage(authService: _authService),
            '/home': (context) => HomePage(authService: _authService),
          },
        );
      },
    );
  }
}

class SplashPage extends StatefulWidget {
  final AuthService authService;
  const SplashPage({Key? key, required this.authService}) : super(key: key);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    final loggedIn = await widget.authService.isSignedIn();
    if (loggedIn) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC21807),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite,
                size: 60,
                color: Color(0xFFC21807),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Kumkum & Pasupu',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Love in every moment',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
