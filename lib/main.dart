// import 'dart:async'; // +++ add for TimeoutException
// import 'dart:convert';
// import 'dart:io';

// import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart' as esc;
// import 'package:example/providers/showSample_providers.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart'; // สำหรับโหลดฟอนต์ TTF และ SystemSound
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:form_builder_validators/form_builder_validators.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:http/http.dart' as http;
// import 'package:image/image.dart' as img;
// import 'package:image_picker/image_picker.dart';
// import 'package:mobile_scanner/mobile_scanner.dart'; // +++ add: QR scanner
// // +++ add: runtime permission helper +++
// import 'package:permission_handler/permission_handler.dart';
// // +++ added for ESC/POS over Bluetooth +++
// import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
// import 'package:provider/provider.dart';
// import 'package:qr/qr.dart' as qr;
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'sample_list_screen.dart';

// class NewSamplePage extends StatefulWidget {
//   NewSamplePage({Key? key, this.scannedSampName}) : super(key: key);

//   final String? scannedSampName; // <-- add optional sampName from QR

//   @override
//   State<NewSamplePage> createState() => _NewSamplePageState();
// }

// class _NewSamplePageState extends State<NewSamplePage>
//     with SingleTickerProviderStateMixin {
//   final List<File> _images = [];
//   int _currentIndex = 0;
//   final ImagePicker _picker = ImagePicker();
//   final TextEditingController _sampleNameController = TextEditingController();
//   final TextEditingController _organismController = TextEditingController();
//   final TextEditingController _bioprojectIdController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _collectionDateController =
//       TextEditingController();
//   final TextEditingController _collectionTimeController =
//       TextEditingController();

//   String? _viewSampId; // <-- add this line to fix undefined name error

//   // --- เพิ่ม Controller สำหรับฟิลด์ Environment
//   final TextEditingController _gpsLatController = TextEditingController();
//   final TextEditingController _gpsLonController = TextEditingController();
//   final TextEditingController _geoLocNameController = TextEditingController();
//   final TextEditingController _altitudeController = TextEditingController();
//   final TextEditingController _tempController = TextEditingController();
//   final TextEditingController _humidityController = TextEditingController();
//   final TextEditingController _precptController = TextEditingController();
//   final TextEditingController _annualPrecptController = TextEditingController();
//   final TextEditingController _annualTempController = TextEditingController();
//   final TextEditingController _slopeAspectController = TextEditingController();
//   final TextEditingController _slopeGradientController =
//       TextEditingController();
//   final TextEditingController _soilHorizonController = TextEditingController();

//   // New controllers for additional sample_info fields
//   final TextEditingController _envMediumController = TextEditingController();
//   final TextEditingController _collectMethController = TextEditingController();
//   final TextEditingController _depthController = TextEditingController();
//   final TextEditingController _isolSourceController = TextEditingController();
//   final TextEditingController _sampCollectDeviceController =
//       TextEditingController();
//   final TextEditingController _sampSizeController = TextEditingController();

//   // Area history controllers
//   final TextEditingController _agrochemController = TextEditingController();
//   final TextEditingController _cropRotationController = TextEditingController();
//   final TextEditingController _curLandUseController = TextEditingController();
//   final TextEditingController _curVegetationController =
//       TextEditingController();
//   final TextEditingController _curVegetationMethController =
//       TextEditingController();
//   final TextEditingController _drainageClassController =
//       TextEditingController();
//   final TextEditingController _extremeEventController = TextEditingController();
//   final TextEditingController _fireController = TextEditingController();
//   final TextEditingController _floodingController = TextEditingController();
//   final TextEditingController _previousLandUseController =
//       TextEditingController();
//   final TextEditingController _previousLandUseMethController =
//       TextEditingController();

//   String? _sampleTitle;
//   String? _currentUserName;
//   String? _sampleCollectorName;
//   bool _submitting = false;
//   bool _submitted = false; // <-- add: mark success state
//   String? _generatedSampName;
//   Widget? _qrWidget; // display QR after generation
//   String? _printerMac; // Bluetooth printer MAC address

//   bool _isScannedView = false; // true เมื่อเปิดจาก QR scan
//   bool _isEditing = false; // true เมื่อกดปุ่ม Edit
//   String? _viewSampName; // เก็บ samp_name ที่สแกนมา

//   // New state variables for district and province
//   String _districtName = '';
//   String _provinceName = '';
//   String _subdistrictName = ''; // +++ add

//   // +++ add controllers for address fields +++
//   final TextEditingController _subdistrictController = TextEditingController();
//   final TextEditingController _districtController = TextEditingController();
//   final TextEditingController _provinceController = TextEditingController();

//   // Tab controller
//   late TabController _tabController; // moved from inline late final

//   // ฟอนต์ไทยสำหรับพิมพ์
//   img.BitmapFont? _thaiFont;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//     print('NewSamplePage opened'); // Debug print

//     // กำหนดโหมดเริ่มต้น (ดู หรือ สร้างใหม่)
//     _isScannedView =
//         widget.scannedSampName != null && widget.scannedSampName!.isNotEmpty;
//     _isEditing = !_isScannedView; // ถ้าไม่ได้สแกนมา ก็ให้แก้ไขได้เลย
//     _viewSampName = widget.scannedSampName;

//     // Set initial date and time from device
//     final now = DateTime.now();
//     _collectionDateController.text =
//         "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
//     _collectionTimeController.text =
//         "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

//     _loadUserName();
//     _loadSavedPrinter(); // load previously selected printer
//     _loadThaiFont(); // โหลดฟอนต์ไทย

//     // +++ Auto-fill sampName from QR if available
//     if (widget.scannedSampName != null && widget.scannedSampName!.isNotEmpty) {
//       // ✅ เมื่อ scan QR มา ไม่ต้อง auto-fill GPS
//       _sampleNameController.text = widget.scannedSampName!;
//       _generatedSampName = widget.scannedSampName!;
//       _qrWidget = QrImageView(
//         data: widget.scannedSampName!,
//         size: 160,
//         backgroundColor: Colors.white,
//       );
//       _fetchSampleData(widget.scannedSampName!); // <-- fetch data from API
//     } else {
//       // ✅ เฉพาะเมื่อไม่ได้ scan QR (New Sample ใหม่) ถึงจะ auto-fill GPS
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         _fillGpsFromDevice();
//       });
//     }
//   }

//   Future<void> _loadSavedPrinter() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _printerMac = prefs.getString('printer_mac');
//     });
//   }

//   // โหลดฟอนต์ไทยจาก assets
//   Future<void> _loadThaiFont() async {
//     try {
//       final data = await rootBundle.load(
//         'assets/fonts/NotoSansThai-Regular.zip',
//       );
//       _thaiFont = img.BitmapFont.fromZip(data.buffer.asUint8List());
//     } catch (e) {
//       print('โหลดฟอนต์ไทยไม่สำเร็จ: $e');
//       _thaiFont = null;
//     }
//   }

//   // Ask user to open app settings when permission permanently denied
//   Future<void> _promptOpenSettings(String message) async {
//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('ต้องการสิทธิ์การใช้งาน'),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(),
//             child: const Text('ยกเลิก'),
//           ),
//           TextButton(
//             onPressed: () {
//               openAppSettings();
//               Navigator.of(ctx).pop();
//             },
//             child: const Text('เปิดการตั้งค่า'),
//           ),
//         ],
//       ),
//     );
//   }

//   // Ensure required BT permissions are granted (Android 12+ uses Nearby Devices)
//   Future<bool> _ensureBtPermissions() async {
//     if (!Platform.isAndroid) return true;

//     // Request both new (Android 12+) and legacy permissions; OS will ignore unknown ones.
//     final statuses = await [
//       Permission.bluetoothScan,
//       Permission.bluetoothConnect,
//       Permission.bluetooth, // legacy
//       Permission.locationWhenInUse, // legacy (< Android 12)
//     ].request();

//     // If permanently denied, ask user to open settings
//     if (statuses[Permission.bluetoothScan]?.isPermanentlyDenied == true ||
//         statuses[Permission.bluetoothConnect]?.isPermanentlyDenied == true ||
//         statuses[Permission.bluetooth]?.isPermanentlyDenied == true ||
//         statuses[Permission.locationWhenInUse]?.isPermanentlyDenied == true) {
//       await _promptOpenSettings(
//         'กรุณาเปิดสิทธิ์บลูทูธ/อุปกรณ์ใกล้เคียงให้แอปเพื่อใช้งานเครื่องพิมพ์',
//       );
//       return false;
//     }

//     // Granted if (scan+connect) granted OR legacy location granted
//     final scanGranted = await Permission.bluetoothScan.isGranted;
//     final connectGranted = await Permission.bluetoothConnect.isGranted;
//     final legacyLocGranted = await Permission.locationWhenInUse.isGranted;

//     if ((scanGranted && connectGranted) || legacyLocGranted) return true;

//     _showTransientError('ยังไม่ได้อนุญาตสิทธิ์บลูทูธ/อุปกรณ์ใกล้เคียง');
//     return false;
//   }

//   Future<void> _chooseAndConnectPrinter() async {
//     try {
//       // +++ ensure permission first +++
//       final permOk = await _ensureBtPermissions();
//       if (!permOk) return;

//       final isEnabled = await PrintBluetoothThermal.bluetoothEnabled;
//       if (!isEnabled) {
//         _showTransientError('กรุณาเปิดบลูทูธก่อน');
//         return;
//       }
//       final List<BluetoothInfo> devices =
//           await PrintBluetoothThermal.pairedBluetooths;
//       if (devices.isEmpty) {
//         _showTransientError('ไม่เจอเครื่องพิมพ์ที่จับคู่ไว้');
//         return;
//       }
//       final selected = await showDialog<BluetoothInfo>(
//         context: context,
//         builder: (ctx) => SimpleDialog(
//           title: const Text('เลือกเครื่องพิมพ์'),
//           children: devices
//               .map(
//                 (d) => ListTile(
//                   title: Text(d.name ?? d.macAdress),
//                   subtitle: Text(d.macAdress),
//                   onTap: () => Navigator.of(ctx).pop(d),
//                 ),
//               )
//               .toList(),
//         ),
//       );
//       if (selected == null) return;

//       final ok = await PrintBluetoothThermal.connect(
//         macPrinterAddress: selected.macAdress,
//       );
//       if (ok) {
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString('printer_mac', selected.macAdress);
//         setState(() {
//           _printerMac = selected.macAdress;
//         });
//         _showTransientOk('เชื่อมต่อเครื่องพิมพ์แล้ว');
//       } else {
//         _showTransientError('เชื่อมต่อเครื่องพิมพ์ไม่สำเร็จ');
//       }
//     } catch (_) {
//       _showTransientError('เกิดข้อผิดพลาดกับบลูทูธ');
//     }
//   }

//   Future<bool> _ensurePrinterConnected() async {
//     try {
//       // +++ ensure permission first +++
//       final permOk = await _ensureBtPermissions();
//       if (!permOk) return false;

//       final connected = await PrintBluetoothThermal.connectionStatus;
//       if (connected) return true;

//       // Try reconnect to saved MAC
//       if (_printerMac != null && _printerMac!.isNotEmpty) {
//         final ok = await PrintBluetoothThermal.connect(
//           macPrinterAddress: _printerMac!,
//         );
//         if (ok) return true;
//       }
//       // Ask user to pick a printer
//       await _chooseAndConnectPrinter();
//       return await PrintBluetoothThermal.connectionStatus;
//     } catch (_) {
//       return false;
//     }
//   }

//   Future<void> _printQr() async {
//     final sampName = _generatedSampName?.trim().isNotEmpty == true
//         ? _generatedSampName!.trim()
//         : _sampleNameController.text.trim();
//     if (sampName.isEmpty) {
//       _showTransientError('ยังไม่มี QR สำหรับพิมพ์');
//       return;
//     }
//     final ok = await _ensurePrinterConnected();
//     if (!ok) {
//       _showTransientError('ยังไม่ได้เชื่อมต่อเครื่องพิมพ์');
//       return;
//     }

