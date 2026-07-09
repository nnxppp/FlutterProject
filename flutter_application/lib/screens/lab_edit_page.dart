import 'package:flutter/material.dart';

class LabEditPage extends StatefulWidget {
  // 1. à¸›à¸£à¸°à¸à¸²à¸¨à¸•à¸±à¸§à¹à¸›à¸£à¸—à¸µà¹ˆà¸ˆà¸°à¸£à¸±à¸š (à¹€à¸Šà¹ˆà¸™ Map à¸«à¸£à¸·à¸­ Model)
  final Map<String, dynamic> sample; 

  // 2. à¸£à¸±à¸šà¸„à¹ˆà¸²à¸œà¹ˆà¸²à¸™ Constructor
  const LabEditPage({super.key, required this.sample});

  @override
  State<LabEditPage> createState() => _LabEditPageState();
}

class _LabEditPageState extends State<LabEditPage> {
  // à¸•à¸±à¸§à¸„à¸§à¸šà¸„à¸¸à¸¡ TextField (à¸–à¹‰à¸²à¸•à¹‰à¸­à¸‡à¹à¸à¹‰à¹„à¸‚à¸‚à¹‰à¸­à¸¡à¸¹à¸¥)
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    // 3. à¸”à¸¶à¸‡à¸‚à¹‰à¸­à¸¡à¸¹à¸¥à¸¡à¸²à¹ƒà¸Šà¹‰ à¹‚à¸”à¸¢à¹ƒà¸Šà¹‰à¸„à¸³à¸ªà¸±à¹ˆà¸‡ widget.sample['à¸„à¸µà¸¢à¹Œ']
    // à¹€à¸Šà¹ˆà¸™ à¸”à¸¶à¸‡à¸Šà¸·à¹ˆà¸­à¸•à¸±à¸§à¸­à¸¢à¹ˆà¸²à¸‡à¸¡à¸²à¹ƒà¸ªà¹ˆà¹ƒà¸™ TextField
    String initialName = widget.sample['samp_name'] ?? ''; 
    _nameController = TextEditingController(text: initialName);
    
    // à¸¥à¸­à¸‡à¸›à¸£à¸´à¹‰à¸™à¸”à¸¹à¸„à¹ˆà¸²à¸—à¸µà¹ˆà¸£à¸±à¸šà¸¡à¸²
    print("à¸£à¸±à¸šà¸‚à¹‰à¸­à¸¡à¸¹à¸¥à¸¡à¸²à¹à¸¥à¹‰à¸§: ${widget.sample}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("à¹à¸à¹‰à¹„à¸‚à¸‚à¹‰à¸­à¸¡à¸¹à¸¥")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // à¹à¸ªà¸”à¸‡à¸‚à¹‰à¸­à¸¡à¸¹à¸¥à¸—à¸µà¹ˆà¸£à¸±à¸šà¸¡à¸²
            Text("ID: ${widget.sample['_id']}"), 
            
            const SizedBox(height: 20),
            
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Sample Name'),
            ),
            
            // ... à¸ªà¹ˆà¸§à¸™à¸­à¸·à¹ˆà¸™à¹† à¸‚à¸­à¸‡à¸«à¸™à¹‰à¸²
          ],
        ),
      ),
    );
  }
}
