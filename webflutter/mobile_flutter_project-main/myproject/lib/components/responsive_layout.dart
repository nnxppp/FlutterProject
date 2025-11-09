import 'package:flutter/material.dart';
import 'package:myproject/themes/colors.dart';

class ResponsiveLayout extends StatelessWidget {

  final Widget webChild;
  final Widget mobileChild;

  const ResponsiveLayout({Key? key, required this.webChild, required this.mobileChild}): super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: (){
          // ปิดคีย์บอร์ดเมื่อกดที่พื้นที่อื่น
          FocusScope.of(context).unfocus();
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.green[900] // <-- พื้นหลังเต็มหน้าจอเป็นสีขาว
          ),
          child: Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 400,
                  maxHeight: 560
                  ),
                     child: LayoutBuilder(
                      builder: (context, constraints) {
                        // ใช้ padding แบบ responsive ตามความกว้างหน้าจอ
                        double horizontalPadding = constraints.maxWidth < 350 ? 10 : 20;

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
                  child: Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
        
                    // Using for responsive layout
                    child: LayoutBuilder(
                      builder: (
                        BuildContext context,
                        BoxConstraints constraints,
                      ){
                        // เราจะใช้ constraints มาเช็คว่าหน้าจอของเรามีขนาดเท่าไหร่
                        Widget childWidget = mobileChild;
                        if(constraints.maxWidth > 800){
                          childWidget = webChild;
                        }
                        return childWidget;
                      }
                    ),
        
                  ),
                );
                      }
                ),
              ),
            ),
          ),
        )
      )
    );
  }
}