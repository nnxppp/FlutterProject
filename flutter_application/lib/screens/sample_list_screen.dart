// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// // --- 1. ปรับปรุง Model ให้ยืดหยุ่นขึ้น ---
// class Sample {
//   final String id;
//   final String sampName;
//   final String sampTitle;
//   final DateTime? collectionDate; // ยอมให้เป็น Null ได้เผื่อ parse ไม่ผ่าน
//   final String collectedBy;
//   final String collectedByName;
//   final String? pictureUrl;

//   Sample({
//     required this.id,
//     required this.sampName,
//     required this.sampTitle,
//     this.collectionDate,
//     required this.collectedBy,
//     required this.collectedByName,
//     this.pictureUrl,
//   });

//   factory Sample.fromJson(Map<String, dynamic> json) {
//     // จัดการ collected_by (รองรับทั้งแบบ Object และ String ID)
//     final collectedByData = json['collected_by'];
//     String cId = '';
//     String cName = 'Unknown';

//     if (collectedByData is Map) {
//       cId = collectedByData['_id']?.toString() ?? '';
//       cName = collectedByData['name']?.toString() ?? 'Unknown';
//     } else if (collectedByData is String) {
//       cId = collectedByData;
//       cName = 'ID: ${collectedByData.substring(0, 6)}...'; // แสดง ID บางส่วนถ้าไม่มีชื่อ
//     }

//     // จัดการ sample_info
//     final sampleInfo = json['sample_info'] as Map<String, dynamic>? ?? {};
    
//     // จัดการรูปภาพ
//     final List<dynamic>? pictures = sampleInfo['picture'] as List<dynamic>?;
//     final String? firstPictureUrl = (pictures != null && pictures.isNotEmpty)
//         ? pictures.first.toString()
//         : null;

//     // จัดการวันที่
//     DateTime? cDate;
//     if (sampleInfo['collection_date'] != null) {
//       try {
//         cDate = DateTime.parse(sampleInfo['collection_date'].toString());
//       } catch (e) {
//         print("Error parsing date: $e");
//       }
//     }

//     return Sample(
//       id: json['_id']?.toString() ?? '',
//       sampName: json['samp_name']?.toString() ?? 'No Name',
//       sampTitle: sampleInfo['samp_title']?.toString() ?? 'N/A',
//       collectionDate: cDate, 
//       collectedBy: cId,
//       collectedByName: cName,
//       pictureUrl: firstPictureUrl,
//     );
//   }
// }

// // --- Screen ---
// class SampleListScreen extends StatefulWidget {
//   const SampleListScreen({Key? key}) : super(key: key);

//   @override
//   State<SampleListScreen> createState() => _SampleListScreenState();
// }

// class _SampleListScreenState extends State<SampleListScreen> {
//   List<Sample> _samples = [];
//   List<Map<String, String>> _collectors = [];
//   bool _isLoading = false;
//   String? _errorMessage;
  
//   // --- 2. แก้ไข: เริ่มต้นวันที่ให้เป็น Null (ไม่กรอง) ---
//   DateTime? _selectedStartDate; 
//   DateTime? _selectedEndDate;
  
//   String? _selectedCollectorId = '';

//   static const _gray = Color.fromARGB(255, 226, 233, 235);
//   static const _green = Color.fromARGB(255, 88, 144, 75);

//   InputDecoration _fieldDecoration(String label, {IconData? icon}) =>
//       InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.normal),
//         prefixIcon: icon != null ? Icon(icon, color: Colors.black54) : null,
//         border: InputBorder.none,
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
//   void initState() {
//     super.initState();
//     // หมายเหตุ: ไม่ต้อง set today ที่นี่ เพื่อให้โหลดข้อมูลทั้งหมดก่อน
//     fetchCollectorsAndSetDefault();
//   }

//   Future<void> fetchCollectorsAndSetDefault() async {
//     // (ส่วนนี้เหมือนเดิม ย่อไว้นะครับ เพื่อความกระชับ)
//     // ... โค้ดดึง Collector เหมือนเดิม ...
//     // แต่ตอนจบ ให้เรียก fetchSamples()
//     fetchSamples(); 
//   }

//   Future<void> fetchSamples() async {
//     if (!mounted) return;
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString('auth_token');
      
//       if (token == null) {
//         setState(() { _errorMessage = 'Token not found'; _isLoading = false; });
//         return;
//       }

//       // สร้าง Query Params
//       final Map<String, String> queryParams = {};
      
//       // ใส่ Filter เฉพาะเมื่อมีค่าเท่านั้น
//       if (_selectedStartDate != null) {
//         queryParams['startDate'] = DateFormat('yyyy-MM-dd').format(_selectedStartDate!);
//       }
//       if (_selectedEndDate != null) {
//         queryParams['endDate'] = DateFormat('yyyy-MM-dd').format(_selectedEndDate!);
//       }
//       if (_selectedCollectorId != null && _selectedCollectorId!.isNotEmpty) {
//         queryParams['collectorId'] = _selectedCollectorId!;
//       }