//     // โหลดฟอนต์ไทยถ้ายังไม่มี
//     if (_thaiFont == null) {
//       await _loadThaiFont();
//       if (_thaiFont == null) {
//         _showTransientError('โหลดฟอนต์ไทยไม่สำเร็จ');
//         return;
//       }
//     }

//     // ดึงค่าจาก controllers โดยตรง
//     final subdistrict = _subdistrictController.text.trim();
//     final district = _districtController.text.trim();
//     final province = _provinceController.text.trim();
//     final userLine = (_currentUserName ?? '').trim();

//     print(
//       'DEBUG PRINT: $sampName, $subdistrict, $district, $province, $userLine',
//     );

//     try {
//       final qrc = qr.QrCode.fromData(
//         data: sampName,
//         errorCorrectLevel: qr.QrErrorCorrectLevel.L,
//       );
//       final qrImage = qr.QrImage(qrc);

//       final count = qrImage.moduleCount;
//       final modulePixel = 5;
//       final qrSizePx = count * modulePixel;

//       const totalWidth = 384;
//       const padding = 0;
//       const textGap = 2;
//       final textStartX = qrSizePx + padding + textGap;

//       // ขนาดฟอนต์
//       const smallSize = 16;
//       const bigSize = 24;
//       final nameLH = bigSize + 3;
//       final otherLH = bigSize + 3;

//       // 5 บรรทัด (ไม่กรองว่าง)
//       String hyLabel(String label, String s) => s.isNotEmpty ? '$label$s' : '';
//       final lines = [
//         sampName,
//         hyLabel(' -', subdistrict),
//         hyLabel(' -', district),
//         hyLabel(' -', province),
//         hyLabel(' +', userLine),
//       ];

//       final qrBlockHeight = qrSizePx + padding * 2;
//       final textBlockHeight = padding + nameLH + 4 * otherLH + padding;
//       final compositeHeight = qrBlockHeight > textBlockHeight
//           ? qrBlockHeight
//           : textBlockHeight;

//       final image = img.Image(width: totalWidth, height: compositeHeight);
//       img.fill(image, color: img.ColorRgb8(255, 255, 255));

//       // วาด QR
//       for (int y = 0; y < count; y++) {
//         for (int x = 0; x < count; x++) {
//           if (qrImage.isDark(y, x)) {
//             final pxX = x * modulePixel + padding;
//             final pxY = y * modulePixel + padding;
//             img.fillRect(
//               image,
//               x1: pxX,
//               y1: pxY,
//               x2: pxX + modulePixel - 1,
//               y2: pxY + modulePixel - 1,
//               color: img.ColorRgb8(0, 0, 0),
//             );
//           }
//         }
//       }
//       // วาดข้อความ 5 บรรทัด (using BitmapFont)
//       int yCursor = padding - 7;
//       img.drawString(
//         image,
//         lines[0],
//         font: _thaiFont!,
//         x: textStartX,
//         y: yCursor,
//         color: img.ColorRgb8(0, 0, 0),
//       );
//       yCursor += nameLH;
//       for (final line in lines.sublist(1)) {
//         img.drawString(
//           image,
//           line,
//           font: _thaiFont!,
//           x: textStartX,
//           y: yCursor,
//           color: img.ColorRgb8(0, 0, 0),
//         );
//         yCursor += otherLH;
//       }

//       final profile = await esc.CapabilityProfile.load();
//       final gen = esc.Generator(esc.PaperSize.mm58, profile);
//       final bytes = <int>[
//         ...gen.reset(),
//         ...gen.image(image, align: esc.PosAlign.left),
//         ...gen.feed(3),
//       ];
//       final sent = await PrintBluetoothThermal.writeBytes(bytes);
//       if (sent) {
//         _showTransientOk('สั่งพิมพ์แล้ว');
//       } else {
//         _showTransientError('ส่งคำสั่งพิมพ์ไม่สำเร็จ');
//       }
//     } catch (e) {
//       print('PRINT ERROR: $e');
//       _showTransientError('พิมพ์ไม่สำเร็จ');
//     }
//   }

//   // Safely call setState only when mounted to avoid exceptions from async callbacks.
//   void _safeSetState(VoidCallback fn) {
//     if (!mounted) return;
//     setState(fn);
//   }

//   Future<void> _fillGpsFromDevice() async {
//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) return;

//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) return;
//       }
//       if (permission == LocationPermission.deniedForever) return;

//       final pos = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );
//       _safeSetState(() {
//         _gpsLatController.text = pos.latitude.toStringAsFixed(7);
//         _gpsLonController.text = pos.longitude.toStringAsFixed(7);
//       });
//       _fetchWeatherFromOpenWeatherMap(pos.latitude, pos.longitude);
//       _fetchLocationAndAltitude(pos.latitude, pos.longitude);
//     } catch (e) {
//       // silently ignore or handle error
//     }
//   }

//   Future<void> _fetchWeatherFromOpenWeatherMap(double lat, double lon) async {
//     const apiKey = '97fd085ac768ab10b1ef599fac0bd7b9'; // <-- ใส่ API Key ที่นี่
//     final url =
//         'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric';
//     try {
//       final resp = await http.get(Uri.parse(url));
//       if (resp.statusCode == 200) {
//         final data = jsonDecode(resp.body);
//         final temp = data['main']?['temp']?.toString() ?? '';
//         final humidity = data['main']?['humidity']?.toString() ?? '';
//         // ปริมาณน้ำฝน (mm) ใน 1 ชั่วโมงล่าสุด
//         final precpt = data['rain']?['1h']?.toString() ?? '0';
//         _safeSetState(() {
//           _tempController.text = temp;
//           _humidityController.text = humidity;
//           _precptController.text = precpt;
//         });
//       }
//     } catch (e) {
//       print('OpenWeatherMap error: $e');
//     }
//   }

//   Future<void> _fetchLocationAndAltitude(double lat, double lon) async {
//     // Fetch location from goapi.io
//     bool gotLocation = false;
//     try {
//       final geoRes = await http.get(
//         Uri.parse(
//           'https://goapi.io/api/v1/geo/coordinates/$lat,$lon?fields=address',
//         ),
//       );
//       if (geoRes.statusCode == 200) {
//         final geoJson = json.decode(geoRes.body);
//         final address = geoJson['data']?['address'];

//         // แยกหมู่บ้าน ตำบล อำเภอ จังหวัด
//         String village = address?['village'] ?? '';
//         String subdistrict =
//             address?['subdistrict'] ??
//             address?['township'] ??
//             address?['suburb'] ??
//             address?['neighbourhood'] ??
//             '';
//         String district =
//             address?['district'] ??
//             address?['county'] ??
//             address?['state_district'] ??
//             '';
//         String province =
//             address?['province'] ??
//             address?['state'] ??
//             address?['region'] ??
//             '';

//         // สร้างข้อความ 2 บรรทัด
//         String line1 = village;
//         String line2 = [
//           subdistrict,
//           district,
//           province,
//         ].where((e) => e.isNotEmpty).join(' ');
//         String location = (line1.isNotEmpty ? line1 + '\n' : '') + line2;

//         if (location.trim().isNotEmpty) {
//           _safeSetState(() {
//             _geoLocNameController.text = location;
//             _subdistrictController.text = subdistrict;
//             _districtController.text = district;
//             _provinceController.text = province;
//             _subdistrictName = subdistrict;
//             _districtName = district;
//             _provinceName = province;
//           });
//           gotLocation = true;
//         }
//       }
//     } catch (e) {
//       // ignore
//     }

//     // Fallback: use OpenStreetMap Nominatim if not found
//     if (!gotLocation) {
//       try {
//         final osmRes = await http.get(
//           Uri.parse(
//             'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lon&zoom=18&addressdetails=1',
//           ),
//           headers: {'User-Agent': 'FlutterApp/1.0 (your@email.com)'},
//         );
//         if (osmRes.statusCode == 200) {
//           final osmJson = json.decode(osmRes.body);
//           final address = osmJson['address'];
//           String village = address?['village'] ?? '';
//           String subdistrict =
//               address?['subdistrict'] ??
//               address?['township'] ??
//               address?['suburb'] ??
//               address?['neighbourhood'] ??
//               '';
//           String district = address?['county'] ?? address?['district'] ?? '';
//           String province =
//               address?['state'] ??
//               address?['province'] ??
//               address?['region'] ??
//               '';
//           String line1 = village;
//           String line2 = [
//             subdistrict,
//             district,
//             province,
//           ].where((e) => e.isNotEmpty).join(' ');
//           String location = (line1.isNotEmpty ? line1 + '\n' : '') + line2;
//           if (location.trim().isEmpty) {
//             location = 'ไม่พบข้อมูล';
//           }
//           _safeSetState(() {
//             _geoLocNameController.text = location.isNotEmpty
//                 ? location
//                 : 'ไม่พบข้อมูล';
//             _subdistrictController.text = subdistrict;
//             _districtController.text = district;
//             _provinceController.text = province;
//             _subdistrictName = subdistrict;
//             _districtName = district;
//             _provinceName = province;
//           });
//         } else {
//           _safeSetState(() {
//             _geoLocNameController.text = 'ไม่พบข้อมูล';
//             _subdistrictController.clear();
//             _districtController.clear();
//             _provinceController.clear();
//             _subdistrictName = '';
//             _districtName = '';
//             _provinceName = '';
//           });
//         }
//       } catch (e) {
//         _safeSetState(() {
//           _geoLocNameController.text = 'ไม่พบข้อมูล';
//           _subdistrictController.clear();
//           _districtController.clear();
//           _provinceController.clear();
//           _subdistrictName = '';
//           _districtName = '';
//           _provinceName = '';
//         });
//       }
//     }

//     // Fetch altitude from OpenElevation
//     try {
//       final altRes = await http.get(
//         Uri.parse(
//           'https://api.open-elevation.com/api/v1/lookup?locations=$lat,$lon',
//         ),
//       );
//       if (altRes.statusCode == 200) {
//         final altJson = json.decode(altRes.body);
//         final results = altJson['results'];
//         if (results != null && results is List && results.isNotEmpty) {
//           _safeSetState(() {
//             _altitudeController.text = "${results[0]['elevation']}";
//           });
//         } else {
//           _safeSetState(() {
//             _altitudeController.text = '';
//           });
//         }
//       } else {
//         _safeSetState(() {
//           _altitudeController.text = '';
//         });
//       }
//     } catch (e) {
//       _safeSetState(() {
//         _altitudeController.text = '';
//       });
//     }
//   }

//   Future<void> _loadUserName() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _currentUserName = prefs.getString('user_name') ?? '';
//     });
//   }

//   // Decode userId from JWT token stored in prefs
//   Future<String?> _decodeUserId() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('auth_token');
//     if (token == null || token.split('.').length != 3) return null;
//     try {
//       final payload = token.split('.')[1];
//       final normalized = base64Url.normalize(payload);
//       final decoded = utf8.decode(base64Url.decode(normalized));
//       final map = jsonDecode(decoded);
//       return map['userId'] as String?;
//     } catch (_) {
//       return null;
//     }
//   }

//   String _prefixForTitle(String? title) {
//     switch (title?.toLowerCase()) {
//       case 'soil':
//         return 'soi';
//       case 'plant':
//         return 'plt';
//       case 'water':
//         return 'wtr';
//       case 'insect':
//         return 'ins';
//       default:
//         return 'oth';
//     }
//   }

//   String _generateSampName() {
//     final prefix = _prefixForTitle(_sampleTitle);
//     // date from collection date controller
//     final dateParts = _collectionDateController.text.split('-'); // yyyy-mm-dd
//     String ymd = dateParts.length == 3
//         ? '${dateParts[0]}${dateParts[1]}${dateParts[2]}'
//         : DateTime.now().toString().substring(0, 10).replaceAll('-', '');
//     final now = DateTime.now();
//     final hh = now.hour.toString().padLeft(2, '0');
//     final mm = now.minute.toString().padLeft(2, '0');
//     final ss = now.second.toString().padLeft(2, '0');
//     final mmm = now.millisecond.toString().padLeft(3, '0');
//     return '$prefix-$ymd-$hh$mm$ss$mmm';
//   }

