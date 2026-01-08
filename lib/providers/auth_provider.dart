import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../model/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  User? _user; // Menyimpan data user yang sedang login
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  // Login Function
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _apiService.login(email, password);
      _isLoading = false;
      notifyListeners();
      return true; // Berhasil
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow; // Lempar error ke UI biar bisa munculin SnackBar
    }
  }

  // Register Function
  Future<bool> register(String name, String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.register(name, email, password, role);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Logout
  void logout() {
    _user = null;
    notifyListeners();
  }
}