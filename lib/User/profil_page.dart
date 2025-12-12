import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

// Import file project Anda
import 'package:bank_sampah/widgets/bottom_nav_page.dart';
import 'package:bank_sampah/Provider/user_provider.dart';
import 'package:bank_sampah/User/login.dart';
import 'package:bank_sampah/Models/model_member.dart';
import 'package:bank_sampah/Service/membership_service.dart';
import 'package:bank_sampah/User/edit_profil_page.dart';
import 'package:bank_sampah/User/langganan_page.dart'; // Pastikan import ini ada

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late Future<Membership?> _membershipFuture;

  // GANTI DENGAN URL PENYIMPANAN GAMBAR ANDA
  final String _imageBaseUrl = "https://apibumdespereankauh.ikya.my.id/storage/";

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _membershipFuture = MembershipService().getMembership();

    // Refresh data user saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchProfile();
    });
  }

  // Fungsi Logout
  Future<void> _handleLogout() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Keluar"),
        content: const Text("Apakah Anda yakin ingin keluar dari aplikasi?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Keluar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            elevation: 0,
            backgroundColor: const Color(0xFF2E7D32),
            automaticallyImplyLeading: false,
            title: const Text(
              'Profil Saya',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                tooltip: 'Keluar Aplikasi',
                onPressed: _handleLogout,
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // 1. HEADER PROFILE
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 140,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 40,
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 55,
                                  backgroundColor: Colors.grey[200],
                                  backgroundImage: (user?.profilePicture != null && user!.profilePicture!.isNotEmpty)
                                      ? NetworkImage("$_imageBaseUrl${user.profilePicture}")
                                      : null,
                                  child: (user?.profilePicture == null || user!.profilePicture!.isEmpty)
                                      ? const Icon(Icons.person, size: 60, color: Colors.grey)
                                      : null,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const EditProfilePage()),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                    child: const Icon(Icons.edit, color: Colors.white, size: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 70),

                Text(
                  userProvider.userName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  user?.email ?? "-",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // 2. KARTU MEMBERSHIP (SUDAH DIPERBAIKI)
                      _buildMembershipCard(),

                      const SizedBox(height: 20),

                      // 3. INFORMASI PRIBADI
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Informasi Pribadi",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildListTile(Icons.phone, "Nomor Telepon", user?.phoneNumber ?? "-"),
                            Divider(height: 1, color: Colors.grey[100]),
                            _buildListTile(Icons.location_on, "Alamat / Banjar", user?.address ?? "-"),
                            Divider(height: 1, color: Colors.grey[100]),
                            _buildListTile(Icons.assignment_ind, "Role Akun", user?.role.toUpperCase() ?? "MEMBER"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // 4. TOMBOL EDIT PROFIL UTAMA
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const EditProfilePage()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 2,
                          ),
                          child: const Text(
                            "Edit Profil Lengkap",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const BottomNavBar(currentIndex: 2),
        );
      },
    );
  }

  // --- WIDGET HELPER ---

  // Widget Kartu Member (DIPERBAIKI: BISA DIKLIK)
  Widget _buildMembershipCard() {
    return FutureBuilder<Membership?>(
      future: _membershipFuture,
      builder: (context, snapshot) {
        bool isMember = false;
        String statusText = "Belum Menjadi Member";
        String dateText = "Klik untuk Berlangganan & Nikmati Fitur Lebih!";
        Color cardColor1 = Colors.grey.shade400;
        Color cardColor2 = Colors.grey.shade600;

        if (snapshot.hasData && snapshot.data != null) {
          isMember = true;
          statusText = "Member Premium";
          
          final membership = snapshot.data!;
          DateTime expiredDate = DateTime(
            membership.createdAt.year,
            membership.createdAt.month + 1,
            membership.createdAt.day,
          );
          String formattedDate = DateFormat('d MMMM yyyy', 'id_ID').format(expiredDate);
          dateText = "Aktif hingga: $formattedDate";

          // Warna Emas untuk member
          cardColor1 = const Color(0xFFF9A825); // Gold dark
          cardColor2 = const Color(0xFFFBC02D); // Gold light
        }

        // BUNGKUS DENGAN GESTURE DETECTOR
        return GestureDetector(
          onTap: () {
            if (!isMember) {
              // Navigasi ke Halaman Langganan jika belum member
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LanggananPage()),
              );
            }
          },
          child: Container(
            width: double.infinity,
            height: 100,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [cardColor1, cardColor2]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: cardColor1.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isMember ? Icons.workspace_premium : Icons.add_card_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        statusText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (!isMember)
                  const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildListTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.green[700], size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    );
  }
}