//   DateTime? _composeCollectionDateTime() {
//     try {
//       final date = DateTime.parse(_collectionDateController.text); // yyyy-MM-dd
//       final timeParts = _collectionTimeController.text.split(':');
//       final hour = int.parse(timeParts[0]);
//       final minute = int.parse(timeParts[1]);
//       return DateTime(date.year, date.month, date.day, hour, minute);
//     } catch (_) {
//       return null;
//     }
//   }

//   Future<List<String>> _uploadImages() async {
//     if (_images.isEmpty) return [];
//     final uri = Uri.parse(
//       'https://mccc-api.onrender.com/samples/upload-images',
//     );
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('auth_token');
//     final request = http.MultipartRequest('POST', uri);
//     if (token != null) {
//       request.headers['Authorization'] = 'Bearer $token';
//     }
//     for (int i = 0; i < _images.length; i++) {
//       final file = _images[i];
//       request.files.add(await http.MultipartFile.fromPath('images', file.path));
//     }
//     final streamed = await request.send();
//     final resp = await http.Response.fromStream(streamed);
//     if (resp.statusCode == 200) {
//       final jsonBody = jsonDecode(resp.body);
//       final urls = (jsonBody['urls'] as List).map((e) => e.toString()).toList();
//       return urls;
//     } else {
//       return [];
//     }
//   }

//   Future<void> _submitSample() async {
//     if (_submitting) return;
//     if (_sampleTitle == null) {
//       _showTransientError('กรุณาเลือก Sample Title');
//       return;
//     }
//     final collectionDT = _composeCollectionDateTime();
//     if (collectionDT == null) {
//       _showTransientError('วันที่/เวลาไม่ถูกต้อง');
//       return;
//     }
//     setState(() {
//       _submitting = true;
//       _submitted = false; // reset before submit
//     });

//     // 1. Generate samp_name
//     final sampName = _generateSampName();
//     _generatedSampName = sampName;
//     _sampleNameController.text = sampName;

//     // 2. Generate QR widget
//     _qrWidget = QrImageView(
//       data: sampName,
//       size: 160,
//       backgroundColor: Colors.white,
//     );

//     // 3. Upload images -> get URLs
//     final pictureUrls = await _uploadImages();

//     // 4. Prepare JSON
//     final userId = await _decodeUserId();
//     final lat = double.tryParse(_gpsLatController.text);
//     final lon = double.tryParse(_gpsLonController.text);
//     final altRaw = _altitudeController.text;
//     final altNumber = double.tryParse(
//       RegExp(r'[-]?\d+(\.\d+)?').stringMatch(altRaw) ?? '',
//     );

//     final body = {
//       "samp_name": sampName,
//       "collected_by": userId, // <-- ย้ายมาไว้ที่ root level
//       "sample_info": {
//         "samp_title": _sampleTitle,
//         "collection_date": collectionDT.toUtc().toIso8601String(),
//         "picture": pictureUrls,
//         "desc_samp": _descriptionController.text.trim(),
//         "organism": _organismController.text.trim(),
//         "env_medium": _envMediumController.text.trim(),
//         "collect_meth": _collectMethController.text.trim(),
//         "depth": double.tryParse(_depthController.text.trim()),
//         "isol_source": _isolSourceController.text.trim(),
//         "samp_collect_device": _sampCollectDeviceController.text.trim(),
//         "samp_size": _sampSizeController.text.trim(),
//         "bioproject_id": _bioprojectIdController.text.trim(),
//       },
//       "environment_info": {
//         "geo_latlon": (lat != null && lon != null) ? [lat, lon] : [],
//         "alt": altNumber,
//         "address": {
//           "subdistrict": _subdistrictController.text.trim(),
//           "district": _districtController.text.trim(),
//           "province": _provinceController.text.trim(),
//         },
//         "climate_info": {
//           "temp": double.tryParse(_tempController.text.trim()),
//           "humidity": double.tryParse(_humidityController.text.trim()),
//           "precpt": double.tryParse(_precptController.text.trim()),
//         },
//         "annual_precpt": double.tryParse(_annualPrecptController.text.trim()),
//         "annual_temp": double.tryParse(_annualTempController.text.trim()),
//         "slope_aspect": _slopeAspectController.text.trim(),
//         "slope_gradient": double.tryParse(_slopeGradientController.text.trim()),
//         "soil_horizon": _soilHorizonController.text.trim(),
//       },
//       "area_history": {
//         "agrochem_addition": _agrochemController.text.trim(),
//         "crop_rotation": _cropRotationController.text.trim(),
//         "cur_land_use": _curLandUseController.text.trim(),
//         "cur_vegetation": _curVegetationController.text.trim(),
//         "cur_vegetation_meth": _curVegetationMethController.text.trim(),
//         "drainage_class": _drainageClassController.text.trim(),
//         "extreme_event": _extremeEventController.text.trim(),
//         "fire": _fireController.text.trim(),
//         "flooding": _floodingController.text.trim(),
//         "previous_land_use": _previousLandUseController.text.trim(),
//         "previous_land_use_meth": _previousLandUseMethController.text.trim(),
//       },
//     };

//     // 5. POST to /samples
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString('auth_token');
//       final resp = await http.post(
//         Uri.parse('https://mccc-api.onrender.com/samples'),
//         headers: {
//           'Content-Type': 'application/json',
//           if (token != null) 'Authorization': 'Bearer $token',
//         },
//         body: jsonEncode(body),
//       );

//       if (resp.statusCode == 201) {
//         setState(() {
//           _submitting = false; // stop spinner
//           _submitted = true; // keep disabled, but show check
//         });
//         _showTransientOk('บันทึกสำเร็จ');
//       } else {
//         setState(() {
//           _submitting = false; // re-enable
//           _submitted = false;
//         });
//         _showTransientError('บันทึกไม่สำเร็จ ${resp.statusCode}');
//       }
//     } catch (_) {
//       setState(() {
//         _submitting = false; // re-enable
//         _submitted = false;
//       });
//       _showTransientError('บันทึกไม่สำเร็จ (network error)');
//     }
//   }

//   // --- เพิ่มตรงนี้ ---
//   // เมื่อกดปุ่ม Edit
//   void _enterEditMode() {
//     setState(() {
//       _isEditing = true;
//     });
//   }

//   Future<void> _deleteSample() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('auth_token');
//     final sampleId = _viewSampId; // หรือใช้ _viewSampName ถ้า API รองรับ
//     if (sampleId == null) return;
//     final resp = await http.delete(
//       Uri.parse('https://mccc-api.onrender.com/samples/$sampleId'),
//       headers: {'Authorization': 'Bearer $token'},
//     );
//     if (resp.statusCode == 200) {
//       _showTransientOk('ลบตัวอย่างสำเร็จ');
//       Navigator.of(context).pop(); // กลับหน้ารายการ
//     } else {
//       _showTransientError('เกิดข้อผิดพลาดในการลบ');
//     }
//   }

//   // เมื่อกดปุ่ม Save (ในโหมดแก้ไข)
//   Future<void> _saveEdits() async {
//     if (_sampleTitle == null || _sampleTitle!.isEmpty) {
//       _showTransientError('กรุณาเลือก Sample Title');
//       return;
//     }
//     final collectionDT = _composeCollectionDateTime();
//     if (collectionDT == null) {
//       _showTransientError('วันที่/เวลาไม่ถูกต้อง');
//       return;
//     }

//     final sampName = _viewSampName ?? _sampleNameController.text.trim();
//     if (sampName.isEmpty) {
//       _showTransientError('ไม่พบ Sample Name ที่จะบันทึก');
//       return;
//     }

//     setState(() => _submitting = true);

//     // เตรียมข้อมูล JSON body เหมือนกับตอน submit
//     final pictureUrls = await _uploadImages(); // (เผื่อมีการแก้รูป)
//     final userId = await _decodeUserId();
//     final lat = double.tryParse(_gpsLatController.text);
//     final lon = double.tryParse(_gpsLonController.text);
//     final altRaw = _altitudeController.text;
//     final altNumber = double.tryParse(
//       RegExp(r'[-]?\d+(\.\d+)?').stringMatch(altRaw) ?? '',
//     );

//     final body = {
//       "samp_name": sampName,
//       "collected_by": userId, // <-- ยืนยันว่ามี userId ที่ root level
//       "sample_info": {
//         "samp_title": _sampleTitle,
//         "collection_date": collectionDT.toUtc().toIso8601String(),
//         "picture": pictureUrls,
//         "desc_samp": _descriptionController.text.trim(),
//         "organism": _organismController.text.trim(),
//         "env_medium": _envMediumController.text.trim(),
//         "collect_meth": _collectMethController.text.trim(),
//         "depth": double.tryParse(_depthController.text.trim()),
//         "isol_source": _isolSourceController.text.trim(),
//         "samp_collect_device": _sampCollectDeviceController.text.trim(),
//         "samp_size": _sampSizeController.text.trim(),
//         "bioproject_id": _bioprojectIdController.text.trim(),
//       },
//       "environment_info": {
//         "geo_latlon": (lat != null && lon != null) ? [lat, lon] : [],
//         "alt": altNumber,
//         "address": {
//           "subdistrict": _subdistrictController.text.trim(),
//           "district": _districtController.text.trim(),
//           "province": _provinceController.text.trim(),
//         },

//         // เพิ่ม climate_info ตรงนี้
//         "climate_info": {
//           "temp": double.tryParse(_tempController.text.trim()),
//           "humidity": double.tryParse(_humidityController.text.trim()),
//           "precpt": double.tryParse(_precptController.text.trim()),
//         },
//         "annual_precpt": double.tryParse(_annualPrecptController.text.trim()),
//         "annual_temp": double.tryParse(_annualTempController.text.trim()),
//         "slope_aspect": _slopeAspectController.text.trim(),
//         "slope_gradient": double.tryParse(_slopeGradientController.text.trim()),
//         "soil_horizon": _soilHorizonController.text.trim(),
//       },
//       "area_history": {
//         "agrochem_addition": _agrochemController.text.trim(),
//         "crop_rotation": _cropRotationController.text.trim(),
//         "cur_land_use": _curLandUseController.text.trim(),
//         "cur_vegetation": _curVegetationController.text.trim(),
//         "cur_vegetation_meth": _curVegetationMethController.text.trim(),
//         "drainage_class": _drainageClassController.text.trim(),
//         "extreme_event": _extremeEventController.text.trim(),
//         "fire": _fireController.text.trim(),
//         "flooding": _floodingController.text.trim(),
//         "previous_land_use": _previousLandUseController.text.trim(),
//         "previous_land_use_meth": _previousLandUseMethController.text.trim(),
//       },
//     };

//     // ยิง PUT request ไปที่ Backend
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString('auth_token');
//       final resp = await http.put(
//         Uri.parse('https://mccc-api.onrender.com/samples/name/$sampName'),
//         headers: {
//           'Content-Type': 'application/json',
//           if (token != null) 'Authorization': 'Bearer $token',
//         },
//         body: jsonEncode(body),
//       );

//       if (resp.statusCode == 200) {
//         setState(() {
//           _isEditing = false; // กลับไปโหมด View
//           _submitted = true;
//         });
//         _showTransientOk('บันทึกการแก้ไขสำเร็จ');
//       } else {
//         _showTransientError('บันทึกไม่สำเร็จ: ${resp.statusCode}');
//       }
//     } catch (e) {
//       _showTransientError('เกิดข้อผิดพลาด: $e');
//     } finally {
//       setState(() => _submitting = false);
//     }
//   }

//   void _showTransientOk(String msg) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
//   }

//   void _showTransientError(String msg) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
//   }

//   // Reset form for a new entry
//   void _resetForm() {
//     setState(() {
//       _images.clear();
//       _currentIndex = 0;
//       _sampleTitle = null;
//       _generatedSampName = null;
//       _qrWidget = null;

//       _sampleNameController.clear();
//       _bioprojectIdController.clear();
//       _descriptionController.clear();
//       _organismController.clear();
//       _envMediumController.clear();
//       _collectMethController.clear();
//       _depthController.clear();
//       _isolSourceController.clear();
//       _sampCollectDeviceController.clear();
//       _sampSizeController.clear();
//       // Keep GPS/location as is, or uncomment to clear:
//       // _gpsLatController.clear();
//       // _gpsLonController.clear();
//       // _geoLocNameController.clear();
//       // _altitudeController.clear();

