import 'dart:convert';
import 'dart:io'; // สำหรับ Platform check
import 'package:flutter/foundation.dart'; // สำหรับ kIsWeb
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

// 👇 เพิ่ม Import สำหรับอ่าน QR บน Web
import 'package:image/image.dart' as img;

// --- Import ไฟล์ของคุณเอง ---
import 'package:example/screens/lab_edit_page.dart';
import 'package:example/widgets/MyDrawer.dart';
import 'package:zxing_lib/common.dart' as zxing;
import 'package:zxing_lib/qrcode.dart' as zxing;
import 'package:zxing_lib/zxing.dart' as zxing; // ใช้ import แบบนี้เพื่อความชัวร์
// -------------------------

class ScanQrcodePage extends StatefulWidget {
  const ScanQrcodePage({super.key});

  @override
  State<ScanQrcodePage> createState() => _ScanQrcodePageState();
}

class _ScanQrcodePageState extends State<ScanQrcodePage> with WidgetsBindingObserver { 
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
  );

  String? scannedCode;
  String _userName = 'Loading...';
  String _userEmail = '';
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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

  // --- API Function (ฉบับแก้ไขสมบูรณ์) ---
  Future<void> _fetchAndNavigate(String sampName) async {
    // 1. ตัดช่องว่างออกทันที
    final cleanName = sampName.trim();

    // ป้องกันการยิงซ้ำ
    if (_isFetching) return;
    
    // 2. หยุดกล้องก่อนทำอย่างอื่น เพื่อกัน Error "Video already playing"
    await controller.stop();

    setState(() {
      _isFetching = true;
      scannedCode = cleanName;
    });

    if (!mounted) return;

    // แสดง Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      // 🛑 เช็ค Token ก่อนยิง
      if (token == null || token.isEmpty) {
        if (mounted && Navigator.canPop(context)) Navigator.pop(context);
        _showErrorAndRestartCamera('ไม่พบ Token กรุณา Logout แล้ว Login ใหม่');
        return;
      }

      final encodedName = Uri.encodeComponent(cleanName);
      final url = Uri.parse('https://mccc-api.onrender.com/samples/name/$encodedName');

      debugPrint('Fetching URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ต้องมีเว้นวรรคหลัง Bearer
        },
      );

      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      // ปิด Loading
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      // ✅ กรณีสำเร็จ (200)
      if (response.statusCode == 200) {
        final sampleData = jsonDecode(response.body);

        if (mounted) {
          // ไปหน้า Edit
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LabEditPage(sample: sampleData),
            ),
          );

          // กลับมาแล้วเริ่มกล้องใหม่
          if (mounted) {
            setState(() {
              _isFetching = false;
              scannedCode = null;
            });
            controller.start();
          }
        }
      } 
      // 🛑 กรณี Token หมดอายุ (401, 403)
      else if (response.statusCode == 401 || response.statusCode == 403) {
        _showErrorAndRestartCamera('Session หมดอายุ กรุณาเข้าสู่ระบบใหม่ (Code: ${response.statusCode})');
      } 
      // ❌ กรณีไม่พบข้อมูล หรือ Error อื่นๆ
      else {
        _showErrorAndRestartCamera('ไม่พบข้อมูล: $cleanName (Code: ${response.statusCode})');
      }

    } catch (e) {
      if (mounted && Navigator.canPop(context)) Navigator.pop(context);
      debugPrint('Error: $e');
      _showErrorAndRestartCamera('เกิดข้อผิดพลาดในการเชื่อมต่อ: $e');
    }
  }

  void _showErrorAndRestartCamera(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('แจ้งเตือน'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (mounted) {
                setState(() => _isFetching = false);
                controller.start();
              }
            },
            child: const Text('ตกลง'),
          )
        ],
      ),
    );
  }

  // --- 📷 ฟังก์ชันเลือกรูป (รองรับทั้ง Mobile และ Web) ---
  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      debugPrint('เลือกรูป: ${image.path}');
      await controller.stop(); // หยุดกล้องก่อน

      String? result;

      if (kIsWeb || (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        result = await _analyzeImageOnWeb(image);
      } else {
        final BarcodeCapture? capture = await controller.analyzeImage(image.path);
        if (capture != null && capture.barcodes.isNotEmpty) {
          result = capture.barcodes.first.rawValue;
        }
      }

      if (!mounted) return;

      if (result != null) {
        debugPrint('เจอ QR: $result');
        _fetchAndNavigate(result);
      } else {
        _showErrorAndRestartCamera('ไม่พบ QR Code ในรูปภาพนี้');
      }
    } catch (e) {
      debugPrint('Error: $e');
      _showErrorAndRestartCamera('เกิดข้อผิดพลาด: $e');
    }
  }

  // --- 🌐 ฟังก์ชันเสริม: อ่าน QR บน Web (Image V4) ---
  Future<String?> _analyzeImageOnWeb(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final img.Image? image = img.decodeImage(bytes); 

      if (image == null) return null;

      img.Image resized = image;
      if (image.width > 800 || image.height > 800) {
        resized = img.copyResize(image, width: 800);
      }

      final luminanceSource = zxing.RGBLuminanceSource(
        resized.width,
        resized.height,
        resized.buffer.asInt32List(),
      );

      final binaryBitmap = zxing.BinaryBitmap(zxing.HybridBinarizer(luminanceSource));
      final result = zxing.QRCodeReader().decode(binaryBitmap);

      return result.text;
    } catch (e) {
      debugPrint('Web Decode Error: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Web QR Scanner'),
        // actions: [
        //   IconButton(
        //     onPressed: _pickImageFromGallery,
        //     icon: const Icon(Icons.image),
        //     tooltip: 'เลือกรูป',
        //   ),
        // ],
      ),
      drawer: MyDrawer(
        userName: _userName,
        userEmail: _userEmail,
        activePage: "Scan",
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueAccent, width: 4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: MobileScanner(
                  controller: controller,
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    for (final barcode in barcodes) {
                      if (barcode.rawValue != null && !_isFetching) {
                        _fetchAndNavigate(barcode.rawValue!);
                        break;
                      }
                    }
                  },
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              alignment: Alignment.center,
              color: Colors.grey[100],
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('ผลลัพธ์:', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  Text(
                    scannedCode ?? '...',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: scannedCode != null ? Colors.green : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _pickImageFromGallery,
                    icon: const Icon(Icons.image),
                    label: const Text('เลือกรูป QR Code'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }
}