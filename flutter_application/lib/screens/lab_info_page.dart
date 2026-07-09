
import 'package:example/models/labSample.dart';
import 'package:example/screens/labShow.dart';
import 'package:example/screens/labForm.dart';
import 'package:flutter/material.dart';

class LabDetailPage extends StatefulWidget {
  final LabSample lab;

  const LabDetailPage({super.key, required this.lab});

  @override
  State<LabDetailPage> createState() => _LabDetailPageState();
}

class _LabDetailPageState extends State<LabDetailPage> {
  late LabSample _lab;

  @override
  void initState() {
    super.initState();
    _lab = widget.lab;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lab Detail")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LabInfoDisplay(
          lab: _lab,

          /// â­ à¸•à¸£à¸‡à¸™à¸µà¹‰à¸„à¸·à¸­à¸à¸²à¸£à¹€à¸Šà¸·à¹ˆà¸­à¸¡à¸›à¸¸à¹ˆà¸¡ Edit
          onEdit: () async {
            final updatedLab = await Navigator.push<LabSample>(
              context,
              MaterialPageRoute(
                builder: (_) => LabFormWidget(
                  initialLab: _lab, sampleName: '', // à¸ªà¹ˆà¸‡à¸‚à¹‰à¸­à¸¡à¸¹à¸¥à¹€à¸”à¸´à¸¡à¹„à¸›à¹à¸à¹‰
                ),
              ),
            );

            /// à¸–à¹‰à¸²à¸à¸” save à¸à¸¥à¸±à¸šà¸¡à¸²
            if (updatedLab != null) {
              setState(() {
                _lab = updatedLab;
              });
            }
          },
        ),
      ),
    );
  }
}
