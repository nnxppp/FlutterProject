import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:example/models/lab_sample.dart';

class LabFormWidget extends StatefulWidget {
  final LabSample? initialLab;
  final String sampleName;
  final Function(LabSample)? onSaved;

  const LabFormWidget({
    super.key,
    required this.sampleName,
    this.initialLab,
    this.onSaved,
  });

  @override
  State<LabFormWidget> createState() => _LabFormWidgetState();
}

class _LabFormWidgetState extends State<LabFormWidget> {
  static const baseUrl = 'https://mccc-api.onrender.com';

  // 🌿 Formal University / MCCC Institutional Green Palette
  static const Color kPrimaryGreen = Color(0xFF018051);
  static const Color kDeepGreen = Color(0xFF015E3B);
  static const Color kHeaderTint = Color(0xFFEFF6F2);
  static const Color kCanvasBg = Color(0xFFF4F7F5);
  static const Color kSubtleBg = Color(0xFFFAFDFB);
  static const Color kBorderColor = Color(0xFFD6E2DC);
  static const Color kInputBorder = Color(0xFFC8D7CF);
  static const Color kDividerColor = Color(0xFFE9F0EC);
  static const Color kTextPrimary = Color(0xFF142A22);
  static const Color kTextSecondary = Color(0xFF4E665D);
  static const Color kTextMuted = Color(0xFF7B9088);

  static const List<String> _texturePresets = [
    'Loam',
    'Clay Loam',
    'Sandy Loam',
    'Clay',
    'Silt Loam',
    'Sand',
  ];

  // ───────── Controllers ─────────
  final pHCtrl = TextEditingController();
  final orgCCtrl = TextEditingController();
  final nCtrl = TextEditingController();
  final pCtrl = TextEditingController();
  final kCtrl = TextEditingController();
  final textureCtrl = TextEditingController();

  final List<Map<String, TextEditingController>> microbeCtrls = [];

  bool get isEdit => widget.initialLab != null;
  bool _isSaving = false;

  // ───────── Init ─────────
  @override
  void initState() {
    super.initState();
    pHCtrl.addListener(() {
      if (mounted) setState(() {});
    });
    textureCtrl.addListener(() {
      if (mounted) setState(() {});
    });
    if (isEdit) {
      _loadInitialData(widget.initialLab!);
    } else {
      _addMicrobe();
    }
  }

  void _loadInitialData(LabSample lab) {
    pHCtrl.text = lab.pH?.toString() ?? "";
    orgCCtrl.text = lab.organicCarbon?.toString() ?? "";
    nCtrl.text = lab.nitrogen?.toString() ?? "";
    pCtrl.text = lab.phosphorus?.toString() ?? "";
    kCtrl.text = lab.potassium?.toString() ?? "";
    textureCtrl.text = lab.texture;

    microbeCtrls.clear();
    if (lab.microbeAnalysis.isNotEmpty) {
      for (final m in lab.microbeAnalysis) {
        microbeCtrls.add({
          "method": TextEditingController(text: m["method"]),
          "results_summary": TextEditingController(text: m["results_summary"]),
          "data_file_url": TextEditingController(text: m["data_file_url"]),
        });
      }
    } else {
      _addMicrobe();
    }
  }

  void _addMicrobe() {
    microbeCtrls.add({
      "method": TextEditingController(),
      "results_summary": TextEditingController(),
      "data_file_url": TextEditingController(),
    });
  }

  void _removeMicrobe(int index) {
    final removed = microbeCtrls.removeAt(index);
    for (final c in removed.values) {
      c.dispose();
    }
  }

