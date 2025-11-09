import 'package:flutter/material.dart';

class WebLayout extends StatelessWidget {
  final Widget? imageWidget; // ✅ ทำให้ optional
  final Widget dataWidget;

  const WebLayout({
    super.key,
    this.imageWidget,
    required this.dataWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (imageWidget != null)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: imageWidget!,
            ),
          ),
        Expanded(
          child: Center(
            child: SizedBox(
              width: 400,
              child: dataWidget,
            ),
          ),
        ),
      ],
    );
  }
}
