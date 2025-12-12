// file: lib/Admin/jasa_kebersihan_page.dart

import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../models/order_model.dart';

// Helper functions (HARUS diletakkan di luar class)
String _formatStatus(String status) {
  if (status.isEmpty) return 'Tidak Diketahui';
  return status.substring(0, 1).toUpperCase() + status.substring(1).toLowerCase();
}

MaterialColor _getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return Colors.red;
    case 'confirmed':
    case 'success':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

IconData _getStatusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return Icons.access_time;
    case 'confirmed':
    case 'success':
      return Icons.check_circle_outline;
    default:
      return Icons.person;
  }
}


class JasaKebersihanPage extends StatefulWidget {
  const JasaKebersihanPage({super.key});

  @override
  State<JasaKebersihanPage> createState() => _JasaKebersihanPageState();
}

class _JasaKebersihanPageState extends State<JasaKebersihanPage> {
  final OrderService _service = OrderService();
  List<OrderModel> _requests = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _service.getTakeTrashRequests();

      setState(() {
        _requests = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
        _isLoading = false;
      });
    }
  }

  void _showConfirmationDialog(OrderModel request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Order"),
        content: Text(
            "Anda yakin ingin mengkonfirmasi order #${request.id} dari User ID ${request.userId}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text("Konfirmasi", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ).then((confirm) {
      if (confirm == true) {
        _confirmOrder(request.id);
      }
    });
  }

  Future<void> _confirmOrder(int orderId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _service.confirmOrder(orderId: orderId);

      if (success) {
        await _fetchData();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Order #$orderId berhasil dikonfirmasi!')),
        );
      } else {
        throw Exception("Konfirmasi gagal, coba lagi.");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                '❌ Gagal Konfirmasi Order: ${e.toString().replaceFirst("Exception: ", "")}')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            Text('Bank ',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize: 20)),
            Text('Sampah',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                    fontSize: 20)),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ================= HEADER =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cleaning_services_rounded,
                      color: Colors.blue, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    'Jasa Kebersihan (${_requests.length} Order)',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                        color: Colors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ================= TAMPILAN DATA BERDASARKAN STATE =================
            if (_isLoading && _requests.isEmpty)
              const Center(
                  child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(color: Colors.blue),
              ))
            else if (_errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        '❌ Error memuat data: $_errorMessage',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _fetchData,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Coba Lagi"),
                        style:
                            ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      ),
                    ],
                  ),
                ),
              )
            else if (_requests.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Tidak ada permintaan Jasa Kebersihan saat ini.',
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontStyle: FontStyle.italic),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _requests.length,
                  itemBuilder: (context, index) {
                    final OrderModel request = _requests[index];
                    
                    // Gunakan ServiceOrderCard yang baru
                    return ServiceOrderCard(
                      request: request,
                      isLoading: _isLoading, // Menggunakan state loading dari State
                      onConfirm: () => _showConfirmationDialog(request),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ========================================================
// WIDGET BARIS ITEM ORDER JASA KEBERSIHAN (Tambahkan ini)
// ========================================================
class ServiceOrderCard extends StatelessWidget {
  final OrderModel request;
  final bool isLoading;
  final VoidCallback onConfirm; 

  const ServiceOrderCard({
    required this.request,
    required this.isLoading,
    required this.onConfirm,
    super.key,
  });

  

  @override
  Widget build(BuildContext context) {
    final bool isPending = request.status.toLowerCase() == 'pending';
    final MaterialColor statusColor = _getStatusColor(request.status);

    return GestureDetector(
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: statusColor.shade300, width: 1.5),
          boxShadow: [
            BoxShadow(
                color: statusColor.withOpacity(0.15),
                blurRadius: 5,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ikon status
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(_getStatusIcon(request.status),
                  color: Colors.blue, size: 28),
            ),
            const SizedBox(width: 14),

            // Informasi Order
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${request.id} (User ID: ${request.userId})',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(request.takeLocation,
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 14)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.note_alt_outlined,
                          size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(request.additionalNote,
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 14)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Status: ${_formatStatus(request.status)}",
                    style: TextStyle(
                        color: statusColor.shade800, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // Kolom Status & Aksi Konfirmasi
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Kotak Status
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.shade100,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    request.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor.shade800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // IKON KONFIRMASI (Hanya tampil jika status 'pending')
                if (isPending)
                  IconButton(
                    icon: isLoading
                        ? SizedBox(
                            width: 30,
                            height: 30,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.green))
                        : Icon(Icons.check_circle_outline,
                            color: Colors.green.shade700, size: 30),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Konfirmasi Order',
                    onPressed: isLoading ? null : onConfirm,
                  )
                else
                  // Ikon jika status sudah dikonfirmasi/selesai
                  const Icon(Icons.check_box, color: Colors.green, size: 30),
              ],
            ),
          ],
        ),
      ),
    );
  }
}