//       // Reset date/time to now
//       final now = DateTime.now();
//       _collectionDateController.text =
//           "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
//       _collectionTimeController.text =
//           "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

//       // Re-enable submit
//       _submitting = false;
//       _submitted = false; // <-- clear success state so button enables
//     });
//   }

//   @override
//   void dispose() {
//     _sampleNameController.dispose();
//     _organismController.dispose();
//     _bioprojectIdController.dispose();
//     _descriptionController.dispose();
//     _collectionDateController.dispose();
//     _collectionTimeController.dispose();
//     _gpsLatController.dispose();
//     _gpsLonController.dispose();
//     _geoLocNameController.dispose();
//     _altitudeController.dispose();
//     _envMediumController.dispose();
//     _collectMethController.dispose();
//     _depthController.dispose();
//     _isolSourceController.dispose();
//     _sampCollectDeviceController.dispose();
//     _sampSizeController.dispose();
//     _agrochemController.dispose();
//     _cropRotationController.dispose();
//     _curLandUseController.dispose();
//     _curVegetationController.dispose();
//     _curVegetationMethController.dispose();
//     _drainageClassController.dispose();
//     _extremeEventController.dispose();
//     _fireController.dispose();
//     _floodingController.dispose();
//     _previousLandUseController.dispose();
//     _previousLandUseMethController.dispose();
//     _tabController.dispose();
//     _subdistrictController.dispose();
//     _districtController.dispose();
//     _provinceController.dispose();
//     super.dispose();
//   }

//   Future<void> _selectCollectionDate() async {
//     DateTime now = DateTime.now();
//     DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.tryParse(_collectionDateController.text) ?? now,
//       firstDate: DateTime(1900),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       _safeSetState(() {
//         _collectionDateController.text =
//             "${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
//       });
//     }
//   }

//   Future<void> _selectCollectionTime() async {
//     TimeOfDay now = TimeOfDay.now();
//     TimeOfDay? picked = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay(
//         hour:
//             int.tryParse(_collectionTimeController.text.split(":")[0]) ??
//             now.hour,
//         minute:
//             int.tryParse(_collectionTimeController.text.split(":")[1]) ??
//             now.minute,
//       ),
//     );
//     if (picked != null) {
//       _safeSetState(() {
//         _collectionTimeController.text =
//             "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
//       });
//     }
//   }

//   Future<void> _pickImage() async {
//     final XFile? pickedFile = await _picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (pickedFile != null) {
//       _safeSetState(() {
//         _images.add(File(pickedFile.path));
//         _currentIndex = _images.length - 1;
//       });
//     }
//   }

//   Future<void> _takePhoto() async {
//     final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
//     if (photo != null) {
//       _safeSetState(() {
//         _images.add(File(photo.path));
//         _currentIndex = _images.length - 1;
//       });
//     }
//   }

//   void _showPrev() {
//     if (_images.isNotEmpty && _currentIndex > 0) {
//       _safeSetState(() {
//         _currentIndex--;
//       });
//     }
//   }

//   void _showNext() {
//     if (_images.isNotEmpty && _currentIndex < _images.length - 1) {
//       _safeSetState(() {
//         _currentIndex++;
//       });
//     }
//   }

//   void _deleteCurrentImage() {
//     if (_images.isNotEmpty) {
//       _safeSetState(() {
//         _images.removeAt(_currentIndex);
//         if (_currentIndex >= _images.length && _currentIndex > 0) {
//           _currentIndex--;
//         }
//       });
//     }
//   }

//   // --- Old-style theming helpers (match previous frames/buttons) ---
//   static const _brown = Color(0xFF8B4513);
//   static const _blue = Color(0xFF1E3F66);
//   static const _gray = Color.fromARGB(255, 226, 233, 235);
//   static const _darkGray = Color(0xFF444444);
//   static const _green = Color.fromARGB(255, 88, 144, 75);
//   InputDecoration _fieldDecoration(String label, {IconData? icon}) =>
//       InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(
//           color: Colors.black,
//           fontWeight: FontWeight.normal,
//         ),
//         prefixIcon: icon != null ? Icon(icon, color: Colors.black54) : null,
//         border: InputBorder.none,
//         enabledBorder: InputBorder.none,
//         focusedBorder: InputBorder.none,
//         errorBorder: InputBorder.none,
//         focusedErrorBorder: InputBorder.none,
//         fillColor: Colors.white,
//         filled: true,
//         contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
//       );
//   final ButtonStyle _primaryBtnStyle = ElevatedButton.styleFrom(
//     backgroundColor: _green,
//     foregroundColor: Colors.white,
//     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//   );

//   @override
//   Widget build(BuildContext context) {
//     final bool isFormEnabled = !_isScannedView || _isEditing;
//     final String displayUserName = _isScannedView
//         ? (_sampleCollectorName ?? '')
//         : (_currentUserName ?? '');

//     return Scaffold(
//       backgroundColor: _gray,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         toolbarHeight: 80,
//         title: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Image.asset(
//               'assets/mccc.png',
//               width: MediaQuery.of(context).size.width / 5,
//               fit: BoxFit.contain,
//               errorBuilder: (context, error, stackTrace) => const Icon(
//                 Icons.image_not_supported,
//                 size: 40,
//                 color: Colors.red,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   _isScannedView ? 'Sample' : 'New Sample',
//                   style: const TextStyle(
//                     color: Colors.black,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 25,
//                   ),
//                 ),
//                 const SizedBox(width: 3),
//                 Image.asset(
//                   'assets/leaf.png',
//                   width: 25,
//                   height: 25,
//                   fit: BoxFit.contain,
//                   errorBuilder: (context, error, stackTrace) =>
//                       const Icon(Icons.eco, size: 24, color: Colors.green),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         centerTitle: true,
//         actions: [],
//         bottom: TabBar(
//           controller: _tabController,
//           labelColor: const Color.fromARGB(255, 248, 248, 249),
//           unselectedLabelColor: const Color.fromRGBO(42, 42, 42, 0.976),
//           indicator: BoxDecoration(
//             color: _green, // สีพื้นหลังแท็บที่เลือก
//           ),
//           indicatorSize: TabBarIndicatorSize.tab,
//           tabs: const [
//             Tab(text: 'ข้อมูลตัวอย่าง'),
//             Tab(text: 'สภาพแวดล้อม'),
//             Tab(text: 'ประวัติพื้นที่'),
//           ],
//         ),
//       ),

