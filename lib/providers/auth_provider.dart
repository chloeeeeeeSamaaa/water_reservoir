import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _user?.isAdmin ?? false;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ─── Google Sign In ───────────────────────────────────────────
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _setError(null);
    try {
      final userModel = await _authService.signInWithGoogle();
      if (userModel != null) {
        _user = userModel;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Email Login ──────────────────────────────────────────────
  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final userModel = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      if (userModel != null) {
        _user = userModel;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Register ─────────────────────────────────────────────────
  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final userModel = await _authService.registerWithEmail(
        name: name,
        email: email,
        password: password,
      );
      if (userModel != null) {
        _user = userModel;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Load User on App Start ───────────────────────────────────
  Future<void> loadUser(String uid) async {
    _setLoading(true);
    try {
      final userModel = await _authService.fetchUserModel(uid);
      _user = userModel;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // ─── Update Name ─────────────────────────────────────────────
  Future<void> updateName(String newName) async {
    if (_user == null) return;
    await _authService.updateName(_user!.uid, newName);
    _user = UserModel(
      uid: _user!.uid,
      name: newName,
      email: _user!.email,
      role: _user!.role,
      createdAt: _user!.createdAt,
    );
    notifyListeners();
  }

  // ─── Sign Out ─────────────────────────────────────────────────
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }
}