  // ───────── Save ─────────
  Future<void> _saveLab() async {
    setState(() => _isSaving = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final body = {
      "lab.ph": double.tryParse(pHCtrl.text),
      "lab.organicCarbon": double.tryParse(orgCCtrl.text),
      "lab.nitrogen": double.tryParse(nCtrl.text),
      "lab.phosphorus": double.tryParse(pCtrl.text),
      "lab.potassium": double.tryParse(kCtrl.text),
      "lab.texture": textureCtrl.text,
      "lab.microbeAnalysis": microbeCtrls
          .map((c) => {
                "method": c["method"]!.text,
                "results_summary": c["results_summary"]!.text,
                "data_file_url": c["data_file_url"]!.text,
              })
          .where((m) => m.values.any((v) => v.trim().isNotEmpty))
          .toList(),
    };

    try {
      final resp = await http.put(
        Uri.parse('$baseUrl/samples/name/${widget.sampleName}'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (resp.statusCode != 200) {
        throw Exception(resp.body);
      }

      final lab = LabSample(
        pH: double.tryParse(pHCtrl.text),
        organicCarbon: double.tryParse(orgCCtrl.text),
        nitrogen: double.tryParse(nCtrl.text),
        phosphorus: double.tryParse(pCtrl.text),
        potassium: double.tryParse(kCtrl.text),
        texture: textureCtrl.text,
        microbeAnalysis: microbeCtrls
            .where((c) =>
                c["method"]!.text.isNotEmpty ||
                c["results_summary"]!.text.isNotEmpty ||
                c["data_file_url"]!.text.isNotEmpty)
            .map((c) => {
                  "method": c["method"]!.text,
                  "results_summary": c["results_summary"]!.text,
                  "data_file_url": c["data_file_url"]!.text,
                })
            .toList(),
      );

      if (mounted) {
        if (widget.onSaved != null) {
          widget.onSaved!(lab);
        } else {
          Navigator.pop(context, lab);
        }
      }
    } catch (e) {
      if (mounted) {
        _error("บันทึกไม่สำเร็จ: $e");
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFB71C1C),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  ({String label, Color bg, Color border, Color fg})? _livePhStatus() {
    final val = double.tryParse(pHCtrl.text.trim());
    if (val == null) return null;
    if (val < 0 || val > 14) {
      return (
        label: "ค่า pH ควรอยู่ระหว่าง 0–14",
        bg: const Color(0xFFFDF2F2),
        border: const Color(0xFFEBC2C2),
        fg: const Color(0xFFB71C1C),
      );
    }
    if (val < 6.5) {
      return (
        label: "ดินเป็นกรด (Acidic)",
        bg: const Color(0xFFFAF6EC),
        border: const Color(0xFFE6D6AF),
        fg: const Color(0xFF7D5A10),
      );
    }
    if (val <= 7.5) {
      return (
        label: "ดินเป็นกลาง (Neutral)",
        bg: const Color(0xFFE8F6EE),
        border: const Color(0xFFB7DFC8),
        fg: kDeepGreen,
      );
    }
    return (
      label: "ดินเป็นด่าง (Alkaline)",
      bg: const Color(0xFFEBF5F7),
      border: const Color(0xFFBEDCE3),
      fg: const Color(0xFF135C6B),
    );
  }

  // ───────── UI ─────────
  @override
  Widget build(BuildContext context) {
    final phStatus = _livePhStatus();

    return Scaffold(
      backgroundColor: kCanvasBg,
      appBar: AppBar(
        automaticallyImplyLeading: true,
        elevation: 0,
        backgroundColor: kPrimaryGreen,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEdit
                  ? "แก้ไขข้อมูลผลวิเคราะห์ห้องปฏิบัติการ"
                  : "บันทึกข้อมูลผลวิเคราะห์ห้องปฏิบัติการ",
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              "รหัสตัวอย่าง: ${widget.sampleName}",
              style: const TextStyle(
                fontSize: 11.5,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Formal Document Form Header ──
                _buildFormHeader(),
                const SizedBox(height: 16),

                // ══════════════════════════════════════════════════
                // SECTION 1: SOIL CHEMICAL PROPERTIES
                // ══════════════════════════════════════════════════
                _formalSectionCard(
                  icon: Icons.science_outlined,
                  title: "ส่วนที่ 1: คุณสมบัติทางเคมีของดิน",
                  subtitle: "Soil Chemical Properties Analysis",
                  trailing: phStatus != null
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: phStatus.bg,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: phStatus.border),
                          ),
                          child: Text(
                            "pH: ${phStatus.label}",
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: phStatus.fg,
                            ),
                          ),
                        )
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final bool isWide = constraints.maxWidth >= 600;
                          final fields = [
                            _formalNumField(
                              label: "ค่าความเป็นกรด-ด่าง (Soil pH)",
                              hint: "ระบุค่าตัวเลข เช่น 6.8",
                              unit: "0–14",
                              controller: pHCtrl,
                            ),
                            _formalNumField(
                              label: "อินทรีย์คาร์บอน (Organic Carbon)",
                              hint: "ระบุค่าตัวเลข เช่น 1.85",
                              unit: "%",
                              controller: orgCCtrl,
                            ),
                            _formalNumField(
                              label: "ไนโตรเจนทั้งหมด (Nitrogen)",
                              hint: "ระบุค่าตัวเลข เช่น 0.14",
                              unit: "%",
                              controller: nCtrl,
                            ),
                            _formalNumField(
                              label: "ฟอสฟอรัสที่เป็นประโยชน์ (Phosphorus)",
                              hint: "ระบุค่าตัวเลข เช่น 24.5",
                              unit: "mg/kg",
                              controller: pCtrl,
                            ),
                            _formalNumField(
                              label: "โพแทสเซียมที่แลกเปลี่ยนได้ (Potassium)",
                              hint: "ระบุค่าตัวเลข เช่น 115.0",
                              unit: "mg/kg",
                              controller: kCtrl,
                            ),
                            _formalTextField(
                              label: "ลักษณะเนื้อดิน (Soil Texture)",
                              hint: "เช่น Clay Loam หรือเลือกจากตัวเลือกด้านล่าง",
                              controller: textureCtrl,
                            ),
                          ];

                          if (!isWide) {
                            return Column(
                              children: fields
                                  .map(
                                    (f) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 14),
                                      child: f,
                                    ),
                                  )
                                  .toList(),
                            );
                          }

                          final double itemWidth =
                              (constraints.maxWidth - 18) / 2;
                          return Wrap(
                            spacing: 18,
                            runSpacing: 14,
                            children: fields
                                .map((f) => SizedBox(width: itemWidth, child: f))
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      // Subtle formal texture presets bar
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: kSubtleBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: kDividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "ตัวเลือกมาตรฐานลักษณะเนื้อดิน (Standard Soil Texture):",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: kTextSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _texturePresets.map((preset) {
                                final bool selected = textureCtrl.text
                                        .trim()
                                        .toLowerCase() ==
                                    preset.toLowerCase();
                                return InkWell(
                                  borderRadius: BorderRadius.circular(6),
                                  onTap: () {
                                    setState(() => textureCtrl.text = preset);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? kPrimaryGreen
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: selected
                                            ? kPrimaryGreen
                                            : kBorderColor,
                                      ),
                                    ),
                                    child: Text(
                                      preset,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? Colors.white
                                            : kTextPrimary,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ══════════════════════════════════════════════════
                // SECTION 2: MICROBIAL ANALYSIS
                // ══════════════════════════════════════════════════
                _formalSectionCard(
                  icon: Icons.biotech_outlined,
                  title: "ส่วนที่ 2: ผลการวิเคราะห์จุลินทรีย์",
                  subtitle: "Microbial Analysis & Reference Data",
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: kBorderColor),
                    ),
                    child: Text(
                      "จำนวน ${microbeCtrls.length} รายการ",
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: kDeepGreen,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      ...List.generate(
                        microbeCtrls.length,
                        (i) => _microbeForm(i, microbeCtrls[i]),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => setState(_addMicrobe),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text(
                            "เพิ่มรายการวิเคราะห์จุลินทรีย์",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kDeepGreen,
                            backgroundColor: kSubtleBg,
                            side: const BorderSide(color: kPrimaryGreen),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ══════════════════════════════════════════════════
                // FORMAL ACTION FOOTER
                // ══════════════════════════════════════════════════
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: kBorderColor),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cancelBtn = OutlinedButton(
                        onPressed:
                            _isSaving ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kTextSecondary,
                          side: const BorderSide(color: kBorderColor),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          "ยกเลิก",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );

                      final saveBtn = ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveLab,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined, size: 19),
                        label: Text(
                          _isSaving
                              ? "กำลังบันทึกข้อมูล..."
                              : (isEdit
                                  ? "บันทึกการแก้ไขข้อมูล"
                                  : "บันทึกข้อมูลผลวิเคราะห์"),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );

                      if (constraints.maxWidth >= 500) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            cancelBtn,
                            const SizedBox(width: 12),
                            saveBtn,
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          saveBtn,
                          const SizedBox(height: 10),
                          cancelBtn,
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ───────── Sub-widgets ─────────

  Widget _buildFormHeader() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3.5, color: kPrimaryGreen),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kHeaderTint,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: kBorderColor),
                    ),
                    child: Icon(
                      isEdit ? Icons.edit_document : Icons.assignment_outlined,
                      color: kPrimaryGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit
                              ? "แบบฟอร์มแก้ไขผลวิเคราะห์ห้องปฏิบัติการ"
                              : "แบบฟอร์มบันทึกผลวิเคราะห์ห้องปฏิบัติการ",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "รหัสตัวอย่างอ้างอิง: ${widget.sampleName} • กรุณาระบุข้อมูลตามผลการทดสอบทางห้องปฏิบัติการที่ตรวจสอบแล้ว",
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: kTextSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formalSectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              decoration: const BoxDecoration(
                color: kHeaderTint,
                border: Border(
                  bottom: BorderSide(color: kBorderColor),
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: kPrimaryGreen),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: kDeepGreen,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: kTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing,
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  Widget _formalNumField({
    required String label,
    required String hint,
    required String unit,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(
            color: kTextPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: _inputDecoration(hint: hint, unit: unit),
        ),
      ],
    );
  }

  Widget _formalTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          minLines: minLines,
          maxLines: maxLines,
          style: const TextStyle(
            color: kTextPrimary,
            fontSize: 14,
          ),
          decoration: _inputDecoration(hint: hint),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    String? unit,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: kTextMuted,
        fontSize: 13,
        fontWeight: FontWeight.normal,
      ),
      suffixIcon: unit != null
          ? Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
            )
          : null,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kInputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kInputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kPrimaryGreen, width: 1.6),
      ),
    );
  }

