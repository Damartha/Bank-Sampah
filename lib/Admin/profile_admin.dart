import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../widgets/admin_sidebar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int selectedIndex = 1;
  bool isLoaded = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isLoaded) {
        Provider.of<UserProvider>(context, listen: false).getProfile();
        isLoaded = true;
      }
    });
  }

  void _onItemSelected(int index) {
    setState(() {
      selectedIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, "/admin_home");
        break;

      case 1:
        // Stay on profile page
        break;

      case 2:
        Navigator.pushReplacementNamed(context, "/riwayat_admin");
        break;

      case 3:
        Navigator.pushReplacementNamed(context, "/transaksi_admin");
        break;

      case 4:
        Navigator.pushReplacementNamed(context, "/login");
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          "Profile Admin",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      drawer: Sidebar(
        selectedIndex: selectedIndex,
        onItemSelected: _onItemSelected,
      ),
      body: SafeArea(child: _buildBody(prov)),
    );
  }

  Widget _buildBody(UserProvider prov) {
    if (prov.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (prov.error != null) {
      return Center(
        child: Text(
          prov.error!,
          style: const TextStyle(color: Colors.red, fontSize: 16),
        ),
      );
    }

    final user = prov.profile;

    if (user == null) {
      return const Center(
        child: Text("Data profil tidak ditemukan.", style: TextStyle(fontSize: 16)),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          // Foto Profil
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green,
                  backgroundImage: (user.profilePicture != null &&
                          user.profilePicture!.isNotEmpty)
                      ? NetworkImage(user.profilePicture!)
                      : null,
                  child: (user.profilePicture == null ||
                          user.profilePicture!.isEmpty)
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  user.name ?? "-",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email ?? "-",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Informasi Detail
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                _infoTile(Icons.badge_outlined, "Nama Lengkap", user.name ?? "-"),
                const Divider(),
                _infoTile(Icons.email_outlined, "Email", user.email ?? "-"),
                const Divider(),
                _infoTile(Icons.phone_android_outlined, "No. Telepon",
                    user.phoneNumber ?? "-"),
                const Divider(),
                _infoTile(Icons.person, "Role", user.role ?? "-"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.green.withOpacity(0.1),
        child: Icon(icon, color: Colors.green),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey.shade700),
      ),
    );
  }
}
