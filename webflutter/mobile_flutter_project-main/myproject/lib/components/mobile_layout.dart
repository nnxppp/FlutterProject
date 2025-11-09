import 'package:flutter/material.dart';

class MobileLayout extends StatelessWidget {
  final Image? imageWidget; // ✅ ไม่ required แล้ว
  final Widget dataWidget;

  const MobileLayout({
    super.key,
    this.imageWidget,
    required this.dataWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 10),
      child: Column(
        children: [
          if (imageWidget != null) imageWidget!, // ✅ แสดงเฉพาะเมื่อมี
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: dataWidget,
          ),
        ],
      ),
    );
  }
}
