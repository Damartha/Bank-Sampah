// file: lib/Admin/form_daur_ulang.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Wajib untuk FilteringTextInputFormatter
import 'package:provider/provider.dart';

import 'beranda_admin.dart'; 
import '../models/order_model.dart'; // Pastikan path ke RecycleOrderModel ini benar
import '../providers/trash_provider.dart'; 

class FormDaurUlang extends StatefulWidget {
  final OrderModel order;
  final String officerName = "Nama Petugas Saat Ini"; 

  const FormDaurUlang({
    required this.order, 
    super.key
  });

  @override
  State<FormDaurUlang> createState() => _FormDaurUlangState();
}

class _FormDaurUlangState extends State<FormDaurUlang> {
  final _formKey = GlobalKey<FormState>();

  // 🎯 Menggunakan Controller untuk mengelola input berat dengan aman
  final List<Map<String, dynamic>> _items = [
    {'jenis': '', 'beratController': TextEditingController()},
  ];

  final List<String> jenisSampah = [
    'plastik', 'kertas', 'kaleng'
  ];

  @override
  void dispose() {
    // Membersihkan semua controller saat widget dibuang (Penting!)
    for (var item in _items) {
      (item['beratController'] as TextEditingController).dispose();
    }
    super.dispose();
  }

  void _tambahItem() {
    setState(() {
      _items.add({'jenis': '', 'beratController': TextEditingController()});
    });
  }

  void _kurangItem() {
    if (_items.length > 1) { 
      setState(() {
        // Hapus controller yang terkait sebelum menghapus item
        (_items.last['beratController'] as TextEditingController).dispose();
        _items.removeLast();
      });
    }
  }

  // Fungsi Unggah Data Utama
  void _unggahData(TrashProvider provider) async {
    List<Map<String, dynamic>> dataToUpload = []; 

    // 1. Kumpulkan data dan lakukan validasi parsing
    for (var item in _items) {
      final jenis = item['jenis'] as String?;
      final beratController = item['beratController'] as TextEditingController;
      final beratString = beratController.text.trim();
      
      final int? beratInt = int.tryParse(beratString); // Parsing ke INT

      // Validasi Jenis
      if (jenis == null || jenis.isEmpty) {
        _showSimpleDialog('Validasi Gagal', 'Mohon pilih Jenis Sampah untuk setiap item.', isError: true);
        return;
      }
      
      // Validasi Berat (harus INT dan positif)
      if (beratInt == null || beratInt <= 0) {
        final itemIndex = _items.indexOf(item) + 1;
        _showSimpleDialog('Validasi Berat Item $itemIndex', 'Berat sampah harus berupa angka bilangan bulat positif (kg).', isError: true);
        return;
      }

      dataToUpload.add({'trash_type': jenis, 'weight': beratInt}); 
    }
    
    // 2. Unggah setiap item (sekuensial)
    int successCount = 0;
    
    for (var dataEntry in dataToUpload.asMap().entries) {
      final data = dataEntry.value; 
      
      // Panggil provider dengan tipe data INT yang sudah divalidasi
      final success = await provider.uploadTrashSold(
        trashType: data['trash_type'] as String, 
        weight: data['weight'] is int ? data['weight'] : int.parse(data['weight'].toString()),
        email: widget.order.user.email, 
      );

      if (success) {
        successCount++;
      } else {
        // Hentikan dan tampilkan error spesifik
        final itemIndex = dataEntry.key + 1;
        _showSimpleDialog('Unggah Gagal (Item $itemIndex)', 
          'Gagal mengunggah item ${data['trash_type']}. Pesan Error: ${provider.errorMessage}', 
          isError: true);
        return; 
      }
    }
    
    // 3. Tampilkan Hasil jika semua berhasil
    _showSuccessDialog(successCount);
  }
  
  void _showSuccessDialog(int count) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Berhasil", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
        content: Text("$count item data sampah berhasil disimpan untuk order #${widget.order.id}."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AdminHomePage()),
              );
            },
            child: const Text("OK", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showSimpleDialog(String title, String content, {bool isError = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: TextStyle(color: isError ? Colors.red : Colors.green)),
        content: Text(content),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup")),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    
    return Consumer<TrashProvider>(
      builder: (context, provider, child) {
        final order = widget.order; 
        
        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: AppBar(
            automaticallyImplyLeading: false, 
            backgroundColor: Colors.white,
            elevation: 1,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.green),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Row(
              children: [
                Text("Bank ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                Text("Sampah", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form( 
              key: _formKey,
              child: Column(
                children: [
                  // Header Transaksi
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.green.shade200, width: 1.2),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.green.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.receipt_long, color: Colors.green, size: 26),
                        const SizedBox(width: 10),
                        Text(
                          "Transaksi Daur Ulang Order #${order.id}",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Form utama
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                      boxShadow: [
                        BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Detail Order
                        Text.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 15), 
                            children: [
                              const TextSpan(text: "Nama : ", style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(text: "${order.user.name}\n"), 
                              const TextSpan(text: "Email : ", style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(text: "${order.user.email}\n"), 
                              const TextSpan(text: "Nama Petugas : ", style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(text: widget.officerName), 
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Catatan Pelanggan (jika ada)
                        if (order.additionalNote.isNotEmpty && order.additionalNote != 'Tidak ada catatan') 
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Text("Catatan Pelanggan: ${order.additionalNote}", style: const TextStyle(fontStyle: FontStyle.italic)),
                          ),

                        // List item jenis sampah
                        ..._items.asMap().entries.map((entry) {
                          int index = entry.key;
                          var item = entry.value;
                          TextEditingController beratController = item['beratController'] as TextEditingController;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.green.shade100),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Dropdown Jenis Sampah
                                DropdownButtonFormField<String>(
                                  value: item['jenis'].isEmpty ? null : item['jenis'] as String, 
                                  decoration: InputDecoration(
                                    labelText: "Jenis Sampah ${index + 1}",
                                    labelStyle: TextStyle(color: Colors.green.shade800),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  items: jenisSampah.map((String value) {
                                    return DropdownMenuItem<String>(value: value, child: Text(value));
                                  }).toList(),
                                  onChanged: (newValue) {
                                    setState(() {
                                      _items[index]['jenis'] = newValue!;
                                    });
                                  },
                                ),
                                const SizedBox(height: 10),
                                
                                // Textfield Berat
                                TextFormField(
                                  controller: beratController, 
                                  keyboardType: TextInputType.number, 
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly, // Memastikan hanya input bilangan bulat
                                  ],
                                  decoration: InputDecoration(
                                    labelText: "Berat (kg) [Hanya Angka Bulat]",
                                    labelStyle: TextStyle(color: Colors.green.shade800),
                                    hintText: "Masukkan berat sampah (misal: 5)",
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),

                        const SizedBox(height: 10),

                        // Tombol tambah & kurang
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _tambahItem,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade600,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.add, color: Colors.white),
                              label: const Text("Tambah", style: TextStyle(color: Colors.white)),
                            ),
                            ElevatedButton.icon(
                              onPressed: _kurangItem,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade600,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.remove, color: Colors.white),
                              label: const Text("Kurang", style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Tombol unggah
                        Center(
                          child: ElevatedButton(
                            // Menonaktifkan tombol saat proses unggah sedang berjalan
                            onPressed: provider.isLoading ? null : () => _unggahData(provider), 
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber.shade400,
                              padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: provider.isLoading 
                                ? const CircularProgressIndicator(color: Colors.black) 
                                : const Text("Unggah", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}