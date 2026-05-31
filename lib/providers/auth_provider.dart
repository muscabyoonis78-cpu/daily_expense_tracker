import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class AuthProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  String? _userName;
  String? get userName => _userName;

  AuthProvider() {
    _init();
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      _user = data.session?.user;
      if (_user != null) {
        _fetchProfile();
      } else {
        _userName = null;
        notifyListeners();
      }
    });
  }

  Future<void> _init() async {
    _user = _supabaseService.currentUser;
    if (_user != null) {
      await _fetchProfile();
    }
  }

  Future<void> _fetchProfile() async {
    final profile = await _supabaseService.getUserProfile();
    if (profile != null) {
      _userName = profile['full_name'];
    } else {
      // Fallback to metadata
      _userName = _user?.userMetadata?['full_name'];
    }
    notifyListeners();
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _supabaseService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getErrorMessage(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _supabaseService.signUp(email, password, name);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getErrorMessage(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _supabaseService.signOut();
  }

  String _getErrorMessage(String error) {
    if (error.contains('Invalid login credentials')) {
      return "Invalid email or password.";
    } else if (error.contains('already registered')) {
      return "This email is already registered.";
    } else if (error.contains('Password should be at least')) {
      return "Password should be at least 6 characters.";
    }
    return "Error: $error";
  }
}
