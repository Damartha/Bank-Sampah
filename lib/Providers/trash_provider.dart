// file: lib/providers/trash_provider.dart

import 'package:flutter/material.dart';
import '../models/trash_model.dart';
import '../services/trash_service.dart';

class TrashProvider with ChangeNotifier {
  final TrashService _service = TrashService();

  List<TrashModel> _trashList = [];
  bool _loading = false;
  String? _error;

  List<TrashModel> get trashList => _trashList;
  bool get isLoading => _loading;
  String? get errorMessage => _error;

  // 🗑️ Fungsi untuk mengunggah data sampah
  Future<bool> uploadTrashSold({
    required String trashType,
    required int weight, // 🎯 Sudah INT, sesuai Service
    required String email,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.createTrashSold(
        trashType: trashType,
        weight: weight,
        email: email,
      );

      return true;
    } catch (e) {
      // Ambil pesan error yang lebih bersih
      _error = e.toString().contains("Exception:") ? e.toString().replaceFirst("Exception: ", "") : "Terjadi kesalahan saat mengunggah data.";
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // 📜 Fungsi untuk memuat data riwayat penjualan sampah
  Future<void> loadTrashSold() async {
    if (_loading) return; // Mencegah permintaan ganda

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      // Asumsi _service.getAllTrashSold() mengembalikan List<TrashModel>
      final data = await _service.getAllTrashSold(); 
      _trashList = data;
    } catch (e) {
      _error = e.toString().contains("Exception:") ? e.toString().replaceFirst("Exception: ", "") : "Gagal memuat data riwayat.";
    }

    _loading = false;
    notifyListeners();
  }
}