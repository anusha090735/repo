// lib/settings.dart
import 'package:flutter/material.dart';

/// Global theme controller for the entire app.
/// Used in main.dart via [themeController].
class ThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  void setTheme(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }
}

// Global instance used across the app
final ThemeController themeController = ThemeController();

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    // read current value from global themeController
    _isDarkMode = themeController.themeMode == ThemeMode.dark;
  }

  void _onThemeToggle(bool value) {
    setState(() {
      _isDarkMode = value;
    });
    themeController.setTheme(
      value ? ThemeMode.dark : ThemeMode.light,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5DE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807),
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Appearance',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8B0000),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose how FLH app looks. You can switch between light and dark themes.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Light / Dark toggle
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: const Color(0xFFC21807).withOpacity(0.15),
                width: 1,
              ),
            ),
            child: SwitchListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(
                _isDarkMode ? 'Dark Theme' : 'Light Theme',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8B0000),
                ),
              ),
              subtitle: Text(
                _isDarkMode
                    ? 'Using dark colors, better for low light.'
                    : 'Using bright colors, better for daylight.',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
              secondary: Icon(
                _isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: const Color(0xFFC21807),
              ),
              value: _isDarkMode,
              activeColor: const Color(0xFFC21807),
              onChanged: _onThemeToggle,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Preview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8B0000),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isDarkMode ? const Color(0xFF303030) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  _isDarkMode
                      ? Icons.nights_stay_rounded
                      : Icons.wb_sunny_rounded,
                  color: _isDarkMode ? Colors.amber : const Color(0xFFC21807),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _isDarkMode
                        ? 'Dark theme is ON.\nBackgrounds will be darker, text will be lighter.'
                        : 'Light theme is ON.\nBackgrounds will be lighter, text will be darker.',
                    style: TextStyle(
                      fontSize: 13,
                      color: _isDarkMode ? Colors.white : Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
