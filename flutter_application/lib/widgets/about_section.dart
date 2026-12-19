import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:example/utils/app_colors.dart';

// ──────────────────────────────────────────────────────────────
// Animated About Section (Carousel / Honeycomb)
// ──────────────────────────────────────────────────────────────
class AnimatedAboutSection extends StatefulWidget {
  final bool isDesktop;
  final bool isTablet;
  const AnimatedAboutSection({
    super.key,
    required this.isDesktop,
    required this.isTablet,
  });

  @override
  State<AnimatedAboutSection> createState() => _AnimatedAboutSectionState();
}

class _AnimatedAboutSectionState extends State<AnimatedAboutSection> {
  late PageController _pageController;

  final List<(IconData, String, String)> features = const [
    (
      Icons.storage_rounded,
      'จัดเก็บข้อมูลตัวอย่าง',
      'รวบรวมและจัดการข้อมูลจุลินทรีย์จากห้องปฏิบัติการ'
    ),
    (
      Icons.science_rounded,
      'วิเคราะห์ผลแล็บ',
      'บันทึกและติดตามผลการวิเคราะห์ทุกขั้นตอน'
    ),
    (
      Icons.qr_code_rounded,
      'ระบบ QR Code',
      'เข้าถึงข้อมูลตัวอย่างทันทีผ่านการสแกน QR'
    ),
    (
      Icons.bar_chart_rounded,
      'รายงานข้อมูล',
      'สรุปและแสดงผลข้อมูลในรูปแบบที่เข้าใจง่าย'
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: widget.isTablet ? 0.4 : 0.65,
      initialPage: 0,
    );
  }

  @override
  void didUpdateWidget(AnimatedAboutSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isTablet != widget.isTablet) {
      int currentPage = 0;
      if (_pageController.hasClients) {
        currentPage = _pageController.page?.round() ?? 0;
      }
      _pageController.dispose();
      _pageController = PageController(
        viewportFraction: widget.isTablet ? 0.4 : 0.65,
        initialPage: currentPage,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.isDesktop ? 32 : (widget.isTablet ? 32 : 16),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: kAccentGreen, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'เกี่ยวกับศูนย์ข้อมูลและความหลากหลายของจุลินทรีย์เพื่อการใช้ประโยชน์ทางการเกษตร',
                  style: GoogleFonts.notoSansThai(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kTextGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (widget.isDesktop)
          _buildDesktopHoneycomb()
        else
          _buildMobileCarousel(),
      ],
    );
  }

  Widget _buildDesktopHoneycomb() {
    const double w = 260.0;
    const double h = 225.15;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: w * 2.5,
            height: h * 2,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // ลำดับการวาดจากล่างขึ้นบน เพื่อให้เงาตกกระทบได้ถูกต้อง
                Positioned(
                  left: w * 0.75,
                  top: h,
                  child: _HoverableHexagonItem(
                    iconData: features[2].$1,
                    title: features[2].$2,
                    description: features[2].$3,
                  ),
                ),
                Positioned(
                  left: 0,
                  top: h / 2,
                  child: _HoverableHexagonItem(
                    iconData: features[0].$1,
                    title: features[0].$2,
                    description: features[0].$3,
                  ),
                ),
                Positioned(
                  left: w * 1.5,
                  top: h / 2,
                  child: _HoverableHexagonItem(
                    iconData: features[3].$1,
                    title: features[3].$2,
                    description: features[3].$3,
                  ),
                ),
                Positioned(
                  left: w * 0.75,
                  top: 0,
                  child: _HoverableHexagonItem(
                    iconData: features[1].$1,
                    title: features[1].$2,
                    description: features[1].$3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileCarousel() {
    return SizedBox(
      height: 280, // ความสูงของส่วน Section
      child: ScrollConfiguration(
        behavior: _WebMouseDragBehavior(),
        child: PageView.builder(
          controller: _pageController,
          itemCount: features.length,
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            return AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                double page = 0.0;
                if (_pageController.position.haveDimensions) {
                  page = _pageController.page ?? 0.0;
                }

                double diff = (page - index).abs();
                // เพิ่ม scale ตรงกลางให้ใหญ่ขึ้นเป็น 1.15 และข้างๆ เล็กลงเป็น 0.85
                double scale = (1.15 - (diff * 0.3)).clamp(0.85, 1.15);
                double opacity = (1.0 - (diff * 0.4)).clamp(0.4, 1.0);

                return Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: opacity,
                    child: child,
                  ),
                );
              },
              child: _HoverableHexagonItem(
                iconData: features[index].$1,
                title: features[index].$2,
                description: features[index].$3,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HoverableHexagonItem extends StatefulWidget {
  final IconData iconData;
  final String title;
  final String description;

  const _HoverableHexagonItem({
    required this.iconData,
    required this.title,
    required this.description,
  });

  @override
  State<_HoverableHexagonItem> createState() => _HoverableHexagonItemState();
}

class _HoverableHexagonItemState extends State<_HoverableHexagonItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 260,
            height: 225.15,
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: ShapeDecoration(
                  color: Colors.white,
                  shape: const HexagonBorder(
                    side: BorderSide(color: kLightGreen, width: 1.5),
                  ),
                  shadows: [
                    BoxShadow(
                      color: _isHovered
                          ? kPrimaryGreen.withValues(alpha: 0.15)
                          : kPrimaryGreen.withValues(alpha: 0.08),
                      blurRadius: _isHovered ? 15 : 10,
                      offset: Offset(0, _isHovered ? 6 : 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedScale(
                      scale: _isHovered ? 1.25 : 1.0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isHovered ? kLightGreen : kCardGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(widget.iconData,
                            size: 32, color: kAccentGreen),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.notoSansThai(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: kTextGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.description,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.notoSansThai(
                        fontSize: 12,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
/// ScrollBehavior: เปิด mouse drag บน Flutter Web
// ──────────────────────────────────────────────────────────────
class _WebMouseDragBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      };
}

// ──────────────────────────────────────────────────────────────
/// ShapeBorder: กรอบ 6 เหลี่ยม (Hexagon) แนวนอน
// ──────────────────────────────────────────────────────────────
class HexagonBorder extends ShapeBorder {
  final BorderSide side;

  const HexagonBorder({
    this.side = BorderSide.none,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  ShapeBorder scale(double t) => HexagonBorder(
        side: side.scale(t),
      );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect.deflate(side.width), textDirection: textDirection);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final path = Path();
    final double w = rect.width;
    final double h = rect.height;

    // คำนวณระยะมุมแหลมให้สมส่วนกับความกว้าง (สำหรับ 6 เหลี่ยมแนวนอน)
    final double pointOffset = w / 4;

    path.moveTo(rect.left, rect.top + h / 2); // จุดซ้ายสุด
    path.lineTo(rect.left + pointOffset, rect.top); // มุมบนซ้าย
    path.lineTo(rect.right - pointOffset, rect.top); // มุมบนขวา
    path.lineTo(rect.right, rect.top + h / 2); // จุดขวาสุด
    path.lineTo(rect.right - pointOffset, rect.bottom); // มุมล่างขวา
    path.lineTo(rect.left + pointOffset, rect.bottom); // มุมล่างซ้าย
    path.close();

    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final paint = side.toPaint();
    final path = getOuterPath(rect, textDirection: textDirection);
    canvas.drawPath(path, paint);
  }
}
