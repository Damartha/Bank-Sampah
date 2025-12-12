import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; 
import 'package:latlong2/latlong.dart'; 
import 'package:geocoding/geocoding.dart'; 
import 'package:geolocator/geolocator.dart'; 
import 'package:provider/provider.dart';
import 'package:bank_sampah/Provider/user_provider.dart';
import 'package:bank_sampah/Service/call_service.dart';

class ServicePage extends StatefulWidget {
  final String serviceType;
  const ServicePage({super.key, required this.serviceType});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final TextEditingController locationController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final MapController _mapController = MapController();
  
  // Koordinat Default (Misal: Tabanan/Bali)
  LatLng _currentCenter = const LatLng(-8.542735, 115.122822); 
  
  bool isLoading = false;
  bool isGettingAddress = false; 

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    locationController.dispose();
    noteController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    Position position = await Geolocator.getCurrentPosition();
    _mapController.move(LatLng(position.latitude, position.longitude), 16.0);
    _updateAddressFromCoordinates(position.latitude, position.longitude);
  }

  Future<void> _updateAddressFromCoordinates(double lat, double long) async {
    setState(() => isGettingAddress = true);
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, long);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        // Format alamat yang lebih rapi
        String street = place.street ?? "";
        String subLocality = place.subLocality ?? "";
        String locality = place.locality ?? "";
        
        // Membersihkan alamat jika ada nama jalan yang duplikat
        String address = "$street, $subLocality, $locality";
        if(street.isEmpty) address = "$subLocality, $locality";

        locationController.text = address;
        setState(() => _currentCenter = LatLng(lat, long));
      }
    } catch (e) {
      debugPrint("Gagal ambil alamat: $e");
    } finally {
      setState(() => isGettingAddress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDaurUlang = widget.serviceType.contains('daur');
    final Color primaryColor = isDaurUlang ? const Color(0xFF2E7D32) : Colors.teal;

    return Scaffold(
      // Body extend behind AppBar dihapus karena kita pakai Stack full screen
      resizeToAvoidBottomInset: true, // Agar keyboard tidak menutupi UI
      body: Stack(
        children: [
          // --- LAYER 1: PETA FULL SCREEN ---
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 16.0,
              onMapEvent: (MapEvent event) {
                if (event is MapEventMoveEnd) {
                  _updateAddressFromCoordinates(
                    event.camera.center.latitude, 
                    event.camera.center.longitude
                  );
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.bank_sampah',
              ),
            ],
          ),

          // --- LAYER 2: TOMBOL BACK & JUDUL (FLOATING TOP) ---
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              children: [
                // Tombol Back Bulat
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0,2))]
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 15),
                // Judul Halaman (Card kecil transparan)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(25),
                     boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0,2))]
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(isDaurUlang ? Icons.recycling : Icons.cleaning_services, 
                        color: primaryColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        isDaurUlang ? "Jemput Daur Ulang" : "Jasa Kebersihan",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),

          // --- LAYER 3: PIN DI TENGAH (CENTER) ---
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40), // Angkat sedikit agar ujung pin pas di tengah
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on, size: 50, color: primaryColor),
                  // Bayangan kecil di bawah pin
                  Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- LAYER 4: TOMBOL GPS (FLOATING RIGHT) ---
          Positioned(
            right: 20,
            bottom: 340, // Di atas panel bawah (sesuaikan tinggi panel)
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              foregroundColor: primaryColor,
              onPressed: _getCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),

          // --- LAYER 5: PANEL BAWAH (BOTTOM SHEET) ---
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Indikator Drag (Garis kecil)
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2)
                      ),
                    ),
                  ),

                  // 1. Alamat Terdeteksi
                  const Text("Lokasi Penjemputan", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.map, color: primaryColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: locationController,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            maxLines: 2,
                            minLines: 1,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: "Mengambil lokasi...",
                              suffixIcon: isGettingAddress 
                                ? const SizedBox(width: 15, height: 15, child: Center(child: CircularProgressIndicator(strokeWidth: 2))) 
                                : null
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Catatan Tambahan
                  const Text("Detail / Patokan (Opsional)", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[50],
                      hintText: "Contoh: Rumah pagar hitam, sebelah warung...",
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.edit_note, color: Colors.grey),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 3. Tombol Konfirmasi
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                      onPressed: (isLoading || isGettingAddress) ? null : _submitOrder,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Konfirmasi Lokasi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- LOGIC SUBMIT (TETAP SAMA) ---
  void _submitOrder() async {
    if (locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tunggu sebentar, lokasi sedang diambil...")));
      return;
    }

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sesi habis, silakan login ulang.")));
      return;
    }

    setState(() => isLoading = true);

    final bool isDaurUlang = widget.serviceType.contains('daur');
    final String typeToSend = isDaurUlang ? 'daurulang' : 'angkutsampah';

    final service = CallServiceApi();
    
    // Simpan referensi context agar aman digunakan setelah await
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final result = await service.createCallService(
        type: typeToSend,
        takeLocation: locationController.text.trim(),
        additionalNote: noteController.text.trim(),
        userId: user.id,
      );

      if (!mounted) return; // Cek apakah widget masih ada

      setState(() => isLoading = false);

      if (result != null) {
        messenger.showSnackBar(
          SnackBar(
            content: const Text("Berhasil! Petugas akan segera meluncur."),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating, // SnackBar melayang lebih modern
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(20),
          ),
        );
        navigator.pop();
      } else {
        throw Exception("Gagal membuat request");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      messenger.showSnackBar(
        SnackBar(
          content: const Text("Gagal memproses. Coba lagi nanti."),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(20),
        ),
      );
    }
  }
}