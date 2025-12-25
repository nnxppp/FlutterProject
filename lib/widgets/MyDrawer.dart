// // my_drawer.dart
// import 'package:example/screens/home_page.dart';
// import 'package:example/screens/sample_list_page.dart';
// import 'package:example/screens/scan_qrcode_page.dart';
// import 'package:flutter/material.dart';
// // import หน้าต่างๆ ของคุณที่นี่
// // import 'home_page.dart';
// // import 'sample_list_page.dart';
// // import 'scan_qr_page.dart';
// // import 'login_page.dart';

// class MyDrawer extends StatelessWidget {
//   final String userName;
//   final String userEmail;
//   final String activePage; // <--- 1. เพิ่มตัวแปรนี้ (รับชื่อหน้าปัจจุบัน)
//   final VoidCallback onLogoutTap;

//   const MyDrawer({
//     Key? key,
//     required this.userName,
//     required this.userEmail,
//     required this.activePage, // <--- รับค่าเข้ามา
//     required this.onLogoutTap,
//   }) : super(key: key);

//   // --- 2. ฟังก์ชันนำทางแบบฉลาด (เช็คหน้าซ้ำให้เอง) ---
//   void _navigate(
//       BuildContext context, String targetPageName, Widget targetWidget) {
//     Navigator.pop(context); // ปิด Drawer ก่อนเสมอ

//     if (activePage == targetPageName) {
//       // ถ้าหน้าปลายทาง คือหน้าเดียวกับหน้าปัจจุบัน = ไม่ต้องทำอะไร (หรือแค่ปิด Drawer)
//       return;
//     }

