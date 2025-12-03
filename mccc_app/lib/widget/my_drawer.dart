import 'package:flutter/material.dart';
import '../service/user_service.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  Map<String, dynamic>? userData;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final data = await UserService.getUserData();
    setState(() {
      userData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: userData == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                UserAccountsDrawerHeader(
                  accountName: Text(userData!["name"]),
                  accountEmail: Text(userData!["email"]),
                  currentAccountPicture: const CircleAvatar(
                    backgroundColor: Colors.indigo,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  decoration: const BoxDecoration(color: Colors.green),
                ),
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text("Home"),
                  onTap: () {
                    Navigator.pop(context); // ปิด Drawer
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.add_circle),
                  title: const Text("Add Data"),
                  onTap: () {
                    //ส่วนของหน้าบุ้ค
                  },
                ),

                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text("Settings"),
                  onTap: () {
                    // TODO: ไปหน้า Settings
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text("Logout"),
                  onTap: () {
                    // TODO: logout
                  },
                ),
              ],
            ),
    );
  }
}
