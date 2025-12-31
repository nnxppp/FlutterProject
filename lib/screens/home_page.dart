import 'package:example/screens/login_page.dart';
import 'package:example/widgets/MyDrawer.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:example/screens/sample_list_page.dart';
import 'package:example/screens/scan_qrcode_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // === THEME SETUP ===
  static const Color kPrimaryGreen = Color(0xFF006A4E);
  static const Color kSoftGreen = Color(0xFFF4F9F4);
  static const Color kCardGreen = Color(0xFFE8F3EE);

  String _userName = 'Loading...';
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _userName = prefs.getString('user_name') ?? 'Guest';
        _userEmail = prefs.getString('user_email') ?? '';
      });
    }
  }

  void _navigateTo(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSoftGreen,
      appBar: AppBar(
        title: const Text("หน้าหลัก"),
        backgroundColor: kPrimaryGreen,
        foregroundColor: Colors.white,
      ),
      drawer: MyDrawer(
        userName: _userName,
        userEmail: _userEmail,
        activePage: "Home",
      ),
      
      body: Padding(
        padding: const EdgeInsets.all(20.0), // ขอบซ้ายขวา 20
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text("ยินดีต้อนรับ", style: TextStyle(fontSize: 18, color: Colors.grey)),
            Text(
              _userName,
              style: const TextStyle(
                fontSize: 26, 
                fontWeight: FontWeight.bold, 
                color: kPrimaryGreen
              ),
            ),
            const SizedBox(height: 30),
            const Text("เมนูใช้งาน", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            // === ส่วนปุ่มแบบ Full Width (Expanded) ===
            // ใช้ LayoutBuilder เพื่อเช็คความสูงกัน Error เหมือนเดิม
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- ปุ่มที่ 1: Search ---
                      Expanded(
                        child: _buildResponsiveButton(
                          icon: Icons.search,
                          title: 'Search',
                          maxHeight: constraints.maxHeight, // ส่งความสูงที่เหลือไปเช็ค
                          onTap: () => _navigateTo(const SampleListPage()),
                        ),
                      ),

                      const SizedBox(width: 8), // เว้นช่องว่างตรงกลางแค่นิดเดียว (8px)

                      // --- ปุ่มที่ 2: Scan QR ---
                      Expanded(
                        child: _buildResponsiveButton(
                          icon: Icons.qr_code_scanner,
                          title: 'Scan QR',
                          maxHeight: constraints.maxHeight, // ส่งความสูงที่เหลือไปเช็ค
                          onTap: () => _navigateTo(const ScanQrcodePage()),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // === Widget สร้างปุ่ม (ปรับปรุงใหม่ให้รองรับ Expanded) ===
  Widget _buildResponsiveButton({
    required IconData icon,
    required String title,
    required double maxHeight,
    required VoidCallback onTap,
  }) {
    // ใช้ AspectRatio บังคับให้เป็นสี่เหลี่ยมจัตุรัส (1:1)
    return AspectRatio(
      aspectRatio: 1.0, 
      child: LayoutBuilder(
        builder: (context, constraints) {
          // เช็คว่าถ้าขยายแล้วจะสูงเกินจอไหม?
          // ถ้าความสูงของปุ่ม (constraints.maxHeight) มันมากกว่า พื้นที่ที่เหลือ (maxHeight)
          // ให้เราต้องยอมลดขนาดลงมา (แต่ปกติ AspectRatio จะคุมให้อยู่แล้ว)
          
          return Container(
            decoration: BoxDecoration(
              color: kCardGreen,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: kPrimaryGreen.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: kPrimaryGreen.withOpacity(0.3)),
                      ),
                      child: Icon(icon, size: 40, color: kPrimaryGreen), // ขนาดไอคอน Fix
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16, // ขนาดตัวหนังสือ Fix
                        fontWeight: FontWeight.bold,
                        color: kPrimaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      ),
    );
  }
}