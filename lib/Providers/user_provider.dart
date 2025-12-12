import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _service = UserService();

  // ========================
  // PROFILE
  // ========================
  UserModel? _profile;
  bool _loading = false;
  String? _error;

  UserModel? get profile => _profile;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> getProfile() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _service.getProfile();
    } catch (e) {
      _error = e.toString();
    }

    _loading = false;
    notifyListeners();
  }

  // ========================
  // MASYARAKAT
  // ========================
  List<UserModel> _masyarakat = [];
  bool _loadingMasyarakat = false;
  String? _errorMasyarakat;

  List<UserModel> get masyarakat => _masyarakat;
  bool get loadingMasyarakat => _loadingMasyarakat;
  String? get errorMasyarakat => _errorMasyarakat;

  Future<void> loadMasyarakat() async {
    _loadingMasyarakat = true;
    _errorMasyarakat = null;
    notifyListeners();

    try {
      _masyarakat = await _service.getMasyarakat();
    } catch (e) {
      _errorMasyarakat = e.toString();
    }

    _loadingMasyarakat = false;
    notifyListeners();
  }
  
}
