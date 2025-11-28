import 'package:flutter/material.dart';

// ตัวอย่างสี (คุณสามารถปรับเองได้)
class MyColors {
  static const Color normalGreen = Color(0xFF4CAF50);
}

class MyDrawer extends StatelessWidget {
  final String userName;
  final String userEmail;
  final VoidCallback onHomeTap;
  final VoidCallback onAddDataTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onLogoutTap;

  const MyDrawer({
    Key? key,
    required this.userName,
    required this.userEmail,
    required this.onHomeTap,
    required this.onAddDataTap,
    required this.onSettingsTap,
    required this.onLogoutTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(userName),
            accountEmail: Text(userEmail),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.indigo,
              child: Icon(Icons.person, color: Colors.white),
            ),
            decoration: const BoxDecoration(color: MyColors.normalGreen),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: onHomeTap,
          ),
          ListTile(
            leading: const Icon(Icons.add_circle),
            title: const Text("Add Data"),
            onTap: onAddDataTap,
          ),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text("Settings"),
            onTap: onSettingsTap,
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: onLogoutTap,
          ),
        ],
      ),
    );
  }
}
