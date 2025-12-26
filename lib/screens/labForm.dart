import 'package:flutter/material.dart';
import 'package:example/models/labSample.dart';

class LabFormWidget extends StatefulWidget {
  final LabSample? initialLab; // ⭐ edit = มีค่า

  const LabFormWidget({
    super.key,
    this.initialLab,
  });

  @override
  State<LabFormWidget> createState() => _LabFormWidgetState();
}

class _LabFormWidgetState extends State<LabFormWidget> {
  // Soil controllers
  final pHCtrl = TextEditingController();
  final orgCCtrl = TextEditingController();
  final nCtrl = TextEditingController();
  final pCtrl = TextEditingController();
  final kCtrl = TextEditingController();
  final textureCtrl = TextEditingController();

  // Microbe list
  final List<Map<String, TextEditingController>> microbeCtrls = [];

  bool get isEdit => widget.initialLab != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      _loadInitialData(widget.initialLab!);
    } else {
      _addMicrobe();
    }
  }

  /// ---------- preload data ----------
  void _loadInitialData(LabSample lab) {
    pHCtrl.text = lab.pH?.toString() ?? "";
    orgCCtrl.text = lab.organicCarbon?.toString() ?? "";
    nCtrl.text = lab.nitrogen?.toString() ?? "";
    pCtrl.text = lab.phosphorus?.toString() ?? "";
    kCtrl.text = lab.potassium?.toString() ?? "";
    textureCtrl.text = lab.texture;

    if (lab.microbeAnalysis.isNotEmpty) {
      for (final m in lab.microbeAnalysis) {
        microbeCtrls.add({
          "method": TextEditingController(text: m["method"]),
          "results_summary":
              TextEditingController(text: m["results_summary"]),
          "data_file_url":
              TextEditingController(text: m["data_file_url"]),
        });
      }
    } else {
      _addMicrobe();
    }
  }

  void _addMicrobe() {
    setState(() {
      microbeCtrls.add({
        "method": TextEditingController(),
        "results_summary": TextEditingController(),
        "data_file_url": TextEditingController(),
      });
    });
  }

  Widget _numField(String label, TextEditingController c) {
    return TextFormField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: _inputDecoration(label),
    );
  }

  Widget _textField(String label, TextEditingController c) {
    return TextFormField(
      controller: c,
      decoration: _inputDecoration(label),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  /// ---------- SAVE ----------
  void _saveLab() {
    final labResult = {
      "ph": double.tryParse(pHCtrl.text),
      "organicCarbon": double.tryParse(orgCCtrl.text),
      "nitrogen": double.tryParse(nCtrl.text),
      "phosphorus": double.tryParse(pCtrl.text),
      "potassium": double.tryParse(kCtrl.text),
      "texture": textureCtrl.text,
      "microbeAnalysis": microbeCtrls
          .map((c) => {
                "method": c["method"]!.text,
                "results_summary": c["results_summary"]!.text,
                "data_file_url": c["data_file_url"]!.text,
              })
          .where((m) => m.values.any((v) => v.trim().isNotEmpty))
          .toList(),
    };

    Navigator.pop(context, {
      "lab_result": labResult,
    });
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEdit ? "Edit Lab Data" : "Add Lab Data",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.brown,
            ),
          ),
          const SizedBox(height: 16),

          /// Soil Analysis
          _section(
            "Soil Analysis",
            Icons.grass,
            [
              _numField("pH", pHCtrl),
              _numField("Organic Carbon (%)", orgCCtrl),
              _numField("Nitrogen (%)", nCtrl),
              _numField("Phosphorus (mg/kg)", pCtrl),
              _numField("Potassium (mg/kg)", kCtrl),
              _textField("Soil Texture", textureCtrl),
            ],
          ),

          /// Microbial Analysis
          _section(
            "Microbial Analysis",
            Icons.biotech,
            [
              ...microbeCtrls.map((c) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          _textField("Method", c["method"]!),
                          const SizedBox(height: 8),
                          _textField(
                              "Results Summary", c["results_summary"]!),
                          const SizedBox(height: 8),
                          _textField(
                              "Data File URL", c["data_file_url"]!),
                        ],
                      ),
                    ),
                  )),
              TextButton.icon(
                onPressed: _addMicrobe,
                icon: const Icon(Icons.add),
                label: const Text("Add Microbe Analysis"),
              ),
            ],
          ),

          const SizedBox(height: 24),
          Center(
            child: ElevatedButton.icon(
              onPressed: _saveLab,
              icon: const Icon(Icons.save),
              label: Text(isEdit ? "UPDATE LAB DATA" : "SAVE LAB DATA"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.brown),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
