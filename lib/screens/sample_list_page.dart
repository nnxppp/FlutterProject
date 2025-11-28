import 'dart:convert';
import 'package:example/screens/login_page.dart';
import 'package:example/widgets/MyDrawer.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


// --- Model ---
class Sample {
  final String id;
  final String sampName;
  final String sampTitle;
  final String organism;
  final String bioprojectId;
  final DateTime? collectionDate;
  final String collectedByName;
  final String? pictureUrl;

  Sample({
    required this.id,
    required this.sampName,
    required this.sampTitle,
    required this.organism,
    required this.bioprojectId,
    this.collectionDate,
    required this.collectedByName,
    this.pictureUrl,
  });

  factory Sample.fromJson(Map<String, dynamic> json) {
    final sampleInfo = json['sample_info'] as Map<String, dynamic>? ?? {};
    final collector = json['collected_by'];

    String cName = 'Unknown';
    if (collector is Map) {
      cName = collector['name'] ?? 'Unknown';
    } else if (collector is String) {
      cName = 'ID: ${collector.substring(0, 6)}...';
    }

    DateTime? cDate;
    if (sampleInfo['collection_date'] != null) {
      try {
        cDate = DateTime.parse(sampleInfo['collection_date'].toString());
      } catch (_) {}
    }

    String? picUrl;
    if (sampleInfo['picture'] != null && (sampleInfo['picture'] as List).isNotEmpty) {
      picUrl = sampleInfo['picture'][0].toString();
    }

    return Sample(
      id: json['_id'] ?? '',
      sampName: json['samp_name'] ?? '-',
      sampTitle: sampleInfo['samp_title'] ?? '-',
      organism: sampleInfo['organism'] ?? '-',
      bioprojectId: sampleInfo['bioproject_id'] ?? '-',
      collectionDate: cDate,
      collectedByName: cName,
      pictureUrl: picUrl,
    );
  }
}

// --- Page ---
class SampleListPage extends StatefulWidget {
  const SampleListPage({Key? key}) : super(key: key);

  @override
  State<SampleListPage> createState() => _SampleListPageState();
}

class _SampleListPageState extends State<SampleListPage> {
  List<Sample> _samples = [];
  bool _isLoading = false;
  String? _errorMessage;

 String userName = '';
String userEmail = '';

@override
void initState() {
  super.initState();
  _loadUserInfo();
  fetchSamples();
}

Future<void> _loadUserInfo() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    userName = prefs.getString('user_name') ?? 'Unknown';
    userEmail = prefs.getString('user_email') ?? 'Unknown';
  });
}



  Future<void> fetchSamples() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        setState(() {
          _errorMessage = 'Token not found';
          _isLoading = false;
        });
        return;
      }

      final uri = Uri.parse('https://mccc-api.onrender.com/samples');
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _samples = data.map((e) => Sample.fromJson(e)).toList();
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load samples: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacementNamed(context, '/login'); // เปลี่ยนเส้นทางไปหน้า Login
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sample List'),
        centerTitle: true,
      ),
     drawer: MyDrawer(
        userName: userName,
        userEmail: userEmail,
        onHomeTap: () {
          Navigator.of(context).pop(); // ปิด Drawer
        },
        onAddDataTap: () {
          Navigator.of(context).pop();
          // ไปหน้าเพิ่มข้อมูล (ถ้ามี)
        },
        onSettingsTap: () {
          Navigator.of(context).pop();
          // ไปหน้า Settings (ถ้ามี)
        },
        onLogoutTap: () async {
          // 1. ล้างข้อมูล SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();

          // 2. ปิด Drawer
          Navigator.of(context).pop();

          // 3. กลับหน้า Login
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        },
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
              : _samples.isEmpty
                  ? const Center(child: Text('No Samples Found'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: _samples.length,
                      itemBuilder: (context, index) {
                        final sample = _samples[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          child: ListTile(
                            leading: sample.pictureUrl != null
                                ? Image.network(sample.pictureUrl!, width: 50, height: 50, fit: BoxFit.cover)
                                : const Icon(Icons.image, size: 40, color: Colors.grey),
                            title: Text(sample.sampName),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Title: ${sample.sampTitle}'),
                                Text('Organism: ${sample.organism}'),
                                Text('Bioproject: ${sample.bioprojectId}'),
                                Text(
                                  'Date: ${sample.collectionDate != null ? DateFormat('dd/MM/yyyy').format(sample.collectionDate!) : '-'}',
                                ),
                                Text('By: ${sample.collectedByName}'),
                              ],
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: ไปหน้าเพิ่ม Sample
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
