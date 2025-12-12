// file: lib/Admin/daur_ulang_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order_model.dart';
import '../providers/order_provider.dart'; // Asumsi ini OrderAdminProvider
import 'form_daur_ulang.dart';

// ========================================================
// HELPER FUNCTIONS (Filtering logic)
// ========================================================

String _formatStatus(String status) {
  if (status.isEmpty) return 'Tidak Diketahui';
  return status.substring(0, 1).toUpperCase() + status.substring(1).toLowerCase();
}

MaterialColor _getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
    case 'processing':
      return Colors.blue;
    case 'confirmed':
    case 'success':
      return Colors.green;
    case 'cancel':
      return Colors.red;
    default:
      return Colors.grey;
  }
}

IconData _getStatusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return Icons.access_time;
    case 'processing':
    case 'confirmed':
    case 'success':
      return Icons.check_circle_outline;
    case 'cancel':
      return Icons.cancel_outlined;
    default:
      return Icons.person;
  }
}

// 🎯 FUNGSI FILTER: Order yang siap diisi form (Confirmed/Processing)
bool _needsFormInput(OrderModel order) {
  final status = order.status.toLowerCase();
  return status == 'confirmed' || status == 'processing';
}


// ========================================================
// HALAMAN DAUR ULANG UTAMA (StatefulWidget)
// ========================================================
class DaurUlangPage extends StatefulWidget {
  const DaurUlangPage({super.key});

  @override
  State<DaurUlangPage> createState() => _DaurUlangPageState();
}

class _DaurUlangPageState extends State<DaurUlangPage> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Memuat order saat halaman pertama kali dibuka
      Provider.of<OrderAdminProvider>(context, listen: false).fetchOrders();
    });
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Memastikan kita menggunakan OrderAdminProvider
    return Consumer<OrderAdminProvider>(
      builder: (context, provider, child) {
        final bool isLoading = provider.isLoading;
        
        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 1,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.green),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Row(
              children: [
                Text('Bank ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                Text('Sampah', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.green),
                onPressed: isLoading ? null : () => provider.fetchOrders(),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200, width: 1.2),
                    boxShadow: [
                      BoxShadow(color: Colors.green.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.recycling_rounded, color: Colors.green, size: 28),
                      SizedBox(width: 10),
                      Text('Daftar Order Penjemputan',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.green)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Bagian Daftar Order (Consumer)
                Expanded(
                  child: _buildOrderList(context, provider, isLoading),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderList(BuildContext context, OrderAdminProvider provider, bool isLoading) {
    // 🎯 FILTER ORDER: Tampilkan order yang Pending (untuk diverifikasi) dan Processing/Confirmed (untuk diisi form)
    final List<OrderModel> filteredOrders = provider.orders.where((order) {
        return order.status.toLowerCase() == 'pending' || _needsFormInput(order);
    }).toList();


    if (isLoading && filteredOrders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(child: Text(
        provider.errorMessage!,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
      ));
    }

    if (filteredOrders.isEmpty) {
      return const Center(child: Text("Tidak ada order yang membutuhkan aksi saat ini."));
    }

    // Tampilkan daftar order yang sudah difilter
    return ListView.builder(
      itemCount: filteredOrders.length,
      itemBuilder: (context, index) {
        final order = filteredOrders[index];
        
        // Memanggil fungsi verifikasi dari provider
        void handleVerification() async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Konfirmasi Order'),
                content: Text('Anda yakin ingin mengubah status order #${order.id} menjadi "Diproses"?'),
                actions: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
                  ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Konfirmasi')),
                ],
              ),
            );

            if (confirm == true) {
              final success = await provider.verifyOrder(orderId: order.id);
              if (success) {
                // 🎯 REVISI: NAVIGASI KE FORM SETELAH VERIFIKASI SUKSES
                _showSnackbar('Order #${order.id} berhasil dikonfirmasi! Memuat formulir input data...', isError: false);
                
                // Navigasi ke FormDaurUlang, membawa objek order yang baru dikonfirmasi
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FormDaurUlang(order: order), 
                  ),
                ).then((_) {
                   // Muat ulang data saat kembali dari form, agar list ter-update
                   provider.fetchOrders(); 
                });
                
              } else {
                _showSnackbar(provider.errorMessage ?? 'Verifikasi gagal. Coba lagi.', isError: true);
              }
            }
          }
        
        // 🎯 Cek apakah order sudah verified dan siap diisi form
        final bool isReadyForForm = _needsFormInput(order);
        
        return OrderItemCard(
          order: order, 
          isLoading: isLoading, 
          onVerify: handleVerification, 
          // Jika status sudah processing, onTap akan mengarah ke form
          onTap: isReadyForForm ? () => _navigateToForm(context, order) : null,
        );
      },
    );
  }
  
  // Helper navigasi ke form, digunakan jika card diklik
  void _navigateToForm(BuildContext context, OrderModel order) {
     Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormDaurUlang(order: order), 
      ),
    );
  }
}

