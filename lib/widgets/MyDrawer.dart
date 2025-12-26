import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import หน้าต่างๆ
import 'package:example/screens/home_page.dart';
import 'package:example/screens/sample_list_page.dart';
import 'package:example/screens/scan_qrcode_page.dart';
import 'package:example/screens/login_page.dart';

class MyDrawer extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String activePage;

  const MyDrawer({
    Key? key,
    required this.userName,
    required this.userEmail,
    required this.activePage,
  }) : super(key: key);

  // ===== สีหลัก =====
  static const Color primaryBrown = Color(0xFF795548); // Brown 500
  static const Color activeBrown = Color(0xFF5D4037);  // Brown 700
  static const Color inactiveBrown = Color(0xFFBCAAA4); // Brown 200

  // --- ฟังก์ชันนำทาง ---
  void _navigate(BuildContext context, String targetPageName, Widget targetWidget) {
    Navigator.pop(context);
    if (activePage == targetPageName) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => targetWidget),
    );
  }

  // --- Logout ---
  Future<void> _handleLogout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (context.mounted) {
      Navigator.pop(context);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF5F5F5), // พื้นหลังอ่อน ๆ
      child: Column(
        children: [
          // ===== Header =====
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: primaryBrown,
            ),
            accountName: Text(
              userName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              userEmail,
              style: const TextStyle(color: Colors.white70),
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: primaryBrown),
            ),
          ),

          // ===== Home =====
          _buildMenuItem(
            context,
            icon: Icons.home,
            title: 'Home',
            isActive: activePage == 'Home',
            onTap: () => _navigate(context, 'Home', const HomePage()),
          ),

          // ===== Search =====
          _buildMenuItem(
            context,
            icon: Icons.search,
            title: 'Search',
            isActive: activePage == 'Search',
            onTap: () => _navigate(context, 'Search', const SampleListPage()),
          ),

          // ===== Scan =====
          _buildMenuItem(
            context,
            icon: Icons.qr_code_scanner,
            title: 'Scan QR Code',
            isActive: activePage == 'Scan',
            onTap: () => _navigate(context, 'Scan', const ScanQrcodePage()),
          ),

          const Spacer(),
          const Divider(),

          // ===== Logout =====
          ListTile(
            leading: const Icon(Icons.logout, color: activeBrown),
            title: const Text(
              "Logout",
              style: TextStyle(
                color: activeBrown,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () => _handleLogout(context),
          ),
        ],
      ),
    );
  }

  // ===== Widget เมนูกลาง =====
  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? activeBrown : inactiveBrown,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? activeBrown : Colors.black87,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: onTap,
    );
  }
}