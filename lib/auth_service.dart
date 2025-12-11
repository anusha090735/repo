// lib/auth_service.dart
import 'dart:async';

class AuthService {
  final Map<String, Map<String, String>> _users = {};
  String? _currentUserEmail;
  String? _currentUsername;

  AuthService() {
    _users['a@gmail.com'] = {
      'password': '@Anusha1917',
      'name': 'Anusha',
    };
  }

  Future<bool> signIn(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final user = _users[email.trim()];
    if (user == null) return false;
    if (user['password'] != password) return false;
    
    _currentUserEmail = email.trim();
    _currentUsername = user['name'] ?? email.split('@').first;
    
    if (_currentUsername != null && _currentUsername!.length > 1) {
      _currentUsername = _currentUsername![0].toUpperCase() +
          _currentUsername!.substring(1);
    }
    return true;
  }

  Future<bool> signUp(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final cleanEmail = email.trim();
    if (_users.containsKey(cleanEmail)) return false;
    
    _users[cleanEmail] = {
      'password': password,
      'name': name.trim().isEmpty ? cleanEmail.split('@').first : name.trim(),
    };
    
    _currentUserEmail = cleanEmail;
    _currentUsername = _users[cleanEmail]!['name'];
    return true;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUserEmail = null;
    _currentUsername = null;
  }

  Future<bool> isSignedIn() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _currentUserEmail != null;
  }

  String? get currentUser => _currentUserEmail;
  String? get currentUsername => _currentUsername ?? 'Kumkum';

  Future<bool> resetPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _users.containsKey(email.trim());
  }
}