//       final uri = Uri.parse('https://mccc-api.onrender.com/samples')
//           .replace(queryParameters: queryParams);

//       print("Fetching Samples from: $uri"); // Debug: ดู URL ที่ยิงไป

//       final response = await http.get(
//         uri,
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );

//       print("Response Status: ${response.statusCode}"); // Debug Status
//       print("Response Body: ${response.body}");         // Debug Body (สำคัญมาก ดูว่ามีข้อมูลมาไหม)

//       if (response.statusCode == 200) {
//         final List<dynamic> sampleData = json.decode(response.body);
//         setState(() {
//           _samples = sampleData.map((json) => Sample.fromJson(json)).toList();
//         });
//       } else {
//         setState(() {
//           _errorMessage = 'Failed: ${response.statusCode}';
//         });
//       }
//     } catch (e) {
//       print("Error: $e");
//       setState(() {
//         _errorMessage = 'Error: $e';
//       });
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: _gray,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         toolbarHeight: 80,
//         centerTitle: true,
//         title: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // ใส่ Image หรือ Text ตรงนี้
//             const Text('Sample List', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
//           ],
//         ),
//         elevation: 2,
//       ),
//       body: Column(
//         children: [
//           // --- ส่วน Filter ---
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () async {
//                           DateTime? picked = await showDatePicker(
//                             context: context,
//                             initialDate: _selectedStartDate ?? DateTime.now(),
//                             firstDate: DateTime(2000),
//                             lastDate: DateTime(2100),
//                           );
//                           if (picked != null) setState(() => _selectedStartDate = picked);
//                         },
//                         child: AbsorbPointer(
//                           child: TextFormField(
//                             decoration: _fieldDecoration('Start Date', icon: Icons.calendar_today),
//                             controller: TextEditingController(
//                               text: _selectedStartDate == null ? '' : DateFormat('yyyy-MM-dd').format(_selectedStartDate!),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () async {
//                           DateTime? picked = await showDatePicker(
//                             context: context,
//                             initialDate: _selectedEndDate ?? DateTime.now(),
//                             firstDate: DateTime(2000),
//                             lastDate: DateTime(2100),
//                           );
//                           if (picked != null) setState(() => _selectedEndDate = picked);
//                         },
//                         child: AbsorbPointer(
//                           child: TextFormField(
//                             decoration: _fieldDecoration('End Date', icon: Icons.calendar_today),
//                             controller: TextEditingController(
//                               text: _selectedEndDate == null ? '' : DateFormat('yyyy-MM-dd').format(_selectedEndDate!),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 // ปุ่ม Clear Date (เพิ่มให้เพื่อความสะดวก)
//                 if (_selectedStartDate != null || _selectedEndDate != null)
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: TextButton(
//                       onPressed: () {
//                         setState(() {
//                           _selectedStartDate = null;
//                           _selectedEndDate = null;
//                         });
//                         fetchSamples(); // โหลดใหม่แบบไม่กรองวันที่
//                       },
//                       child: const Text("Clear Dates", style: TextStyle(color: Colors.red)),
//                     ),
//                   ),
                
//                 const SizedBox(height: 10),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     style: _primaryBtnStyle,
//                     onPressed: fetchSamples,
//                     child: const Text('Search Samples'),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // --- ส่วน List View ---
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _errorMessage != null
//                     ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
//                     : _samples.isEmpty
//                         ? const Center(child: Text('ไม่พบข้อมูล (No Samples Found)'))
//                         : ListView.builder(
//                             itemCount: _samples.length,
//                             itemBuilder: (context, index) {
//                               final sample = _samples[index];
//                               return Card(
//                                 margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                                 elevation: 2,
//                                 child: ListTile(
//                                   contentPadding: const EdgeInsets.all(10),
//                                   leading: SizedBox(
//                                     width: 60,
//                                     height: 60,
//                                     child: sample.pictureUrl != null
//                                         ? Image.network(
//                                             sample.pictureUrl!,
//                                             fit: BoxFit.cover,
//                                             errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
//                                           )
//                                         : const Icon(Icons.image, size: 40, color: Colors.grey),
//                                   ),
//                                   title: Text(
//                                     sample.sampName,
//                                     style: const TextStyle(fontWeight: FontWeight.bold),
//                                   ),
//                                   subtitle: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text('Title: ${sample.sampTitle}'),
//                                       Text('Date: ${sample.collectionDate != null ? DateFormat('dd/MM/yyyy').format(sample.collectionDate!) : '-'}'),
//                                       Text('By: ${sample.collectedByName}'),
//                                     ],
//                                   ),
//                                   trailing: const Icon(Icons.chevron_right),
//                                   onTap: () {
//                                     // กดเพื่อดูรายละเอียด
//                                   },
//                                 ),
//                               );
//                             },
//                           ),
//           ),
//         ],
//       ),
//     );
//   }
// }