//       bottomNavigationBar: Container(
//         color: Colors.white, // <-- เพิ่ม Container และกำหนดสีที่นี่
//         child: SafeArea(
//           top: false,
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//             child: _isScannedView
//                 ? Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           icon: const Icon(Icons.delete),
//                           label: const Text('ลบ'),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.red,
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                           ),
//                           onPressed: isFormEnabled
//                               ? () async {
//                                   final confirm = await showDialog<bool>(
//                                     context: context,
//                                     builder: (context) => AlertDialog(
//                                       title: const Text('ยืนยันการลบ'),
//                                       content: const Text(
//                                         'คุณต้องการลบตัวอย่างนี้จริงหรือไม่?',
//                                       ),
//                                       actions: [
//                                         TextButton(
//                                           child: const Text('ยกเลิก'),
//                                           onPressed: () =>
//                                               Navigator.of(context).pop(false),
//                                         ),
//                                         TextButton(
//                                           child: const Text(
//                                             'ลบ',
//                                             style: TextStyle(color: Colors.red),
//                                           ),
//                                           onPressed: () =>
//                                               Navigator.of(context).pop(true),
//                                         ),
//                                       ],
//                                     ),
//                                   );
//                                   if (confirm == true) {
//                                     // TODO: เรียก API ลบ sample โดยใช้ _sampleId
//                                     // ตัวอย่าง:
//                                     await _deleteSample();
//                                   }
//                                 }
//                               : null,
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: OutlinedButton.icon(
//                           onPressed: isFormEnabled ? _saveEdits : null,
//                           icon: const Icon(Icons.save),
//                           label: const Text('Save'),
//                           style: OutlinedButton.styleFrom(
//                             foregroundColor: _green,
//                             side: const BorderSide(
//                               color: Color.fromARGB(255, 10, 10, 10),
//                               width: 2,
//                             ),
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           style: _primaryBtnStyle,
//                           onPressed: !isFormEnabled ? _enterEditMode : null,
//                           icon: const Icon(Icons.edit),
//                           label: const Text('Edit'),
//                         ),
//                       ),
//                     ],
//                   )
//                 : Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton.icon(
//                           onPressed: _resetForm,
//                           icon: const Icon(Icons.fiber_new),
//                           label: const Text('New'),
//                           style: OutlinedButton.styleFrom(
//                             foregroundColor: _green,
//                             side: const BorderSide(color: _green, width: 2),
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           style: _primaryBtnStyle,
//                           onPressed: (_submitting || _submitted)
//                               ? null
//                               : _submitSample,
//                           icon: _submitting
//                               ? const SizedBox(
//                                   width: 18,
//                                   height: 18,
//                                   child: CircularProgressIndicator(
//                                     strokeWidth: 2,
//                                     color: Colors.white,
//                                   ),
//                                 )
//                               : (_submitted
//                                     ? const Icon(Icons.check_circle_rounded)
//                                     : const Icon(Icons.cloud_upload)),
//                           label: Text(_submitted ? 'บันทึกแล้ว' : 'ส่งข้อมูล'),
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//         ),
//       ),

//       body: TabBarView(
//         controller: _tabController,
//         children: [
//           // Tab 1: Sample Info
//           SingleChildScrollView(
//             padding: const EdgeInsets.only(top: 12),
//             child: AbsorbPointer(
//               absorbing: !isFormEnabled,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (_currentUserName != null && _currentUserName!.isNotEmpty)
//                     Padding(
//                       padding: const EdgeInsets.only(
//                         right: 12,
//                         bottom: 12,
//                       ), // ระยะขวาและใต้
//                       child: Center(
//                         child: Text(
//                           'ผู้บันทึก: ${displayUserName}',
//                           style: const TextStyle(
//                             color: Color.fromARGB(
//                               255,
//                               49,
//                               49,
//                               49,
//                             ), // Using a dark blue for contrast
//                             fontWeight: FontWeight.bold,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ),
//                     ),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _sampleNameController,
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Sample Name (อัตโนมัติ)',
//                         prefixIcon: Icon(
//                           Icons.label,
//                           color: _green,
//                         ), // ใช้ prefixIcon แทน icon
//                         isDense: true,
//                         contentPadding: EdgeInsets.symmetric(
//                           vertical: 0,
//                           horizontal: 12,
//                         ),
//                         border: InputBorder.none,
//                         enabledBorder: InputBorder.none,
//                         focusedBorder: InputBorder.none,
//                         fillColor: Colors.white,
//                         filled: true,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   // QR frame reduced, no rounded corners, size to QR
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       SizedBox(
//                         width: 170,
//                         height: 170,
//                         child: Container(
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.white, width: 2),
//                             color: Colors.white,
//                           ),
//                           alignment: Alignment.center,
//                           child:
//                               _qrWidget ??
//                               const Icon(
//                                 Icons.qr_code_2,
//                                 size: 120,
//                                 color: _brown,
//                               ),
//                         ),
//                       ),
//                       const SizedBox(width: 16), // ระยะห่างระหว่าง QR กับปุ่ม
//                       ElevatedButton.icon(
//                         onPressed: _printQr,
//                         style: _primaryBtnStyle,
//                         icon: const Icon(Icons.print),
//                         label: const Text('พิมพ์ QRcode'),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 14),

//                   Row(
//                     children: [
//                       Expanded(
//                         flex: 5,
//                         child: Container(
//                           width: double.infinity,
//                           child: TextFormField(
//                             controller: _collectionDateController,
//                             readOnly: true,
//                             onTap: _selectCollectionDate,
//                             decoration: InputDecoration(
//                               labelText: 'Collection Date',
//                               prefixIcon: Icon(
//                                 Icons.calendar_today,
//                                 color: _green,
//                               ), // เปลี่ยนเป็น suffixIcon
//                               isDense: true,
//                               contentPadding: EdgeInsets.symmetric(
//                                 vertical: 0,
//                                 horizontal: 12,
//                               ),
//                               border: InputBorder.none,
//                               enabledBorder: InputBorder.none,
//                               focusedBorder: InputBorder.none,
//                               fillColor: Colors.white,
//                               filled: true,
//                             ),
//                             style: const TextStyle(color: _darkGray),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         flex: 3,
//                         child: Container(
//                           width: double.infinity,
//                           child: TextFormField(
//                             controller: _collectionTimeController,
//                             readOnly: true,
//                             onTap: _selectCollectionTime,
//                             decoration: InputDecoration(
//                               labelText: 'Time',
//                               prefixIcon: Icon(
//                                 Icons.access_time,
//                                 color: _green,
//                               ), // เปลี่ยนเป็น suffixIcon
//                               isDense: true,
//                               contentPadding: EdgeInsets.symmetric(
//                                 vertical: 0,
//                                 horizontal: 12,
//                               ),
//                               border: InputBorder.none,
//                               enabledBorder: InputBorder.none,
//                               focusedBorder: InputBorder.none,
//                               fillColor: Colors.white,
//                               filled: true,
//                             ),
//                             style: const TextStyle(color: _darkGray),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: DropdownButtonFormField<String>(
//                       value: _sampleTitle,
//                       items: const [
//                         DropdownMenuItem(value: 'Soil', child: Text('Soil')),
//                         DropdownMenuItem(value: 'Plant', child: Text('Plant')),
//                         DropdownMenuItem(value: 'Water', child: Text('Water')),
//                         DropdownMenuItem(
//                           value: 'Insect',
//                           child: Text('Insect'),
//                         ),
//                       ],
//                       onChanged: (v) => setState(() => _sampleTitle = v),
//                       decoration: _fieldDecoration('Sample Title'),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _bioprojectIdController,
//                       decoration: _fieldDecoration('Bio Project ID'),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   // Image frame + buttons (full width, with on-photo arrows)
//                   SizedBox(
//                     width: double.infinity,
//                     child: Column(
//                       children: [
//                         Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             Container(
//                               width: double.infinity,
//                               height: 350,
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: Colors.white,
//                                   width: 2,
//                                 ),
//                                 color: Colors.white,
//                               ),
//                               child: _images.isEmpty
//                                   ? Center(
//                                       child: Column(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         children: const [
//                                           Icon(
//                                             Icons.image,
//                                             size: 64,
//                                             color: _brown,
//                                           ),
//                                           SizedBox(height: 12),
//                                           Text(
//                                             'No image',
//                                             style: TextStyle(
//                                               fontSize: 18,
//                                               color: _brown,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     )
//                                   : ClipRRect(
//                                       child: Image.file(
//                                         _images[_currentIndex],
//                                         fit: BoxFit.cover,
//                                         width: double.infinity,
//                                         height: 260,
//                                       ),
//                                     ),
//                             ),
//                             if (_images.isNotEmpty && _currentIndex > 0)
//                               Positioned(
//                                 left: 0,
//                                 child: SizedBox(
//                                   width: 48,
//                                   height: 48,
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.white.withOpacity(0.9),
//                                       shape: BoxShape.circle,
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.1),
//                                           blurRadius: 8,
//                                           offset: const Offset(0, 2),
//                                         ),
//                                       ],
//                                     ),
//                                     child: IconButton(
//                                       padding: EdgeInsets.zero,
//                                       icon: const Icon(
//                                         Icons.arrow_back_ios_new_rounded,
//                                         color: _green,
//                                         size: 28,
//                                       ),
//                                       onPressed: _showPrev,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             if (_images.isNotEmpty &&
//                                 _currentIndex < _images.length - 1)
//                               Positioned(
//                                 right: 0,
//                                 child: SizedBox(
//                                   width: 48,
//                                   height: 48,
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.white.withOpacity(0.9),
//                                       shape: BoxShape.circle,
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.1),
//                                           blurRadius: 8,
//                                           offset: const Offset(0, 2),
//                                         ),
//                                       ],
//                                     ),
//                                     child: IconButton(
//                                       padding: EdgeInsets.zero,
//                                       icon: const Icon(
//                                         Icons.arrow_forward_ios_rounded,
//                                         color: _green,
//                                         size: 28,
//                                       ),
//                                       onPressed: _showNext,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                         const SizedBox(height: 12),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             ElevatedButton.icon(
//                               onPressed: _pickImage,
//                               icon: const Icon(Icons.photo_library),
//                               label: const Text('ไฟล์'),
//                               style: _primaryBtnStyle,
//                             ),
//                             const SizedBox(width: 12),
//                             ElevatedButton.icon(
//                               onPressed: _takePhoto,
//                               icon: const Icon(Icons.camera_alt),
//                               label: const Text('กล้อง'),
//                               style: _primaryBtnStyle,
//                             ),
//                             const SizedBox(width: 12),
//                             ElevatedButton.icon(
//                               onPressed: _images.isNotEmpty
//                                   ? _deleteCurrentImage
//                                   : null,
//                               icon: const Icon(Icons.delete),
//                               label: const Text('ลบ'),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.red.shade700,
//                                 foregroundColor: Colors.white,
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 20,
//                                   vertical: 12,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   // Remaining fields with icons
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _descriptionController,
//                       maxLines: 2,
//                       decoration: InputDecoration(
//                         labelText: 'อธิบายเพิ่มเติม',
//                         suffixIcon: Icon(
//                           Icons.description,
//                           color: _green,
//                         ), // เปลี่ยนเป็น suffixIcon
//                         isDense: true,
//                         contentPadding: EdgeInsets.symmetric(
//                           vertical: 0,
//                           horizontal: 12,
//                         ),
//                         border: InputBorder.none,
//                         enabledBorder: InputBorder.none,
//                         focusedBorder: InputBorder.none,
//                         fillColor: Colors.white,
//                         filled: true,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _organismController,
//                       decoration: _fieldDecoration('Organism'),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _envMediumController,
//                       decoration: _fieldDecoration('env_medium'),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _collectMethController,
//                       decoration: _fieldDecoration(
//                         'วิธีการเก็บตัวอย่าง',
//                         icon: Icons.construction,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _sampCollectDeviceController,
//                       decoration: _fieldDecoration(
//                         'เครื่องมือเก็บตัวอย่าง',
//                         icon: Icons.build,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _depthController,
//                       keyboardType: TextInputType.number,
//                       decoration: _fieldDecoration(
//                         'ความลึก (cm)',
//                         icon: Icons.straighten,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _isolSourceController,
//                       decoration: _fieldDecoration(
//                         'isol_source',
//                         icon: Icons.source,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _sampSizeController,
//                       decoration: _fieldDecoration(
//                         'ขนาดตัวอย่าง',
//                         icon: Icons.straighten,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                 ],
//               ),
//             ),
//           ),

//           // Tab 2: Environment
//           SingleChildScrollView(
//             padding: const EdgeInsets.only(top: 12),
//             child: AbsorbPointer(
//               absorbing: !isFormEnabled,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     '  GPS',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: _green,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Container(
//                           width: double.infinity,
//                           child: TextFormField(
//                             controller: _gpsLatController, // <-- เพิ่มบรรทัดนี้
//                             decoration: InputDecoration(
//                               labelText: 'Lat',
//                               prefixIcon: Icon(
//                                 Icons.location_on,
//                                 color: _green,
//                               ), // เปลี่ยนเป็น suffixIcon
//                               isDense: true,
//                               contentPadding: EdgeInsets.symmetric(
//                                 vertical: 0,
//                                 horizontal: 12,
//                               ),
//                               border: InputBorder.none,
//                               enabledBorder: InputBorder.none,
//                               focusedBorder: InputBorder.none,
//                               fillColor: Colors.white,
//                               filled: true,
//                             ),
//                             keyboardType: const TextInputType.numberWithOptions(
//                               decimal: true,
//                               signed: true,
//                             ),
//                             style: const TextStyle(color: _darkGray),
//                             onChanged: (_) {
//                               final lat = double.tryParse(
//                                 _gpsLatController.text,
//                               );
//                               final lon = double.tryParse(
//                                 _gpsLonController.text,
//                               );
//                               if (lat != null && lon != null)
//                                 _fetchLocationAndAltitude(lat, lon);
//                             },
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Container(
//                           width: double.infinity,
//                           child: TextFormField(
//                             controller: _gpsLonController,
//                             decoration: InputDecoration(
//                               labelText: 'Lon',
//                               prefixIcon: Icon(
//                                 Icons.location_on,
//                                 color: _green,
//                               ),
//                               isDense: true,
//                               contentPadding: EdgeInsets.symmetric(
//                                 vertical: 0,
//                                 horizontal: 12,
//                               ),
//                               border: InputBorder.none,
//                               enabledBorder: InputBorder.none,
//                               focusedBorder: InputBorder.none,
//                               fillColor: Colors.white,
//                               filled: true,
//                             ),
//                             keyboardType: const TextInputType.numberWithOptions(
//                               decimal: true,
//                               signed: true,
//                             ),
//                             style: const TextStyle(color: _darkGray),
//                             onChanged: (_) {
//                               final lat = double.tryParse(
//                                 _gpsLatController.text,
//                               );
//                               final lon = double.tryParse(
//                                 _gpsLonController.text,
//                               );
//                               if (lat != null && lon != null)
//                                 _fetchLocationAndAltitude(lat, lon);
//                             },
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 14),

//                   const Text(
//                     '  Location',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: _green,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _subdistrictController,
//                       decoration: _fieldDecoration(
//                         'ตำบล',
//                         icon: Icons.location_city,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _districtController,
//                       decoration: _fieldDecoration(
//                         'อำเภอ',
//                         icon: Icons.location_city,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _provinceController,
//                       decoration: _fieldDecoration('จังหวัด', icon: Icons.map),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   const Text(
//                     '  Climate',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: _green,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _tempController,
//                       keyboardType: TextInputType.number,
//                       decoration: _fieldDecoration(
//                         'อุณหภูมิ (°C) ',
//                         icon: Icons.thermostat,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _humidityController,
//                       keyboardType: TextInputType.number,
//                       decoration: _fieldDecoration(
//                         'ความชื้นอากาศ (%)',
//                         icon: Icons.water_drop,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _precptController,
//                       keyboardType: TextInputType.number,
//                       decoration: _fieldDecoration(
//                         'ปริมาณน้ำฝน (มม.)',
//                         icon: Icons.cloud,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _annualPrecptController,
//                       keyboardType: TextInputType.number,
//                       decoration: _fieldDecoration(
//                         'ปริมาณฝนเฉลี่ยรายปี (มม.)',
//                         icon: Icons.cloud_queue,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _annualTempController,
//                       keyboardType: TextInputType.number,
//                       decoration: _fieldDecoration(
//                         'อุณหภูมิเฉลี่ยรายปี (°C)',
//                         icon: Icons.thermostat_auto,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   const Text(
//                     '  Area',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: _green,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _altitudeController,
//                       decoration: _fieldDecoration(
//                         'ความสูงจากระดับน้ำทะเล (เมตร)',
//                         icon: Icons.terrain,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _slopeAspectController,
//                       decoration: _fieldDecoration(
//                         'ทิศทางลาดเอียง',
//                         icon: Icons.landscape,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _slopeGradientController,
//                       keyboardType: TextInputType.number,
//                       decoration: _fieldDecoration(
//                         'ความชันของพื้นที่ (องศา)',
//                         icon: Icons.trending_up,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _soilHorizonController,
//                       decoration: _fieldDecoration(
//                         'Soil Horizon',
//                         icon: Icons.layers,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                 ],
//               ),
//             ),
//           ),

//           // Tab 3: Area History
//           SingleChildScrollView(
//             padding: const EdgeInsets.only(top: 12),
//             child: AbsorbPointer(
//               absorbing: !isFormEnabled,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _curLandUseController,
//                       decoration: _fieldDecoration(
//                         'การใช้ที่ดินปัจจุบัน',
//                         icon: Icons.landscape,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _curVegetationController,
//                       decoration: _fieldDecoration(
//                         'พืชพรรณปัจจุบัน',
//                         icon: Icons.grass,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _curVegetationMethController,
//                       decoration: _fieldDecoration(
//                         'วิธีการบันทึกพืชพรรณ',
//                         icon: Icons.assignment,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _agrochemController,
//                       decoration: _fieldDecoration(
//                         'การใช้สารเคมีเกษตร',
//                         icon: Icons.science,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _cropRotationController,
//                       decoration: _fieldDecoration(
//                         'การหมุนเวียนพืชปลูก',
//                         icon: Icons.autorenew,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),

