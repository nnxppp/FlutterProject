import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import หน้าต่างๆ (ตรวจสอบ Path ให้ถูกต้องตามโปรเจคของคุณ)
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

  // === GREEN THEME CONFIG ===
  static const Color kPrimaryGreen =
      Color(0xFF006A4E); // เขียวหลัก (Header, Text, Icon)
  static const Color kSoftGreen = Color(0xFFF4F9F4); // พื้นหลัง Drawer
  static const Color kCardGreen =
      Color(0xFFE8F3EE); // พื้นหลังปุ่มที่ถูกเลือก (Active)

  // --- ฟังก์ชันนำทาง ---
  void _navigate(
      BuildContext context, String targetPageName, Widget targetWidget) {
    Navigator.pop(context); // ปิด Drawer ก่อน
    if (activePage == targetPageName)
      return; // ถ้าอยู่หน้านั้นแล้วไม่ต้องทำอะไร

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
      backgroundColor: kSoftGreen, // ใช้สีพื้นหลังอ่อน
      child: Column(
        children: [
          // ===== Header =====
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: kPrimaryGreen, // สีหัวข้อเป็นเขียวเข้ม
            ),
            accountName: Text(
              userName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              userEmail,
              style: const TextStyle(color: Colors.white70),
            ),
            currentAccountPicture: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: kPrimaryGreen, size: 40),
            ),
          ),

          // ===== Home =====
          _buildMenuItem(
            context,
            icon: Icons.home,
            title: 'Home',
            isActive: activePage == 'Home',
            // แก้บรรทัดนี้: ส่ง openDrawerOnStart: false (หรือไม่ส่งเลยก็ได้เพราะ default คือ false)
            onTap: () => _navigate(context, 'Home', const HomePage(openDrawerOnStart: false)), 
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
          const Divider(color: Colors.grey), // เส้นคั่นก่อน Logout

          // ===== Logout =====
          ListTile(
            // แก้สีไอคอนเป็น kPrimaryGreen
            leading: const Icon(Icons.logout, color: kPrimaryGreen),
            title: const Text(
              "Logout",
              style: TextStyle(
                color: kPrimaryGreen, // แก้สีตัวหนังสือเป็น kPrimaryGreen
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () => _handleLogout(context),
          ),
          const SizedBox(height: 20), // เว้นระยะด้านล่างนิดหน่อย
        ],
      ),
    );
  }

  // ===== Widget เมนูกลาง (ปรับแต่งสี) =====
  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: 10, vertical: 5), // เว้นขอบนิดหน่อย
      decoration: BoxDecoration(
        // ถ้า Active ให้ใส่สีพื้นหลังเป็น kCardGreen
        color: isActive ? kCardGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          // ถ้า Active ใช้สีเขียวเข้ม, ถ้าไม่ใช้สีเทา
          color: isActive ? kPrimaryGreen : Colors.grey,
        ),
        title: Text(
          title,
          style: TextStyle(
            // ถ้า Active ใช้สีเขียวเข้มและตัวหนา
            color: isActive ? kPrimaryGreen : Colors.black87,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
