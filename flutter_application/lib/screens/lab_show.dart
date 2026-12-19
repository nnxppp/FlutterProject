import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:example/models/lab_sample.dart';

class LabInfoDisplay extends StatelessWidget {
  final LabSample lab;
  final VoidCallback onEdit;

  const LabInfoDisplay({
    super.key,
    required this.lab,
    required this.onEdit,
  });

  // 🌿 Formal University / MCCC Institutional Green Palette
  static const Color kPrimaryGreen = Color(0xFF018051);
  static const Color kDeepGreen = Color(0xFF015E3B);
  static const Color kHeaderTint = Color(0xFFEFF6F2);
  static const Color kRowAltTint = Color(0xFFFAFDFB);
  static const Color kBorderColor = Color(0xFFD6E2DC);
  static const Color kDividerColor = Color(0xFFE9F0EC);
  static const Color kTextPrimary = Color(0xFF142A22);
  static const Color kTextSecondary = Color(0xFF4E665D);
  static const Color kTextMuted = Color(0xFF7B9088);

  String _formatDouble(double? value) {
    if (value == null) return "-";
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  ({String label, Color bg, Color border, Color fg})? _phInterpretation(
      double? ph) {
    if (ph == null) return null;
    if (ph < 6.5) {
      return (
        label: "ดินเป็นกรด (Acidic)",
        bg: const Color(0xFFFAF6EC),
        border: const Color(0xFFE6D6AF),
        fg: const Color(0xFF7D5A10),
      );
    }
    if (ph <= 7.5) {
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

  @override
  Widget build(BuildContext context) {
    final int filledSoilCount = [
      lab.pH != null,
      lab.organicCarbon != null,
      lab.nitrogen != null,
      lab.phosphorus != null,
      lab.potassium != null,
      lab.texture.trim().isNotEmpty,
    ].where((e) => e).length;

    final phNote = _phInterpretation(lab.pH);

    final List<({String name, String eng, String value, String unit, Widget? note})>
        soilRows = [
      (
        name: "ความเป็นกรด-ด่างของดิน",
        eng: "Soil pH",
        value: _formatDouble(lab.pH),
        unit: "pH",
        note: phNote != null
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: phNote.bg,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: phNote.border),
                ),
                child: Text(
                  phNote.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: phNote.fg,
                  ),
                ),
              )
            : null,
      ),
      (
        name: "อินทรีย์คาร์บอน",
        eng: "Organic Carbon (OC)",
        value: _formatDouble(lab.organicCarbon),
        unit: "%",
        note: null,
      ),
      (
        name: "ไนโตรเจนทั้งหมด",
        eng: "Nitrogen (N)",
        value: _formatDouble(lab.nitrogen),
        unit: "%",
        note: null,
      ),
      (
        name: "ฟอสฟอรัสที่เป็นประโยชน์",
        eng: "Phosphorus (P)",
        value: _formatDouble(lab.phosphorus),
        unit: "mg/kg",
        note: null,
      ),
      (
        name: "โพแทสเซียมที่แลกเปลี่ยนได้",
        eng: "Potassium (K)",
        value: _formatDouble(lab.potassium),
        unit: "mg/kg",
        note: null,
      ),
      (
        name: "ลักษณะเนื้อดิน",
        eng: "Soil Texture",
        value: lab.texture.trim().isEmpty ? "-" : lab.texture.trim(),
        unit: "-",
        note: null,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ══════════════════════════════════════════════════
        // 1. OFFICIAL LAB RECORD HEADER
        // ══════════════════════════════════════════════════
        Container(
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
                  padding: const EdgeInsets.all(20),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isWide = constraints.maxWidth >= 620;

                      final headerText = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "บันทึกผลการวิเคราะห์ห้องปฏิบัติการ (LABORATORY ANALYSIS RECORD)",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: kPrimaryGreen,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "รายงานผลการวิเคราะห์ทางห้องปฏิบัติการ",
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: kTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _summaryBadge(
                                Icons.science_outlined,
                                "คุณสมบัติเคมีดิน: บันทึกแล้ว $filledSoilCount/6 พารามิเตอร์",
                              ),
                              _summaryBadge(
                                Icons.biotech_outlined,
                                "การวิเคราะห์จุลินทรีย์: ${lab.microbeAnalysis.length} รายการ",
                              ),
                            ],
                          ),
                        ],
                      );

                      final editButton = ElevatedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text(
                          "แก้ไขข้อมูลผลวิเคราะห์",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: headerText),
                            const SizedBox(width: 16),
                            editButton,
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          headerText,
                          const SizedBox(height: 14),
                          editButton,
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ══════════════════════════════════════════════════
        // 2. SOIL CHEMICAL ANALYSIS TABLE
        // ══════════════════════════════════════════════════
        _formalSectionPanel(
          icon: Icons.table_chart_outlined,
          title: "1. ผลการวิเคราะห์คุณสมบัติทางเคมีของดิน",
          subtitle: "Soil Chemical Properties Analysis",
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool showTable = constraints.maxWidth >= 600;

              if (!showTable) {
                return Column(
                  children: List.generate(soilRows.length, (i) {
                    final r = soilRows[i];
                    final bool isEmpty = r.value == "-";
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: i.isOdd ? kRowAltTint : Colors.white,
                        border: i == soilRows.length - 1
                            ? null
                            : const Border(
                                bottom: BorderSide(color: kDividerColor),
                              ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.name,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: kTextPrimary,
                                  ),
                                ),
                                Text(
                                  r.eng,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: kTextSecondary,
                                  ),
                                ),
                                if (r.note != null) ...[
                                  const SizedBox(height: 5),
                                  r.note!,
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                r.value,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isEmpty ? kTextMuted : kDeepGreen,
                                ),
                              ),
                              if (!isEmpty && r.unit != "-")
                                Text(
                                  r.unit,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: kTextSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                );
              }

              // Formal Academic Data Table (Desktop / Tablet)
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF6FAF8),
                      border: Border(
                        bottom: BorderSide(color: kBorderColor),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Text(
                            "พารามิเตอร์ที่วิเคราะห์ (Parameter)",
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: kDeepGreen,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            "ผลการวิเคราะห์ (Result)",
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: kDeepGreen,
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        SizedBox(
                          width: 85,
                          child: Text(
                            "หน่วย (Unit)",
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: kDeepGreen,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            "การแปลผล / หมายเหตุ",
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: kDeepGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...List.generate(soilRows.length, (i) {
                    final r = soilRows[i];
                    final bool isEmpty = r.value == "-";
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: i.isOdd ? kRowAltTint : Colors.white,
                        border: i == soilRows.length - 1
                            ? null
                            : const Border(
                                bottom: BorderSide(color: kDividerColor),
                              ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.name,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: kTextPrimary,
                                  ),
                                ),
                                Text(
                                  r.eng,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: kTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              r.value,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                                color: isEmpty ? kTextMuted : kTextPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 85,
                            child: Text(
                              isEmpty ? "-" : r.unit,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kTextSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: r.note ??
                                  const Text(
                                    "-",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: kTextMuted,
                                    ),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // ══════════════════════════════════════════════════
        // 3. MICROBIAL ANALYSIS SECTION
        // ══════════════════════════════════════════════════
        _formalSectionPanel(
          icon: Icons.biotech_outlined,
          title: "2. ผลการวิเคราะห์จุลินทรีย์",
          subtitle: "Microbial Analysis Results",
          child: lab.microbeAnalysis.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18, vertical: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, size: 17, color: kTextMuted),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          "ยังไม่มีบันทึกผลการวิเคราะห์จุลินทรีย์ สามารถกดปุ่ม 'แก้ไขข้อมูลผลวิเคราะห์' เพื่อเพิ่มเติมข้อมูล",
                          style: TextStyle(
                            fontSize: 13,
                            color: kTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: List.generate(
                      lab.microbeAnalysis.length,
                      (index) => _microbeItem(
                        context,
                        index,
                        lab.microbeAnalysis[index],
                        isLast: index == lab.microbeAnalysis.length - 1,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // ================= SUB-WIDGETS =================

  Widget _summaryBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: kHeaderTint,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kBorderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: kDeepGreen),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: kDeepGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _formalSectionPanel({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                ],
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  Widget _microbeItem(
    BuildContext context,
    int index,
    Map<String, String> microbe, {
    bool isLast = false,
  }) {
    final method = (microbe['method'] ?? "").trim();
    final summary = (microbe['results_summary'] ?? "").trim();
    final url = (microbe['data_file_url'] ?? "").trim();

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF6FAF8),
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
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: kPrimaryGreen,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    "รายการที่ ${index + 1}",
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    method.isNotEmpty ? method : "ไม่ระบุวิธีการวิเคราะห์",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "สรุปผลการวิเคราะห์ (Results Summary)",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kTextSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summary.isNotEmpty ? summary : "-",
                  style: TextStyle(
                    fontSize: 13.5,
                    color: summary.isNotEmpty ? kTextPrimary : kTextMuted,
                    height: 1.5,
                  ),
                ),
                if (url.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: kDividerColor),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.link, size: 15, color: kPrimaryGreen),
                      const SizedBox(width: 6),
                      const Text(
                        "ไฟล์ข้อมูลอ้างอิง:",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: kTextSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: kDeepGreen,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: url));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("คัดลอกลิงก์ไฟล์ข้อมูลแล้ว"),
                              backgroundColor: kPrimaryGreen,
                              behavior: SnackBarBehavior.floating,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: kHeaderTint,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: kBorderColor),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.copy_outlined,
                                  size: 13, color: kDeepGreen),
                              SizedBox(width: 4),
                              Text(
                                "คัดลอกลิงก์",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: kDeepGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