//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _previousLandUseController,
//                       decoration: _fieldDecoration(
//                         'การใช้ที่ดินก่อนหน้า',
//                         icon: Icons.history,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _previousLandUseMethController,
//                       decoration: _fieldDecoration(
//                         'วิธีการบันทึกการใช้ที่ดินก่อนหน้า',
//                         icon: Icons.assignment_turned_in,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _drainageClassController,
//                       decoration: _fieldDecoration(
//                         'ระดับระบายน้ำ',
//                         icon: Icons.water,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _extremeEventController,
//                       decoration: _fieldDecoration(
//                         'เหตุการณ์สภาพอากาศสุดขั้ว',
//                         icon: Icons.warning,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _fireController,
//                       decoration: _fieldDecoration(
//                         'ประวัติไฟไหม้',
//                         icon: Icons.local_fire_department,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Container(
//                     width: double.infinity,
//                     child: TextFormField(
//                       controller: _floodingController,
//                       decoration: _fieldDecoration(
//                         'ประวัติน้ำท่วม',
//                         icon: Icons.waves,
//                       ),
//                       style: const TextStyle(color: _darkGray),
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Fetch sample data from API by sampName
//   Future<void> _fetchSampleData(String sampName) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString('auth_token');

//       print('DEBUG: Fetching sample data for: $sampName');

//       final resp = await http
//           .get(
//             Uri.parse('https://mccc-api.onrender.com/samples/name/$sampName'),
//             headers: {
//               'Content-Type': 'application/json',
//               if (token != null) 'Authorization': 'Bearer $token',
//             },
//           )
//           .timeout(const Duration(seconds: 10));

//       print('DEBUG: Response status: ${resp.statusCode}');
//       print('DEBUG: Response body: ${resp.body}');

//       if (resp.statusCode == 200) {
//         final data = jsonDecode(resp.body);
//         if (data['collected_by'] != null) {
//           if (data['collected_by'] is Map &&
//               data['collected_by']['name'] != null) {
//             _sampleCollectorName = data['collected_by']['name'].toString();
//           } else if (data['collected_by'] is String) {
//             _sampleCollectorName = data['collected_by'].toString();
//           }
//         }
//         print('DEBUG: Parsed data: $data');

//         // Download images first (outside setState)
//         final pictures = data['sample_info']?['picture'] as List?;
//         final downloadedImages = <File>[];
//         if (pictures != null && pictures.isNotEmpty) {
//           for (var url in pictures) {
//             if (url != null && url.toString().isNotEmpty) {
//               final file = await _downloadImage(url.toString());
//               if (file != null) {
//                 downloadedImages.add(file);
//               }
//             }
//           }
//         }
//         if (data['collected_by'] != null) {
//           if (data['collected_by'] is Map &&
//               data['collected_by']['name'] != null) {
//             _sampleCollectorName = data['collected_by']['name'].toString();
//           } else if (data['collected_by'] is String) {
//             _sampleCollectorName = data['collected_by'].toString();
//           }
//         }
//         _safeSetState(() {
//           // Populate fields with fetched data
//           final sampleInfo = data['sample_info'] ?? {};
//           final envInfo = data['environment_info'] ?? {};
//           final areaHistory = data['area_history'] ?? {};

//           // Sample info
//           _viewSampId = data['_id']?.toString();
//           _sampleTitle = sampleInfo['samp_title'];
//           _descriptionController.text =
//               sampleInfo['desc_samp']?.toString() ?? '';
//           _organismController.text = sampleInfo['organism']?.toString() ?? '';
//           _envMediumController.text =
//               sampleInfo['env_medium']?.toString() ?? '';
//           _collectMethController.text =
//               sampleInfo['collect_meth']?.toString() ?? '';
//           _depthController.text = sampleInfo['depth']?.toString() ?? '';
//           _isolSourceController.text =
//               sampleInfo['isol_source']?.toString() ?? '';
//           _sampCollectDeviceController.text =
//               sampleInfo['samp_collect_device']?.toString() ?? '';
//           _sampSizeController.text = sampleInfo['samp_size']?.toString() ?? '';
//           _bioprojectIdController.text =
//               sampleInfo['bioproject_id']?.toString() ?? '';

//           // เพิ่มตรงนี้สำหรับ climate_info
//           final climateInfo = envInfo['climate_info'] ?? {};
//           _tempController.text = climateInfo['temp']?.toString() ?? '';
//           _humidityController.text = climateInfo['humidity']?.toString() ?? '';
//           _precptController.text = climateInfo['precpt']?.toString() ?? '';
//           _annualPrecptController.text =
//               envInfo['annual_precpt']?.toString() ?? '';
//           _annualTempController.text = envInfo['annual_temp']?.toString() ?? '';
//           _slopeAspectController.text =
//               envInfo['slope_aspect']?.toString() ?? '';
//           _slopeGradientController.text =
//               envInfo['slope_gradient']?.toString() ?? '';
//           _soilHorizonController.text =
//               envInfo['soil_horizon']?.toString() ?? '';
//           // Collection date/time
//           if (sampleInfo['collection_date'] != null) {
//             try {
//               final dt = DateTime.parse(
//                 sampleInfo['collection_date'],
//               ).toLocal();
//               _collectionDateController.text =
//                   "${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
//               _collectionTimeController.text =
//                   "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
//             } catch (e) {
//               print('DEBUG: Error parsing collection_date: $e');
//             }
//           }

//           // GPS/location fields
//           final geoLatLon = envInfo['geo_latlon'];
//           if (geoLatLon is List && geoLatLon.length == 2) {
//             _gpsLatController.text = geoLatLon[0]?.toString() ?? '';
//             _gpsLonController.text = geoLatLon[1]?.toString() ?? '';
//           }

//           // Address fields with null safety
//           final address = envInfo['address'];
//           if (address != null && address is Map) {
//             _subdistrictController.text =
//                 address['subdistrict']?.toString() ?? '';
//             _districtController.text = address['district']?.toString() ?? '';
//             _provinceController.text = address['province']?.toString() ?? '';
//             _subdistrictName = address['subdistrict']?.toString() ?? '';
//             _districtName = address['district']?.toString() ?? '';
//             _provinceName = address['province']?.toString() ?? '';
//           }

//           // Altitude
//           final alt = envInfo['alt'];
//           if (alt != null) {
//             _altitudeController.text = "$alt";
//           }

//           // Area history
//           _agrochemController.text =
//               areaHistory['agrochem_addition']?.toString() ?? '';
//           _cropRotationController.text =
//               areaHistory['crop_rotation']?.toString() ?? '';
//           _curLandUseController.text =
//               areaHistory['cur_land_use']?.toString() ?? '';
//           _curVegetationController.text =
//               areaHistory['cur_vegetation']?.toString() ?? '';
//           _curVegetationMethController.text =
//               areaHistory['cur_vegetation_meth']?.toString() ?? '';
//           _drainageClassController.text =
//               areaHistory['drainage_class']?.toString() ?? '';
//           _extremeEventController.text =
//               areaHistory['extreme_event']?.toString() ?? '';
//           _fireController.text = areaHistory['fire']?.toString() ?? '';
//           _floodingController.text = areaHistory['flooding']?.toString() ?? '';
//           _previousLandUseController.text =
//               areaHistory['previous_land_use']?.toString() ?? '';
//           _previousLandUseMethController.text =
//               areaHistory['previous_land_use_meth']?.toString() ?? '';

//           // Set downloaded images
//           if (downloadedImages.isNotEmpty) {
//             _images.clear();
//             _images.addAll(downloadedImages);
//             _currentIndex = 0;
//           }
//         });

//         _showTransientOk('โหลดข้อมูลตัวอย่างสำเร็จ');
//       } else {
//         print('DEBUG: Error response: ${resp.body}');
//         _showTransientError('ไม่พบข้อมูลตัวอย่างนี้ (${resp.statusCode})');
//       }
//     } on TimeoutException {
//       print('DEBUG: Timeout fetching sample data');
//       _showTransientError('หมดเวลาเชื่อมต่อเซิร์ฟเวอร์');
//     } catch (e, stackTrace) {
//       print('DEBUG: Fetch sample data error: $e');
//       print('DEBUG: Stack trace: $stackTrace');
//       _showTransientError('เกิดข้อผิดพลาดในการดึงข้อมูลตัวอย่าง');
//     }
//   }

//   // Download image from URL and save to temporary directory
//   Future<File?> _downloadImage(String url) async {
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final bytes = response.bodyBytes;
//         final dir = await Directory.systemTemp.createTemp();
//         final file = File(
//           '${dir.path}/image_${DateTime.now().millisecondsSinceEpoch}.jpg',
//         );
//         await file.writeAsBytes(bytes);
//         return file;
//       }
//     } catch (e) {
//       print('Image download error: $e');
//     }
//     return null;
//   }
// }

// // NOTE: Add dependency in pubspec.yaml:
// // dependencies:
// //   qr_flutter: ^4.1.0
// // (Run `flutter pub get` after adding.)

// // Restore clean ensureLocationPermission function (was corrupted inside Tab 3 previously)
// Future<void> ensureLocationPermission(BuildContext context) async {
//   bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//   if (!serviceEnabled) {
//     // GPS is not enabled, show a dialog or handle accordingly
//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('GPS is Off'),
//         content: const Text(
//           'Please enable location services (GPS) to use this app.',
//         ),
//         actions: [
//           // Remove exit(0); just close dialog
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(),
//             child: const Text('OK'),
//           ),
//         ],
//       ),
//     );
//     return;
//   }

//   LocationPermission permission = await Geolocator.checkPermission();
//   if (permission == LocationPermission.denied) {
//     permission = await Geolocator.requestPermission();
//     if (permission == LocationPermission.denied) {
//       await showDialog(
//         context: context,
//         builder: (ctx) => AlertDialog(
//           title: const Text('Permission Denied'),
//           content: const Text(
//             'Location permission is required to use GPS autofill.',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(ctx).pop(),
//               child: const Text('OK'),
//             ),
//           ],
//         ),
//       );
//       return;
//     }
//   }
//   if (permission == LocationPermission.deniedForever) {
//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Permission Denied Forever'),
//         content: const Text(
//           'Please enable location permission in app settings.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(),
//             child: const Text('OK'),
//           ),
//         ],
//       ),
//     );
//     return;
//   }
// }

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   final prefs = await SharedPreferences.getInstance();
//   final hasLaunched = prefs.getBool('has_launched') ?? false;
//   bool loggedIn = prefs.getBool('logged_in') ?? false;

//   if (!hasLaunched) {
//     await prefs.setBool('has_launched', true);
//     loggedIn = false;
//     await prefs.setBool('logged_in', false);
//   }

//   runApp(
//     MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => SampleProvider()),
//         // เพิ่ม provider อื่น ๆ ถ้ามี
//       ],
//       child: McccApp(initialLoggedIn: loggedIn),
//     ),
//   );
// }

// class McccApp extends StatelessWidget {
//   // renamed from MyApp
//   final bool initialLoggedIn;
//   const McccApp({super.key, required this.initialLoggedIn});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'MCCC',
//       debugShowCheckedModeBanner: false,
//       localizationsDelegates: const [
//         FormBuilderLocalizations.delegate,
//         ...GlobalMaterialLocalizations.delegates,
//         GlobalWidgetsLocalizations.delegate,
//       ],
//       supportedLocales: FormBuilderLocalizations.supportedLocales,
//       theme: ThemeData.light().copyWith(
//         appBarTheme: const AppBarTheme().copyWith(
//           backgroundColor: Colors.blue.shade200,
//         ),
//       ),
//       home: initialLoggedIn ? const MenuPage() : const LoginPage(),
//     );
//   }
// }

// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});

