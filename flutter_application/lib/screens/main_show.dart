import 'dart:math' as math;
import 'package:example/models/lab_sample.dart';
import 'package:example/screens/lab_form.dart';
import 'package:example/screens/lab_show.dart';
import 'package:example/screens/report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:example/providers/show_sample_providers.dart';

class MainShowPage extends StatefulWidget {
  final String sampName;

  const MainShowPage({super.key, required this.sampName});

  @override
  State<MainShowPage> createState() => _MainShowPageState();
}

class _MainShowPageState extends State<MainShowPage>
    with SingleTickerProviderStateMixin {
  bool _initialized = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  LabSample? labData;

  final PageController _pageController = PageController(viewportFraction: 1.0);
  int _currentImageIndex = 0;

  // 🌿 Formal University / MCCC Institutional Green Palette
  static const Color kPrimaryGreen = Color(0xFF018051);
  static const Color kDeepGreen = Color(0xFF015E3B);
  static const Color kHeaderTint = Color(0xFFEFF6F2);
  static const Color kCanvasBg = Color(0xFFF4F7F5);
  static const Color kBorderColor = Color(0xFFD6E2DC);
  static const Color kDividerColor = Color(0xFFE9F0EC);
  static const Color kTextPrimary = Color(0xFF142A22);
  static const Color kTextSecondary = Color(0xFF4E665D);
  static const Color kTextMuted = Color(0xFF7B9088);

  static const List<String> _thaiMonths = [
    'ม.ค.',
    'ก.พ.',
    'มี.ค.',
    'เม.ย.',
    'พ.ค.',
    'มิ.ย.',
    'ก.ค.',
    'ส.ค.',
    'ก.ย.',
    'ต.ค.',
    'พ.ย.',
    'ธ.ค.',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final provider = Provider.of<ShowsampleProviders>(context, listen: false);
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await provider.loadSampleDetail(widget.sampName);
        if (mounted && provider.selectedSample?.lab != null) {
          setState(() => labData = provider.selectedSample!.lab);
        }
        _controller.forward();
      });
      _initialized = true;
    }
  }

  // ================= FORMAT HELPERS =================

  String _formatDate(DateTime? dt) {
    if (dt == null) return "-";
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = _thaiMonths[local.month - 1];
    final year = local.year + 543; // พ.ศ. สำหรับรายงานทางการมหาวิทยาลัย
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return "$day $month $year เวลา $hh:$mm น.";
  }

  String _cleanText(String? value) {
    if (value == null) return "-";
    final t = value.trim();
    return t.isEmpty ? "-" : t;
  }

  String _formatNumber(double? value) {
    if (value == null) return "-";
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  // ================= FORMAL PANEL COMPONENTS =================

  Widget _formalPanel({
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
                  if (trailing != null) trailing,
                ],
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  /// แถวข้อมูลแบบตารางเอกสารวิชาการ (Specification Row)
  Widget _specRow({
    required String label,
    required String value,
    IconData? icon,
    bool isLast = false,
    Widget? trailing,
  }) {
    final cleaned = _cleanText(value);
    final isEmpty = cleaned == "-";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: kDividerColor),
              ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool inline = constraints.maxWidth >= 420;
          if (inline) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 195,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (icon != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(icon, size: 15, color: kTextMuted),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: kTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    cleaned,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isEmpty ? FontWeight.normal : FontWeight.w600,
                      color: isEmpty ? kTextMuted : kTextPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing,
                ],
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 14, color: kTextMuted),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: kTextSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      cleaned,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isEmpty ? FontWeight.normal : FontWeight.w600,
                        color: isEmpty ? kTextMuted : kTextPrimary,
                        height: 1.4,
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
          );
        },
      ),
    );
  }

  Widget _formalTag({
    required String label,
    required Color bg,
    required Color border,
    required Color fg,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  // ================= RECORD HEADER BANNER =================

  Widget _buildRecordHeader(dynamic s) {
    final String category = _cleanText(s.sampTitle);
    final String bioId = _cleanText(s.bioprojectId);
    final String dateText = _formatDate(s.collectionDate);
    final String collector = _cleanText(s.collectedByName);
    final bool hasLab = labData != null;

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
            // Solid institutional top bar
            Container(height: 3.5, color: kPrimaryGreen),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool isWide = constraints.maxWidth >= 660;

                  final titleSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "ทะเบียนข้อมูลตัวอย่าง (SAMPLE SPECIMEN RECORD)",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: kPrimaryGreen,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.sampName,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: kTextPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _formalTag(
                            label: "ประเภท: $category",
                            bg: kHeaderTint,
                            border: kBorderColor,
                            fg: kDeepGreen,
                            icon: Icons.category_outlined,
                          ),
                          if (bioId != "-")
                            _formalTag(
                              label: "Bioproject ID: $bioId",
                              bg: const Color(0xFFF7FAF8),
                              border: kBorderColor,
                              fg: kTextPrimary,
                              icon: Icons.folder_outlined,
                            ),
                          _formalTag(
                            label: hasLab
                                ? "สถานะ Lab: บันทึกผลแล้ว"
                                : "สถานะ Lab: รอบันทึกผลวิเคราะห์",
                            bg: hasLab
                                ? const Color(0xFFE8F6EE)
                                : const Color(0xFFFAF6EC),
                            border: hasLab
                                ? const Color(0xFFB7DFC8)
                                : const Color(0xFFE6D6AF),
                            fg: hasLab
                                ? kDeepGreen
                                : const Color(0xFF7D5A10),
                            icon: hasLab
                                ? Icons.check_circle_outline
                                : Icons.schedule_outlined,
                          ),
                        ],
                      ),
                    ],
                  );

                  final printBtn = OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReportScreen(
                            sampleData: s,
                            labData: labData,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text(
                      "พิมพ์รายงาน (PDF)",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kDeepGreen,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: kPrimaryGreen, width: 1.2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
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
                        Expanded(child: titleSection),
                        const SizedBox(width: 16),
                        printBtn,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      titleSection,
                      const SizedBox(height: 14),
                      printBtn,
                    ],
                  );
                },
              ),
            ),
            // Clean footer metadata strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              decoration: const BoxDecoration(
                color: Color(0xFFFAFDFB),
                border: Border(
                  top: BorderSide(color: kDividerColor),
                ),
              ),
              child: Wrap(
                spacing: 24,
                runSpacing: 8,
                children: [
                  _metaCaption(
                    Icons.calendar_today_outlined,
                    "วันที่เก็บตัวอย่าง:",
                    dateText,
                  ),
                  _metaCaption(
                    Icons.person_outline,
                    "ผู้เก็บตัวอย่าง:",
                    collector,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaCaption(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: kPrimaryGreen),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: kTextSecondary,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
      ],
    );
  }

  // ================= UNIFIED ENVIRONMENTAL METRIC BAR =================

  Widget _buildEnvironmentStrip(dynamic s) {
    final metrics = [
      (
        icon: Icons.thermostat_outlined,
        label: "อุณหภูมิ (Temperature)",
        value: _formatNumber(s.temp),
        unit: "°C",
      ),
      (
        icon: Icons.water_drop_outlined,
        label: "ความชื้นสัมพัทธ์ (Humidity)",
        value: _formatNumber(s.humidity),
        unit: "%",
      ),
      (
        icon: Icons.terrain_outlined,
        label: "ระดับความสูง (Altitude)",
        value: _formatNumber(s.alt),
        unit: "m",
      ),
      (
        icon: Icons.grain_outlined,
        label: "ปริมาณน้ำฝน (Precipitation)",
        value: _formatNumber(s.precpt),
        unit: "mm",
      ),
    ];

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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= 760;

          if (isDesktop) {
            return IntrinsicHeight(
              child: Row(
                children: List.generate(metrics.length, (i) {
                  final m = metrics[i];
                  return Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        border: i == metrics.length - 1
                            ? null
                            : const Border(
                                right: BorderSide(color: kDividerColor),
                              ),
                      ),
                      child: _metricCell(m.icon, m.label, m.value, m.unit),
                    ),
                  );
                }),
              ),
            );
          }

          // 2x2 grid on narrow screens
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: kDividerColor),
                          bottom: BorderSide(color: kDividerColor),
                        ),
                      ),
                      child: _metricCell(
                        metrics[0].icon,
                        metrics[0].label,
                        metrics[0].value,
                        metrics[0].unit,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: kDividerColor),
                        ),
                      ),
                      child: _metricCell(
                        metrics[1].icon,
                        metrics[1].label,
                        metrics[1].value,
                        metrics[1].unit,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: kDividerColor),
                        ),
                      ),
                      child: _metricCell(
                        metrics[2].icon,
                        metrics[2].label,
                        metrics[2].value,
                        metrics[2].unit,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      child: _metricCell(
                        metrics[3].icon,
                        metrics[3].label,
                        metrics[3].value,
                        metrics[3].unit,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _metricCell(
    IconData icon,
    String label,
    String value,
    String unit,
  ) {
    final bool isEmpty = value == "-";
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: kPrimaryGreen),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: kTextSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isEmpty ? kTextMuted : kTextPrimary,
              ),
            ),
            if (!isEmpty) ...[
              const SizedBox(width: 4),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: kPrimaryGreen,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ================= IMAGE GALLERY =================

  void _openImageViewer(String img) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: InteractiveViewer(
                child: img.startsWith("http")
                    ? Image.network(img, fit: BoxFit.contain)
                    : Image.asset("assets/$img", fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImages(List<String> images) {
    final bool showArrow = images.length > 1;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, c) {
          final double targetHeight =
              math.max(210, math.min(c.maxWidth / 1.45, 320));
          return Column(
            children: [
              SizedBox(
                height: targetHeight,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: images.length,
                        onPageChanged: (i) =>
                            setState(() => _currentImageIndex = i),
                        itemBuilder: (_, i) {
                          final img = images[i];
                          return GestureDetector(
                            onTap: () => _openImageViewer(img),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                img.startsWith("http")
                                    ? Image.network(img, fit: BoxFit.cover)
                                    : Image.asset("assets/$img",
                                        fit: BoxFit.cover),
                                Positioned(
                                  right: 10,
                                  bottom: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.zoom_in_outlined,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          "คลิกเพื่อขยายภาพ",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    if (showArrow && _currentImageIndex > 0)
                      Positioned(
                        left: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _nav(
                            Icons.chevron_left,
                            () => _pageController.previousPage(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOut,
                            ),
                          ),
                        ),
                      ),
                    if (showArrow && _currentImageIndex < images.length - 1)
                      Positioned(
                        right: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _nav(
                            Icons.chevron_right,
                            () => _pageController.nextPage(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOut,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (showArrow) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ภาพที่ ${_currentImageIndex + 1} จาก ${images.length}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: kTextSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      children: List.generate(images.length, (i) {
                        final active = i == _currentImageIndex;
                        return Container(
                          margin: const EdgeInsets.only(left: 4),
                          width: active ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: active ? kPrimaryGreen : kBorderColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _nav(IconData icon, VoidCallback onTap) {
    return Material(
      color: kDeepGreen.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }

  // ================= SAMPLE TAB =================

  Widget _sampleTab(ShowsampleProviders p) {
    final s = p.selectedSample!;

    final bool hasCoords = s.geoLatlon != null && s.geoLatlon!.length >= 2;
    final String coordText =
        hasCoords ? "${s.geoLatlon![0]}, ${s.geoLatlon![1]}" : "-";

    final List<String> addrParts = [
      if ((s.addressSubdistrict ?? "").trim().isNotEmpty &&
          (s.addressSubdistrict ?? "").trim() != "-")
        s.addressSubdistrict!.trim(),
      if ((s.addressDistrict ?? "").trim().isNotEmpty)
        s.addressDistrict!.trim(),
      if ((s.addressProvince ?? "").trim().isNotEmpty)
        s.addressProvince!.trim(),
    ];
    final String addressText =
        addrParts.isEmpty ? "-" : addrParts.join(" ");

    final sampleInfoPanel = _formalPanel(
      icon: Icons.assignment_outlined,
      title: "1. ข้อมูลตัวอย่าง",
      subtitle: "Sample Information",
      child: Column(
        children: [
          _specRow(
            icon: Icons.title,
            label: "ประเภทตัวอย่าง (Title)",
            value: s.sampTitle ?? "",
          ),
          _specRow(
            icon: Icons.calendar_today_outlined,
            label: "วันที่เก็บ (Collection Date)",
            value: _formatDate(s.collectionDate),
          ),
          _specRow(
            icon: Icons.description_outlined,
            label: "รายละเอียด (Description)",
            value: s.description ?? "",
          ),
          _specRow(
            icon: Icons.bug_report_outlined,
            label: "สิ่งมีชีวิต (Organism)",
            value: s.organism ?? "",
          ),
          _specRow(
            icon: Icons.science_outlined,
            label: "วิธีการเก็บ (Collection Method)",
            value: s.collectMeth ?? "",
          ),
          _specRow(
            icon: Icons.device_hub_outlined,
            label: "อุปกรณ์เก็บ (Sample Device)",
            value: s.sampCollectDevice ?? "",
          ),
          _specRow(
            icon: Icons.straighten_outlined,
            label: "ขนาดตัวอย่าง (Sample Size)",
            value: s.sampSize?.toString() ?? "",
          ),
          _specRow(
            icon: Icons.folder_special_outlined,
            label: "รหัสโครงการ (Bioproject ID)",
            value: s.bioprojectId ?? "",
            isLast: true,
          ),
        ],
      ),
    );

    final areaHistoryPanel = _formalPanel(
      icon: Icons.history_edu_outlined,
      title: "3. ประวัติและสภาพพื้นที่",
      subtitle: "Area History & Land Use",
      child: Column(
        children: [
          _specRow(
            icon: Icons.agriculture_outlined,
            label: "การใช้สารเคมีเกษตร (Agrochemical)",
            value: s.agrochemAddition ?? "",
          ),
          _specRow(
            icon: Icons.recycling_outlined,
            label: "การปลูกพืชหมุนเวียน (Crop Rotation)",
            value: s.cropRotation ?? "",
          ),
          _specRow(
            icon: Icons.landscape_outlined,
            label: "การใช้ที่ดินปัจจุบัน (Current Land Use)",
            value: s.curLandUse ?? "",
          ),
          _specRow(
            icon: Icons.park_outlined,
            label: "พืชพรรณปัจจุบัน (Vegetation)",
            value: s.curVegetation ?? "",
          ),
          _specRow(
            icon: Icons.water_damage_outlined,
            label: "ประวัติน้ำท่วม (Flooding)",
            value: s.flooding ?? "",
          ),
          _specRow(
            icon: Icons.local_fire_department_outlined,
            label: "ประวัติไฟไหม้ (Fire)",
            value: s.fire ?? "",
          ),
          _specRow(
            icon: Icons.history_outlined,
            label: "การใช้ที่ดินเดิม (Previous Land Use)",
            value: s.previousLandUse ?? "",
          ),
          _specRow(
            icon: Icons.handyman_outlined,
            label: "วิธีการจัดการเดิม (Previous Method)",
            value: s.previousLandUseMeth ?? "",
            isLast: true,
          ),
        ],
      ),
    );

    final locationPanel = _formalPanel(
      icon: Icons.location_on_outlined,
      title: "2. ตำแหน่งและสภาพพื้นที่เก็บตัวอย่าง",
      subtitle: "Geographic Location & Coordinates",
      child: Column(
        children: [
          _specRow(
            icon: Icons.place_outlined,
            label: "ที่อยู่ / พื้นที่ (Address)",
            value: addressText,
          ),
          _specRow(
            icon: Icons.my_location_outlined,
            label: "พิกัดภูมิศาสตร์ (Lat / Long)",
            value: coordText,
            trailing: hasCoords
                ? Tooltip(
                    message: "คัดลอกพิกัด",
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: coordText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("คัดลอกพิกัด $coordText แล้ว"),
                            backgroundColor: kPrimaryGreen,
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: kHeaderTint,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: kBorderColor),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.copy_outlined,
                                size: 13, color: kDeepGreen),
                            SizedBox(width: 4),
                            Text(
                              "คัดลอก",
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
                  )
                : null,
          ),
          _specRow(
            icon: Icons.person_outline,
            label: "ผู้เก็บตัวอย่าง (Collected By)",
            value: s.collectedByName ?? "",
            isLast: true,
          ),
        ],
      ),
    );

    final imagesPanel = (s.pictures != null && s.pictures!.isNotEmpty)
        ? _formalPanel(
            icon: Icons.photo_library_outlined,
            title: "4. ภาพถ่ายภาคสนาม",
            subtitle: "Field Photographs (${s.pictures!.length} ภาพ)",
            child: _buildImages(s.pictures!),
          )
        : null;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRecordHeader(s),
                const SizedBox(height: 14),
                _buildEnvironmentStrip(s),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 920) {
                      return Column(
                        children: [
                          sampleInfoPanel,
                          const SizedBox(height: 16),
                          locationPanel,
                          const SizedBox(height: 16),
                          areaHistoryPanel,
                          if (imagesPanel != null) ...[
                            const SizedBox(height: 16),
                            imagesPanel,
                          ],
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              sampleInfoPanel,
                              const SizedBox(height: 16),
                              areaHistoryPanel,
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              locationPanel,
                              if (imagesPanel != null) ...[
                                const SizedBox(height: 16),
                                imagesPanel,
                              ],
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= LAB TAB =================

  Widget _labTab() {
    // กรณีที่ 1: ยังไม่มีข้อมูล Lab แสดงการ์ดแจ้งสถานะแบบเป็นทางการ
    if (labData == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kBorderColor),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x09000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(height: 3.5, color: kPrimaryGreen),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: kHeaderTint,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: kBorderColor),
                            ),
                            child: const Icon(
                              Icons.science_outlined,
                              color: kPrimaryGreen,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            "ยังไม่มีบันทึกผลการวิเคราะห์ทางห้องปฏิบัติการ",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.bold,
                              color: kTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "ตัวอย่างรหัส ${widget.sampName} ยังไม่มีข้อมูลผลการวิเคราะห์คุณสมบัติทางเคมีของดินและจุลินทรีย์ในระบบ กรุณากดปุ่มด้านล่างเพื่อบันทึกข้อมูล",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: kTextSecondary,
                              height: 1.55,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFDFB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: kDividerColor),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.info_outline,
                                    size: 16, color: kPrimaryGreen),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "ข้อมูลที่รองรับ: คุณสมบัติทางเคมีดิน (pH, OC, N, P, K, เนื้อดิน) และผลการวิเคราะห์จุลินทรีย์",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: kTextSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final createdLab =
                                    await Navigator.push<LabSample>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LabFormWidget(
                                      sampleName: widget.sampName,
                                    ),
                                  ),
                                );
                                if (createdLab != null) {
                                  setState(() => labData = createdLab);
                                }
                              },
                              icon: const Icon(Icons.add, size: 19),
                              label: const Text(
                                "บันทึกข้อมูลผลวิเคราะห์ Lab",
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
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

    // กรณีที่ 2: มีข้อมูล Lab แล้ว แสดงรายงานผลวิเคราะห์ห้องปฏิบัติการ
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: LabInfoDisplay(
            lab: labData!,
            onEdit: () async {
              final updatedLab = await Navigator.push<LabSample>(
                context,
                MaterialPageRoute(
                  builder: (_) => LabFormWidget(
                    sampleName: widget.sampName,
                    initialLab: labData,
                  ),
                ),
              );
              if (updatedLab != null) {
                setState(() => labData = updatedLab);
              }
            },
          ),
        ),
      ),
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    final bool isWideScreen = MediaQuery.sizeOf(context).width >= 640;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: kCanvasBg,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: kPrimaryGreen,
          foregroundColor: Colors.white,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "รายละเอียดตัวอย่าง ${widget.sampName}",
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                "ระบบฐานข้อมูลศูนย์ข้อมูลและความหลากหลายของจุลินทรีย์ (MCCC)",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          actions: [
            Consumer<ShowsampleProviders>(
              builder: (context, provider, child) {
                void openPrint() {
                  if (provider.selectedSample != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReportScreen(
                          sampleData: provider.selectedSample!,
                          labData: labData,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Data not ready")),
                    );
                  }
                }

                if (isWideScreen) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: OutlinedButton.icon(
                        onPressed: openPrint,
                        icon: const Icon(Icons.print_outlined, size: 17),
                        label: const Text(
                          "พิมพ์รายงาน",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return IconButton(
                  icon: const Icon(Icons.print_outlined, color: Colors.white),
                  tooltip: "Print Report",
                  onPressed: openPrint,
                );
              },
            ),
          ],
          // Clean formal white institutional sub-header TabBar
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: kBorderColor),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorColor: kPrimaryGreen,
                    indicatorWeight: 3,
                    labelColor: kDeepGreen,
                    unselectedLabelColor: kTextSecondary,
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: [
                      const Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.folder_outlined, size: 18),
                            SizedBox(width: 8),
                            Text("ข้อมูลตัวอย่าง (Sample)"),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.science_outlined, size: 18),
                            const SizedBox(width: 8),
                            const Text("ผลวิเคราะห์ (Laboratory)"),
                            if (labData != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: kPrimaryGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Consumer<ShowsampleProviders>(
          builder: (_, p, __) {
            if (p.loading) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: kPrimaryGreen),
                    SizedBox(height: 12),
                    Text(
                      "กำลังโหลดข้อมูลตัวอย่าง...",
                      style: TextStyle(color: kTextSecondary, fontSize: 13),
                    ),
                  ],
                ),
              );
            }
            if (p.selectedSample == null) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off, size: 44, color: kTextMuted),
                    SizedBox(height: 8),
                    Text(
                      "ไม่พบข้อมูลตัวอย่างในระบบ",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: kTextPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }
            return TabBarView(
              children: [
                _sampleTab(p),
                _labTab(),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }
}
