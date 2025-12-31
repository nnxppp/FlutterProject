import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  // === THEME CONFIG ===
  static const Color kPrimaryGreen = Color(0xFF006A4E); // เขียวเข้ม
  static const Color kSoftGreen    = Color(0xFFF4F9F4); // เขียวอ่อน

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  // --- ฟังก์ชันส่งคำขอรีเซ็ต ---
  Future<void> _sendResetRequest() async {
    if (!_formKey.currentState!.validate()) return;

    // ปิดคีย์บอร์ด
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.trim();

    try {
      final uri = Uri.parse('https://mccc-api.onrender.com/forgot-password');
      
      print('Sending reset request to: $uri');

      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (!mounted) return;

      if (res.statusCode == 200) {
        // ✅ สำเร็จ
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('ส่งคำขอสำเร็จ', style: TextStyle(color: kPrimaryGreen)),
            content: const Text('กรุณาตรวจสอบอีเมลของคุณเพื่อตั้งรหัสผ่านใหม่'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop(); // ปิด Dialog
                  Navigator.of(context).pop(); // กลับไปหน้า Login
                },
                child: const Text('ตกลง', style: TextStyle(color: kPrimaryGreen)),
              ),
            ],
          ),
        );
      } else {
        // ❌ ไม่สำเร็จ (เช่น อีเมลไม่มีในระบบ)
        final data = jsonDecode(res.body);
        final msg = data['message'] ?? 'ส่งคำขอไม่สำเร็จ (${res.statusCode})';
        _showSnackBar(msg, isError: true);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : kPrimaryGreen, // ใช้สีธีมถ้าสำเร็จ
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSoftGreen, // 1. พื้นหลังเขียวอ่อน
      appBar: AppBar(
        title: const Text('ลืมรหัสผ่าน', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: kPrimaryGreen, // 2. AppBar เขียวเข้ม
        iconTheme: const IconThemeData(color: Colors.white), // ลูกศรย้อนกลับสีขาว
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.lock_reset, size: 80, color: kPrimaryGreen), // 3. ไอคอนหลัก
                  const SizedBox(height: 20),
                  const Text(
                    'รีเซ็ตรหัสผ่าน',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24, 
                      fontWeight: FontWeight.bold,
                      color: kPrimaryGreen // 4. สีหัวข้อ
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'กรุณากรอกอีเมลที่ใช้ลงทะเบียน ระบบจะส่งลิงก์สำหรับตั้งรหัสผ่านใหม่ไปให้',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 30),

                  // --- ช่องกรอกอีเมล ---
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: kPrimaryGreen,
                    decoration: const InputDecoration(
                      labelText: 'อีเมล',
                      labelStyle: TextStyle(color: Colors.grey),
                      floatingLabelStyle: TextStyle(color: kPrimaryGreen), // สีLabelตอนกด
                      prefixIcon: Icon(Icons.email_outlined, color: kPrimaryGreen), // ไอคอนเขียว
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder( // ขอบตอนกด
                         borderSide: BorderSide(color: kPrimaryGreen, width: 2),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'กรุณากรอกอีเมล';
                      if (!value.contains('@')) return 'รูปแบบอีเมลไม่ถูกต้อง';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // --- ปุ่มส่งคำขอ ---
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _sendResetRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryGreen, // 5. ปุ่มสีเขียว
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'ส่งคำขอรีเซ็ตรหัสผ่าน',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}