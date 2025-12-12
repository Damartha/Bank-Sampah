// file: lib/providers/order_admin_provider.dart
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

class OrderAdminProvider extends ChangeNotifier {
  final OrderService _service = OrderService();
  
  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Fungsi untuk memuat daftar order daur ulang
  Future<void> fetchOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await _service.getAllRecycleOrders();
    } catch (e) {
      _errorMessage = 'Gagal memuat data: ${e.toString()}';
      print(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fungsi untuk memverifikasi order oleh Admin
  Future<bool> verifyOrder({required int orderId}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _service.confirmOrder(orderId: orderId);
      
      if (success) {
        // Jika berhasil, muat ulang daftar untuk mendapatkan status terbaru
        await fetchOrders(); 
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Gagal verifikasi order: ${e.toString()}';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}