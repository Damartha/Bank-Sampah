import 'dart:io'; // WAJIB: Tambahkan ini untuk menangani File gambar
import 'package:flutter/material.dart';
import 'package:bank_sampah/Models/model_user.dart';
import 'package:bank_sampah/Service/auth_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  final AuthService _authService = AuthService();

  // --- GETTERS ---
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  int get currentPoints => _user?.currentPoints ?? 0;
  String get userName => _user?.name ?? "";
  String get userEmail => _user?.email ?? "-";
  String? get profileImage => _user?.profilePicture;

  // --------------------------
  // LOGIN USER
  // --------------------------
  Future<bool> loginUser(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final loggedUser = await _authService.login(email, password);
      if (loggedUser != null) {
        _user = loggedUser;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("🔥 Login error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --------------------------
  // FETCH PROFILE (Return bool)
  // --------------------------
  Future<bool> fetchProfile() async {
    try {
      final profile = await _authService.getProfile();
      if (profile != null) {
        _user = profile;
        notifyListeners();
        return true; 
      } else {
        await logout();
        return false; 
      }
    } catch (e) {
      debugPrint("⚠️ Error fetch profile: $e");
      return false; 
    }
  }

  // --------------------------
  // UPDATE USER PROFILE (BARU)
  // --------------------------
  // Di dalam class UserProvider

  Future<bool> updateUserProfile({
    required String name,        // BARU
    required String email,       // BARU
    required String phoneNumber,
    required String address,
    File? profilePicture,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Panggil Service dengan data lengkap
      final updatedUser = await _authService.updateProfile(
        name: name,             // Teruskan Nama
        email: email,           // Teruskan Email
        phoneNumber: phoneNumber,
        address: address,
        profilePicture: profilePicture,
      );

      _user = updatedUser;
      return true;
    } catch (e) {
      debugPrint("❌ Gagal Update Profile Provider: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  // --------------------------
  // AUTO LOGIN / LOAD SESSION 
  // --------------------------
  Future<bool> loadUserSession() async {
    return await fetchProfile();
  }

  // --------------------------
  // LOGOUT
  // --------------------------
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  // Helper manual jika ingin update user tanpa API (jarang dipakai jika sudah ada updateUserProfile)
  void updateUser(UserModel updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }
}