//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// // Top sliding notification widget
// class _TopSnackWidget extends StatefulWidget {
//   final String message;
//   final Color backgroundColor;
//   final Duration duration;
//   final VoidCallback onClosed;

//   const _TopSnackWidget({
//     required this.message,
//     required this.backgroundColor,
//     required this.duration,
//     required this.onClosed,
//   });

//   @override
//   State<_TopSnackWidget> createState() => _TopSnackWidgetState();
// }

// class _TopSnackWidgetState extends State<_TopSnackWidget>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<Offset> _offsetAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _offsetAnimation = Tween<Offset>(
//       begin: const Offset(0, -1),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

//     _controller.forward();

//     Future.delayed(widget.duration, () {
//       if (mounted) {
//         _controller.reverse().then((_) {
//           widget.onClosed();
//         });
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       top: 0,
//       left: 0,
//       right: 0,
//       child: SlideTransition(
//         position: _offsetAnimation,
//         child: Material(
//           color: Colors.transparent,
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             margin: EdgeInsets.only(
//               top: MediaQuery.of(context).padding.top,
//               left: 8,
//               right: 8,
//             ),
//             decoration: BoxDecoration(
//               color: widget.backgroundColor,
//               borderRadius: BorderRadius.circular(8),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black26,
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Text(
//               widget.message,
//               style: const TextStyle(color: Colors.white, fontSize: 14),
//               textAlign: TextAlign.center,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _LoginPageState extends State<LoginPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   bool _sendingReset = false;
//   bool _registering = false;
//   bool _loggingIn = false; // <-- added flag
//   bool _showPassword = false;
//   // --- Top SnackBar (slide from top) helpers ---
//   void _showTopSnack(
//     String message, {
//     Color backgroundColor = Colors.black87,
//     Duration duration = const Duration(seconds: 3),
//   }) {
//     if (!mounted) return;
//     final overlay = Overlay.of(context);
//     if (overlay == null) return;

//     late OverlayEntry entry;
//     entry = OverlayEntry(
//       builder: (ctx) => _TopSnackWidget(
//         message: message,
//         backgroundColor: backgroundColor,
//         duration: duration,
//         onClosed: () {
//           if (entry.mounted) entry.remove();
//         },
//       ),
//     );
//     overlay.insert(entry);
//   }

//   void _showLoading(String message) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => WillPopScope(
//         onWillPop: () async => false,
//         child: AlertDialog(
//           content: Row(
//             children: [
//               const SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: CircularProgressIndicator(strokeWidth: 3),
//               ),
//               const SizedBox(width: 16),
//               Expanded(child: Text(message)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _hideLoading() {
//     if (Navigator.of(context, rootNavigator: true).canPop()) {
//       Navigator.of(context, rootNavigator: true).pop();
//     }
//   }

//   Future<void> _showForgotPasswordDialog() async {
//     final controller = TextEditingController(text: _emailController.text);
//     await showDialog(
//       context: context,
//       builder: (ctx) {
//         return AlertDialog(
//           title: const Text('ลืมรหัสผ่าน'),
//           content: TextField(
//             controller: controller,
//             keyboardType: TextInputType.emailAddress,
//             decoration: const InputDecoration(
//               labelText: 'Email',
//               hintText: 'กรอกอีเมลของคุณ',
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(ctx).pop(),
//               child: const Text('ยกเลิก'),
//             ),
//             TextButton(
//               onPressed: _sendingReset
//                   ? null
//                   : () async {
//                       final email = controller.text.trim();
//                       if (!email.contains('@')) {
//                         _showTopSnack(
//                           'กรุณากรอกอีเมลให้ถูกต้อง',
//                           backgroundColor: Colors.red.shade700,
//                         );
//                         return;
//                       }
//                       Navigator.of(ctx).pop();
//                       await _sendResetRequest(email);
//                     },
//               child: const Text('ยืนยัน'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _sendResetRequest(String email) async {
//     if (_sendingReset) return;
//     _sendingReset = true;
//     _showLoading('กำลังส่งคำขอ...');
//     try {
//       // เปลี่ยน URL ให้ตรงกับ endpoint ใน index.js ของคุณ
//       final uri = Uri.parse('https://mccc-api.onrender.com/forgot-password');
//       final res = await http.post(
//         uri,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'email': email}),
//       );
//       if (!mounted) return;
//       _hideLoading();
//       if (res.statusCode == 200) {
//         _showTopSnack(
//           'ส่งคำขอตั้งรหัสผ่านใหม่สำเร็จ กรุณาตรวจสอบอีเมล',
//           backgroundColor: Colors.green.shade700,
//         );
//       } else {
//         final msg = res.body.isNotEmpty ? res.body : 'ส่งคำขอไม่สำเร็จ';
//         _showTopSnack(
//           '$msg (${res.statusCode})',
//           backgroundColor: Colors.red.shade700,
//         );
//       }
//     } catch (_) {
//       if (!mounted) return;
//       _hideLoading();
//       _showTopSnack(
//         'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้',
//         backgroundColor: Colors.red.shade700,
//       );
//     } finally {
//       _sendingReset = false;
//     }
//   }

//   Future<void> _showRegisterDialog() async {
//     final emailCtl = TextEditingController(); // start empty
//     final nameCtl = TextEditingController();
//     final passCtl = TextEditingController();
//     await showDialog(
//       context: context,
//       builder: (ctx) {
//         return AlertDialog(
//           title: const Text('ลงทะเบียน'),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nameCtl,
//                   textInputAction: TextInputAction.next,
//                   decoration: const InputDecoration(labelText: 'ชื่อ (Name)'),
//                 ),
//                 const SizedBox(height: 12),
//                 TextField(
//                   controller: emailCtl,
//                   keyboardType: TextInputType.emailAddress,
//                   textInputAction: TextInputAction.next,
//                   decoration: const InputDecoration(labelText: 'Email'),
//                 ),
//                 const SizedBox(height: 12),
//                 TextField(
//                   controller: passCtl,
//                   obscureText: true,
//                   decoration: const InputDecoration(
//                     labelText: 'รหัสผ่าน (อย่างน้อย 6 ตัว)',
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(ctx).pop(),
//               child: const Text('ยกเลิก'),
//             ),
//             TextButton(
//               onPressed: _registering
//                   ? null
//                   : () async {
//                       final name = nameCtl.text.trim();
//                       final email = emailCtl.text.trim();
//                       final password = passCtl.text;
//                       if (name.isEmpty) {
//                         _showTopSnack(
//                           'กรุณากรอกชื่อ',
//                           backgroundColor: Colors.red.shade700,
//                         );
//                         return;
//                       }
//                       if (!email.contains('@')) {
//                         _showTopSnack(
//                           'กรุณากรอกอีเมลให้ถูกต้อง',
//                           backgroundColor: Colors.red.shade700,
//                         );
//                         return;
//                       }
//                       if (password.length < 6) {
//                         _showTopSnack(
//                           'รหัสผ่านต้องมีอย่างน้อย 6 ตัว',
//                           backgroundColor: Colors.red.shade700,
//                         );
//                         return;
//                       }
//                       Navigator.of(ctx).pop();
//                       await _sendRegisterRequest(name, email, password);
//                     },
//               child: const Text('ยืนยัน'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _sendRegisterRequest(
//     String name,
//     String email,
//     String password,
//   ) async {
//     if (_registering) return;
//     _registering = true;
//     _showLoading('กำลังลงทะเบียน...');
//     try {
//       final uri = Uri.parse('https://mccc-api.onrender.com/register');
//       final res = await http.post(
//         uri,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'name': name, 'email': email, 'password': password}),
//       );
//       if (!mounted) return;
//       _hideLoading();

//       final bodyLower = res.body.toLowerCase();
//       final isDuplicate =
//           res.statusCode == 409 ||
//           bodyLower.contains('exist') ||
//           bodyLower.contains('duplicate') ||
//           bodyLower.contains('already');

//       if (isDuplicate) {
//         await showDialog(
//           context: context,
//           builder: (ctx) => AlertDialog(
//             title: const Text('อีเมลมีอยู่แล้ว'),
//             content: const Text('อีเมลนี้ถูกใช้งานแล้ว กรุณาใช้อีเมลอื่น'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.of(ctx).pop(),
//                 child: const Text('ตกลง'),
//               ),
//             ],
//           ),
//         );
//       } else if (res.statusCode == 200 || res.statusCode == 201) {
//         _showTopSnack(
//           'ลงทะเบียนสำเร็จ คุณจะได้รับอีเมลยืนยันอีกครั้ง',
//           backgroundColor: Colors.green.shade700,
//         );
//         // Clear login form fields after successful registration (optional)
//         _emailController.clear();
//         _passwordController.clear();
//       } else {
//         final msg = res.body.isNotEmpty ? res.body : 'ลงทะเบียนไม่สำเร็จ';
//         _showTopSnack(
//           '$msg (${res.statusCode})',
//           backgroundColor: Colors.red.shade700,
//         );
//       }
//     } catch (_) {
//       if (!mounted) return;
//       _hideLoading();
//       _showTopSnack(
//         'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้',
//         backgroundColor: Colors.red.shade700,
//       );
//     } finally {
//       _registering = false;
//     }
//   }

//   Future<void> _performLogin() async {
//     if (_loggingIn) return;
//     if (!(_formKey.currentState?.validate() ?? false)) return;
//     _loggingIn = true;
//     _showLoading('กำลังเข้าสู่ระบบ...');
//     try {
//       final uri = Uri.parse('https://mccc-api.onrender.com/login');
//       final res = await http
//           .post(
//             uri,
//             headers: {'Content-Type': 'application/json'},
//             body: jsonEncode({
//               'email': _emailController.text.trim(),
//               'password': _passwordController.text,
//             }),
//           )
//           .timeout(const Duration(seconds: 15));
//       if (!mounted) return;
//       _hideLoading();
//       print('LOGIN status=${res.statusCode} body=${res.body}'); // debug

//       if (res.statusCode == 200 || res.statusCode == 201) {
//         Map<String, dynamic> data = {};
//         try {
//           data = jsonDecode(res.body);
//         } catch (e) {
//           print('LOGIN json decode error: $e');
//         }
//         final token =
//             (data['token'] ??
//                     data['accessToken'] ??
//                     data['jwt'] ??
//                     (data['data'] is Map ? data['data']['token'] : null) ??
//                     '')
//                 as String;
//         final name =
//             (data['name'] ??
//                     (data['user'] is Map ? data['user']['name'] : null) ??
//                     '')
//                 as String;
//         if (token.isEmpty) {
//           _showTopSnack(
//             'ไม่พบ token ในการตอบกลับ',
//             backgroundColor: Colors.red.shade700,
//           );
//         } else {
//           final prefs = await SharedPreferences.getInstance();
//           await prefs.setBool('logged_in', true);
//           await prefs.setString('auth_token', token);
//           await prefs.setString('user_name', name);
//           Navigator.of(context).pushAndRemoveUntil(
//             MaterialPageRoute(builder: (context) => const MenuPage()),
//             (route) => false,
//           );
//         }
//       } else {
//         String serverMsg = '';
//         try {
//           final j = jsonDecode(res.body);
//           serverMsg = (j['message'] ?? j['error'] ?? '').toString();
//         } catch (_) {
//           serverMsg = res.body;
//         }
//         if (serverMsg.trim().isEmpty) serverMsg = 'เข้าสู่ระบบไม่สำเร็จ';
//         final snippet = serverMsg.length > 160
//             ? serverMsg.substring(0, 160) + '...'
//             : serverMsg;
//         _showTopSnack(
//           '$snippet (HTTP ${res.statusCode})',
//           backgroundColor: Colors.red.shade700,
//         );
//       }
//     } on TimeoutException {
//       if (!mounted) return;
//       _hideLoading();
//       _showTopSnack(
//         'หมดเวลาเชื่อมต่อเซิร์ฟเวอร์',
//         backgroundColor: Colors.red.shade700,
//       );
//     } catch (e) {
//       if (!mounted) return;
//       _hideLoading();
//       print('LOGIN error: $e');
//       _showTopSnack(
//         'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้',
//         backgroundColor: Colors.red.shade700,
//       );
//     } finally {
//       _loggingIn = false;
//     }
//   }

//   void _submit() {
//     _performLogin(); // <-- replaced old local login shortcut
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: LayoutBuilder(
//           builder: (context, constraints) {
//             return Column(
//               children: [
//                 // Top image flush to top
//                 SizedBox(
//                   width: double.infinity,
//                   height: 180,
//                   child: Stack(
//                     children: [
//                       Image.asset(
//                         'assets/top_login.png',
//                         width: double.infinity,
//                         height: 180,
//                         fit: BoxFit.fitWidth,
//                         alignment: Alignment.bottomCenter,
//                       ),
//                       Positioned(
//                         top: 0,
//                         right: 0,
//                         child: Padding(
//                           padding: const EdgeInsets.only(top: 12, right: 12),
//                           child: Image.asset(
//                             'assets/mccc.png',
//                             width: 90, // ปรับขนาดตามต้องการ
//                             height: 90,
//                             alignment: Alignment.topRight,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Form (scrollable)
//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: const EdgeInsets.symmetric(horizontal: 24.0),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         children: [
//                           const SizedBox(height: 12),
//                           // ข้อความ Welcome Back!
//                           const Text(
//                             'Welcome Back!',
//                             style: TextStyle(
//                               fontSize: 22,
//                               fontWeight: FontWeight.bold,
//                               color: Color.fromARGB(255, 0, 0, 0),
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                           const SizedBox(height: 10), // Space below top image
//                           TextFormField(
//                             controller: _emailController,
//                             keyboardType: TextInputType.emailAddress,
//                             decoration: const InputDecoration(
//                               labelText: 'Email',
//                               prefixIcon: Icon(Icons.email),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.trim().isEmpty) {
//                                 return 'Please enter your email';
//                               }
//                               if (!value.contains('@')) {
//                                 return 'Enter a valid email';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 16),
//                           TextFormField(
//                             controller: _passwordController,
//                             obscureText: !_showPassword,
//                             decoration: InputDecoration(
//                               labelText: 'Password',
//                               prefixIcon: const Icon(Icons.lock),
//                               suffixIcon: IconButton(
//                                 icon: Icon(
//                                   _showPassword
//                                       ? Icons.visibility
//                                       : Icons.visibility_off,
//                                   color: Colors.grey,
//                                 ),
//                                 onPressed: () {
//                                   setState(() {
//                                     _showPassword = !_showPassword;
//                                   });
//                                 },
//                               ),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your password';
//                               }
//                               if (value.length < 6) {
//                                 return 'Password must be at least 6 characters';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 15),
//                           Align(
//                             alignment: Alignment.center,
//                             child: TextButton(
//                               onPressed: _showForgotPasswordDialog,
//                               child: const Text(
//                                 'Forgot Password?',
//                                 style: TextStyle(
//                                   color: Colors.grey, // สีเทา
//                                 ),
//                               ),
//                             ),
//                           ),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: Divider(
//                                   thickness: 1,
//                                   color: Colors.grey,
//                                   endIndent: 8,
//                                 ),
//                               ),
//                               const Text(
//                                 'OR',
//                                 style: TextStyle(color: Colors.grey),
//                               ),
//                               Expanded(
//                                 child: Divider(
//                                   thickness: 1,
//                                   color: Colors.grey,
//                                   indent: 8,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 15),
//                           SizedBox(
//                             width: double.infinity,
//                             child: ElevatedButton(
//                               onPressed: _submit,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color.fromARGB(
//                                   255,
//                                   92,
//                                   145,
//                                   80,
//                                 ),
//                                 foregroundColor: Colors.white,
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 16,
//                                 ),
//                               ),
//                               child: const Text('Login'),
//                             ),
//                           ),
//                           const SizedBox(height: 20),
//                           SizedBox(
//                             width: double.infinity,
//                             child: ElevatedButton(
//                               onPressed: _showRegisterDialog,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color.fromARGB(
//                                   255,
//                                   168,
//                                   214,
//                                   156,
//                                 ),
//                                 foregroundColor: const Color.fromARGB(
//                                   255,
//                                   3,
//                                   3,
//                                   3,
//                                 ),
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 16,
//                                 ),
//                               ),
//                               child: const Text('Register New Account'),
//                             ),
//                           ),
//                           const SizedBox(
//                             height: 32,
//                           ), // Space before bottom image
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 // Bottom image flush to bottom
//                 Align(
//                   alignment: Alignment.bottomCenter,
//                   child: SizedBox(
//                     width: double.infinity,
//                     height: 100,
//                     child: Image.asset(
//                       'assets/bottom_login.png',
//                       fit: BoxFit.fitWidth, // <-- ขยายซ้ายขวาเท่านั้น
//                       alignment: Alignment.topCenter,
//                     ),
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// class ScanQrPage extends StatefulWidget {
//   const ScanQrPage({super.key});
//   @override
//   State<ScanQrPage> createState() => _ScanQrPageState();
// }

// class _ScanQrPageState extends State<ScanQrPage> {
//   final MobileScannerController _controller = MobileScannerController(
//     formats: [BarcodeFormat.qrCode],
//     detectionSpeed: DetectionSpeed.noDuplicates,
//     torchEnabled: false,
//   );

//   String? _lastValue;
//   Uint8List? _lastImageBytes;
//   bool _isNavigating = false; // +++ add flag to prevent multiple navigation

//   @override
//   dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _onDetect(BarcodeCapture capture) async {
//     final code = capture.barcodes.isNotEmpty
//         ? capture.barcodes.first.rawValue
//         : null;
//     if (code == null || _lastValue == code || _isNavigating) return;

//     // +++ Set navigation flag
//     _isNavigating = true;

//     // Try grab the current frame bytes
//     Uint8List? snap;
//     try {
//       snap = capture.image;
//     } catch (_) {
//       // ignore if not available
//     }

//     // Feedback: shutter-like click + haptic
//     SystemSound.play(SystemSoundType.click);
//     HapticFeedback.mediumImpact();

//     setState(() {
//       _lastValue = code;
//       _lastImageBytes = snap;
//     });

//     // +++ Navigate with replacement so back goes to Menu instead of Scan page
//     await Navigator.of(context).pushReplacement(
//       MaterialPageRoute(
//         builder: (context) => NewSamplePage(scannedSampName: code),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(
//         255,
//         226,
//         233,
//         235,
//       ), // เหมือนหน้า sample name
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         toolbarHeight: 80,
//         centerTitle: true,
//         title: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Image.asset(
//               'assets/mccc.png',
//               width: MediaQuery.of(context).size.width / 5,
//               fit: BoxFit.contain,
//             ),
//             const SizedBox(height: 4),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text(
//                   'Scan QR Code',
//                   style: TextStyle(
//                     color: Colors.black,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 22,
//                   ),
//                 ),
//                 const SizedBox(width: 3),
//                 Image.asset(
//                   'assets/leaf.png',
//                   width: 25,
//                   height: 25,
//                   fit: BoxFit.contain,
//                   errorBuilder: (context, error, stackTrace) =>
//                       const Icon(Icons.eco, size: 24, color: Colors.green),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         elevation: 2,
//         actions: [
//           IconButton(
//             tooltip: 'สลับกล้อง',
//             icon: const Icon(
//               Icons.cameraswitch,
//               color: _NewSamplePageState._green,
//             ),
//             onPressed: () => _controller.switchCamera(),
//           ),
//           IconButton(
//             tooltip: 'ไฟฉาย',
//             icon: const Icon(Icons.flash_on, color: _NewSamplePageState._green),
//             onPressed: () => _controller.toggleTorch(),
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           MobileScanner(controller: _controller, onDetect: _onDetect),
//           // Simple guide overlay
//           IgnorePointer(
//             child: Center(
//               child: Container(
//                 width: 240,
//                 height: 240,
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.white70, width: 2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),
//           ),
//           // Result panel
//           if (_lastValue != null)
//             Align(
//               alignment: Alignment.bottomCenter,
//               child: Container(
//                 width: double.infinity,
//                 color: Colors.black54,
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     if (_lastImageBytes != null)
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(8),
//                         child: Image.memory(
//                           _lastImageBytes!,
//                           height: 140,
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     const SizedBox(height: 8),
//                     Text(
//                       _lastValue!,
//                       style: const TextStyle(color: Colors.white),
//                       maxLines: 3,
//                       overflow: TextOverflow.ellipsis,
//                       textAlign: TextAlign.center,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// class MenuPage extends StatefulWidget {
//   const MenuPage({super.key});
//   @override
//   State<MenuPage> createState() => _MenuPageState();
// }

// class _MenuPageState extends State<MenuPage> {
//   void _navigateToPage(BuildContext context, String title) {
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (context) => title == 'New Sample'
//             ? NewSamplePage()
//             : (title == 'Scan QR Code'
//                   ? const ScanQrPage() // +++ open scanner page
//                   : const SampleListScreen()),
//       ),
//     );
//   }

//   Future<void> _logout() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('logged_in', false);
//     await prefs.remove('auth_token');
//     await prefs.remove('user_name'); // <-- clear saved name
//     if (!mounted) return;
//     Navigator.of(context).pushAndRemoveUntil(
//       MaterialPageRoute(builder: (_) => const LoginPage()),
//       (route) => false,
//     );
//   }

//   Widget _buildMenuItem({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: 80.0,
//             height: 80.0,
//             decoration: BoxDecoration(
//               color: Color(0xFF58904B),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, size: 40.0, color: Colors.white),
//           ),
//           const SizedBox(height: 12.0),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 16.0,
//               color: Colors.black87,
//               fontWeight: FontWeight.bold,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async => false, // block back
//       child: Scaffold(
//         appBar: PreferredSize(
//           preferredSize: const Size.fromHeight(80),
//           child: Image.asset(
//             'assets/top_menu.png',
//             width: double.infinity,
//             height: 80,
//             fit: BoxFit.cover,
//           ),
//         ),
//         backgroundColor: const Color.fromARGB(255, 255, 255, 255),
//         body: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.only(top: 20, bottom: 3),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Image.asset(
//                     'assets/mccc.png',
//                     width: 120,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) =>
//                         const Icon(Icons.eco, size: 24, color: Colors.green),
//                   ),
//                   const SizedBox(width: 0),
//                   Image.asset(
//                     'assets/leaf.png',
//                     height: 30,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) =>
//                         const Icon(Icons.eco, size: 24, color: Colors.green),
//                   ),
//                 ],
//               ),
//             ),
//             const Text(
//               'Main Menu',
//               style: TextStyle(
//                 fontSize: 30,
//                 fontWeight: FontWeight.bold,
//                 color: Color.fromARGB(255, 47, 46, 46),
//               ),
//             ),
//             Expanded(
//               child: GridView.count(
//                 crossAxisCount: 2,
//                 mainAxisSpacing: 24.0,
//                 crossAxisSpacing: 24.0,
//                 children: [
//                   _buildMenuItem(
//                     icon: Icons.add_box,
//                     label: 'New Sample',
//                     onTap: () => _navigateToPage(context, 'New Sample'),
//                   ),
//                   _buildMenuItem(
//                     icon: Icons.list_alt,
//                     label: 'Sample List',
//                     onTap: () => _navigateToPage(context, 'Sample List'),
//                   ),
//                   _buildMenuItem(
//                     icon: Icons.qr_code_scanner,
//                     label: 'Scan QR Code',
//                     onTap: () => _navigateToPage(context, 'Scan QR Code'),
//                   ),
//                   _buildMenuItem(
//                     icon: Icons.logout,
//                     label: 'Logout',
//                     onTap: _logout,
//                   ),
//                 ],
//               ),
//             ),
//             Image.asset(
//               'assets/bottom_menu.png',
//               width: double.infinity,
//               fit: BoxFit.cover,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:example/providers/sample_provider.dart';
import 'package:example/providers/showSample_providers.dart';
import 'package:example/screens/home_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:example/screens/login_page.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SampleProvider()),
        ChangeNotifierProvider(create: (_) => ShowsampleProviders()),
      ],
      child: MyApp(isLoggedIn: token != null && token.isNotEmpty),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MCCC Sample',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: isLoggedIn ? HomePage() : const LoginPage(),
    );
  }
}