  Widget _microbeForm(
    int index,
    Map<String, TextEditingController> m,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: kSubtleBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F7F4),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(7),
                topRight: Radius.circular(7),
              ),
              border: Border(
                bottom: BorderSide(color: kDividerColor),
              ),
            ),
            child: Row(
              children: [
                Text(
                  "รายการที่ ${index + 1}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: kDeepGreen,
                  ),
                ),
                const Spacer(),
                if (microbeCtrls.length > 1)
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _removeMicrobe(index));
                    },
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFB71C1C),
                      size: 16,
                    ),
                    label: const Text(
                      "ลบรายการ",
                      style: TextStyle(
                        color: Color(0xFFB71C1C),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide = constraints.maxWidth >= 560;
                final methodField = _formalTextField(
                  label: "วิธีการวิเคราะห์ (Method)",
                  hint: "เช่น 16S rRNA Sequencing, Plate Count",
                  controller: m["method"]!,
                );
                final urlField = _formalTextField(
                  label: "ลิงก์ไฟล์ข้อมูลอ้างอิง (Data File URL)",
                  hint: "https://...",
                  controller: m["data_file_url"]!,
                );
                final summaryField = _formalTextField(
                  label: "สรุปผลการวิเคราะห์ (Results Summary)",
                  hint: "ระบุผลการพบเชื้อ ปริมาณ หรือข้อสังเกตจากการทดลอง...",
                  controller: m["results_summary"]!,
                  minLines: 2,
                  maxLines: 4,
                );

                return Column(
                  children: [
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: methodField),
                          const SizedBox(width: 14),
                          Expanded(child: urlField),
                        ],
                      )
                    else ...[
                      methodField,
                      const SizedBox(height: 12),
                      urlField,
                    ],
                    const SizedBox(height: 12),
                    summaryField,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    pHCtrl.dispose();
    orgCCtrl.dispose();
    nCtrl.dispose();
    pCtrl.dispose();
    kCtrl.dispose();
    textureCtrl.dispose();
    for (final m in microbeCtrls) {
      for (final c in m.values) {
        c.dispose();
      }
    }
    super.dispose();
  }
}
