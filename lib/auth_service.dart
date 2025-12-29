// lib/auth_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // 🔗 Backend base URL
  static const String _baseUrl = 'http://localhost:8000';


  String? _currentUserEmail;
  String? _currentUsername;
  int? _currentUserId; // 🔑 IMPORTANT for profile table

  // ========================
  // SIGN UP
  // ========================
  Future<bool> signUp(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/signup'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        _currentUserId = data['id'];
        _currentUserEmail = data['email'];
        _currentUsername = _capitalize(data['name']);

        return true;
      }

      return false;
    } catch (e) {
      print('Signup error: $e');
      return false;
    }
  }

  // ========================
  // SIGN IN (CONNECTED TO BACKEND)
  // ========================
  Future<bool> signIn(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        _currentUserId = data['id'];
        _currentUserEmail = data['email'];
        _currentUsername = _capitalize(data['name']);

        return true;
      }

      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  // ========================
  // SIGN OUT
  // ========================
  Future<void> signOut() async {
    _currentUserEmail = null;
    _currentUsername = null;
    _currentUserId = null;
  }

  // ========================
  // CHECK SIGN IN
  // ========================
  Future<bool> isSignedIn() async {
    return _currentUserId != null;
  }

  // ========================
  // GETTERS
  // ========================
  String? get currentUser => _currentUserEmail;
  String get currentUsername => _currentUsername ?? 'User';
  int? get currentUserId => _currentUserId;

  // ========================
  // PROFILE APIs
  // ========================

  Future<Map<String, dynamic>?> getProfile(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/profile/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get profile error: $e');
      return null;
    }
  }

  Future<bool> createProfile(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Create profile error: $e');
      return false;
    }
  }

  Future<bool> updateProfile(int userId, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/profile/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Update profile error: $e');
      return false;
    }
  }

  // ========================
  // RESET PASSWORD (NOT IMPLEMENTED YET)
  // ========================
  Future<bool> resetPassword(String email) async {
    return false;
  }

  // ========================
  // HELPER
  // ========================
  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}
