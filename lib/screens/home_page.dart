import 'package:example/screens/login_page.dart';
import 'package:example/widgets/MyDrawer.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // อย่าลืม import อันนี้


// 1. เปลี่ยนเป็น StatefulWidget
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ตัวแปร State ย้ายมาอยู่ใน class นี้
  String _userName = 'Loading...';
  String _userEmail = '';

  // 2. เรียกทำงานตอนเริ่มหน้า
  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    
    // ตรวจสอบว่าหน้าจอยังเปิดอยู่ไหมก่อน setState (ป้องกัน error)
    if (mounted) {
      setState(() {
        _userName = prefs.getString('user_name') ?? 'Guest';
        _userEmail = prefs.getString('user_email') ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("หน้าหลัก"),
      ),
      
      drawer: MyDrawer(
        userName: _userName,
        userEmail: _userEmail,
        activePage: "Home", // บอก Drawer ว่าอยู่หน้า Home
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("ยินดีต้อนรับสู่หน้า Home Page", style: TextStyle(fontSize: 20)),
            const SizedBox(height: 10),
            Text("สวัสดีคุณ: $_userName", style: const TextStyle(color: Colors.green)),
          ],
        ),
      ),
    );
  }
}