// ========================================================
// WIDGET BARIS ITEM ORDER (OrderItemCard)
// ========================================================
class OrderItemCard extends StatelessWidget {
  final OrderModel order;
  final bool isLoading;
  final VoidCallback onVerify;
  final VoidCallback? onTap; // Tambahkan onTap opsional

  const OrderItemCard({
    required this.order,
    required this.isLoading,
    required this.onVerify,
    this.onTap, // Terima onTap
    super.key
  });

  @override
  Widget build(BuildContext context) {
    final String displayName = order.user.name ?? "N/A";
    final String displayLocation = order.takeLocation;
    final String displayNote = order.additionalNote;
    final String displayStatus = _formatStatus(order.status);
    final Color statusColor = _getStatusColor(order.status);
    
    final bool isConfirmed = _needsFormInput(order); // Confirmed atau processing
    final bool isPendingVerification = order.status.toLowerCase() == 'pending';

    return GestureDetector(
      // 🎯 Gunakan onTap yang dilewatkan dari parent
      onTap: onTap, 
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          // Batas card menggunakan warna status
          border: Border.all(color: statusColor, width: 1.5), 
          boxShadow: [
            BoxShadow(color: statusColor.withOpacity(0.15), blurRadius: 5, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ikon Status di sebelah kiri
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
              child: Icon(_getStatusIcon(order.status), color: statusColor, size: 28),
            ),
            const SizedBox(width: 12),

            // Informasi Order
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName, 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black)),
                  const SizedBox(height: 4),
                  Text("Lokasi: $displayLocation", style: TextStyle(color: Colors.grey.shade700)),
                  Text("Catatan: $displayNote", style: TextStyle(color: Colors.grey.shade700)),
                  Text(
                    "Status: $displayStatus", 
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            // Kolom Aksi (Verifikasi & Form)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Kotak Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    order.status.toUpperCase(), 
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // 1. Tombol Input Form (Hanya tampil jika sudah Confirmed/Processing)
                if (isConfirmed)
                  IconButton(
                    icon: const Icon(Icons.receipt_long, color: Colors.amber, size: 28),
                    tooltip: 'Input Data Sampah',
                    // Aksi tombol ini sekarang hanya navigasi ke Form
                    onPressed: onTap, 
                  ),
                
                // 2. Ikon Verifikasi (Hanya tampil jika 'pending')
                if (isPendingVerification)
                  IconButton(
                    icon: isLoading 
                        ? SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blue))
                        : Icon(Icons.check_circle_outline, color: Colors.green.shade700, size: 28),
                    tooltip: 'Verifikasi Order',
                    onPressed: isLoading ? null : onVerify,
                  )
                else if (!isPendingVerification && !isConfirmed)
                  // Tampilkan ikon status selesai/cancel yang sudah final
                  const Icon(Icons.check_box, color: Colors.grey, size: 28),
              ],
            ),
          ],
        ),
      ),
    );
  }
}