//     // ถ้าคนละหน้า ค่อยเปลี่ยนหน้า
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => targetWidget),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: Column(
//         children: [
//           UserAccountsDrawerHeader(
//             accountName: Text(userName),
//             accountEmail: Text(userEmail),
//             currentAccountPicture:
//                 const CircleAvatar(child: Icon(Icons.person)),
//           ),

//           // --- เมนู Home ---
//           ListTile(
//             leading: Icon(Icons.home,
//                 // (ลูกเล่น) ถ้าเป็นหน้านี้ ให้ไอคอนเป็นสีเขียว
//                 color: activePage == 'Home' ? Colors.green : Colors.grey),
//             title: Text("Home",
//                 style: TextStyle(
//                     color: activePage == 'Home' ? Colors.green : Colors.black,
//                     fontWeight: activePage == 'Home'
//                         ? FontWeight.bold
//                         : FontWeight.normal)),
//             onTap: () => _navigate(
//                 context, 'Home', const HomePage()), // <--- เรียกใช้แบบนี้
//           ),

//           // --- เมนู Search ---
//           ListTile(
//             leading: Icon(Icons.search,
//                 color: activePage == 'Search' ? Colors.green : Colors.grey),
//             title: Text("Search",
//                 style: TextStyle(
//                     color: activePage == 'Search' ? Colors.green : Colors.black,
//                     fontWeight: activePage == 'Search'
//                         ? FontWeight.bold
//                         : FontWeight.normal)),
//             onTap: () => _navigate(context, 'Search',
//                 const SampleListPage()), // <--- เรียกใช้แบบนี้
//           ),

//           // --- เมนู Scan ---
//           ListTile(
//             leading: Icon(
//               Icons.qr_code_scanner,
//               // ถ้าหน้าปัจจุบันคือ Scan ให้เป็นสีเขียว ถ้าไม่ใช่ให้เป็นสีเทา
//               color: activePage == 'Scan' ? Colors.green : Colors.grey,
//             ),
//             title: Text(
//               "Scan QR Code",
//               style: TextStyle(
//                 // ถ้าหน้าปัจจุบันคือ Scan ให้ตัวหนังสือสีเขียว + ตัวหนา
//                 color: activePage == 'Scan' ? Colors.green : Colors.black,
//                 fontWeight:
//                     activePage == 'Scan' ? FontWeight.bold : FontWeight.normal,
//               ),
//             ),
//             // ส่งค่า key 'Scan' ไปเพื่อให้ activePage รับรู้
//             onTap: () => _navigate(context, 'Scan', const ScanQrcodePage()),
//           ),

//           const Spacer(),
//           const Divider(),

//           // --- เมนู Logout ---
//           ListTile(
//             leading: const Icon(Icons.logout, color: Colors.red),
//             title: const Text("Logout", style: TextStyle(color: Colors.red)),
//             onTap: onLogoutTap,
//           ),
//         ],
//       ),
//     );
//   }
// }


// my_drawer.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 1. อย่าลืม import อันนี้

// Import หน้าต่างๆ
import 'package:example/screens/home_page.dart';
import 'package:example/screens/sample_list_page.dart';
import 'package:example/screens/scan_qrcode_page.dart';
import 'package:example/screens/login_page.dart'; // 2. อย่าลืม import หน้า Login

class MyDrawer extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String activePage;
  // ลบ onLogoutTap ออกจากตรงนี้ เพราะเราจะเขียนฟังก์ชันข้างในเอง

  const MyDrawer({
    Key? key,
    required this.userName,
    required this.userEmail,
    required this.activePage,
    // ลบ required this.onLogoutTap ออก
  }) : super(key: key);

  // --- ฟังก์ชันนำทาง ---
  void _navigate(BuildContext context, String targetPageName, Widget targetWidget) {
    Navigator.pop(context); // ปิด Drawer
    if (activePage == targetPageName) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => targetWidget),
    );
  }

  // --- 3. เพิ่มฟังก์ชัน Logout ไว้ในนี้เลย ---
  Future<void> _handleLogout(BuildContext context) async {
    // ล้างข้อมูล User
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // เช็คว่าหน้าจอยังแสดงผลอยู่ไหม (ป้องกัน Error)
    if (context.mounted) {
      Navigator.pop(context); // ปิด Drawer
      // ย้ายไปหน้า Login และลบประวัติการย้อนกลับทั้งหมด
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
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(userName),
            accountEmail: Text(userEmail),
            currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
          ),

          // --- เมนู Home ---
          ListTile(
            leading: Icon(Icons.home,
                color: activePage == 'Home' ? Colors.green : Colors.grey),
            title: Text("Home",
                style: TextStyle(
                    color: activePage == 'Home' ? Colors.green : Colors.black,
                    fontWeight: activePage == 'Home' ? FontWeight.bold : FontWeight.normal)),
            onTap: () => _navigate(context, 'Home', const HomePage()),
          ),

          // --- เมนู Search ---
          ListTile(
            leading: Icon(Icons.search,
                color: activePage == 'Search' ? Colors.green : Colors.grey),
            title: Text("Search",
                style: TextStyle(
                    color: activePage == 'Search' ? Colors.green : Colors.black,
                    fontWeight: activePage == 'Search' ? FontWeight.bold : FontWeight.normal)),
            onTap: () => _navigate(context, 'Search', const SampleListPage()),
          ),

          // --- เมนู Scan ---
          ListTile(
            leading: Icon(
              Icons.qr_code_scanner,
              color: activePage == 'Scan' ? Colors.green : Colors.grey,
            ),
            title: Text(
              "Scan QR Code",
              style: TextStyle(
                color: activePage == 'Scan' ? Colors.green : Colors.black,
                fontWeight: activePage == 'Scan' ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            onTap: () => _navigate(context, 'Scan', const ScanQrcodePage()),
          ),

          const Spacer(),
          const Divider(),

          // --- เมนู Logout ---
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            // 4. เรียกใช้ฟังก์ชัน _handleLogout ที่เราสร้างไว้
            onTap: () => _handleLogout(context), 
          ),
        ],
      ),
    );
  }
}
