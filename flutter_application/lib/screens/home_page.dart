import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import widgets และ screens ที่เกี่ยวข้อง
import 'package:example/widgets/MyDrawer.dart';
import 'package:example/widgets/banner_carousel.dart';
import 'package:example/screens/sample_list_page.dart';
import 'package:example/screens/scan_qrcode_page.dart';
import 'package:example/widgets/photo_gallery.dart';
import 'package:example/screens/login_page.dart';

// ─── ชุดสี Theme (อ้างอิงจาก #02BC77) ───
const Color kPrimaryGreen = Color(0xFF02BC77); // เขียวสว่าง (ตามแบบ)
const Color kAccentGreen = Color(0xFF019B61);  // เขียวเข้มขึ้นเล็กน้อย
const Color kTextGreen = Color(0xFF017A4D);    // เขียวเข้มสำหรับตัวหนังสือ (เพิ่มความชัดเจน)
const Color kLightGreen = Color(0xFFB3F1D9);   // เขียวอ่อน
const Color kSoftBg = Color(0xFFF0FCF8);       // พื้นหลังอ่อน
const Color kCardGreen = Color(0xFFE1F9EF);    // การ์ดเขียวอ่อน
const Color kEarth = Color(0xFF795548);        // น้ำตาลดิน

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  // ─── Keys ───
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ─── ข้อมูลผู้ใช้ ───
  String _userName = 'Loading...';
  String _userEmail = '';

  // ─── หน้าลูกที่สลับแสดงแทนหน้า Home ───
  Widget? _currentContent;

  // ─── สิทธิ์การเข้าถึง ───
  bool _isLoggedIn = false;
  bool _hasAccess = false;

  // ─── Animation ───
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // ─────────────────────────────────────────────────────────────
  /// รูปประชาสัมพันธ์ — โหลดจาก web/images/
  // ─────────────────────────────────────────────────────────────
  static const List<GalleryItem> _galleryItems = [
    GalleryItem(fileName: 'IMG_8140.jpg'),
    GalleryItem(fileName: 'IMG_8142.jpg'),
    GalleryItem(fileName: 'IMG_8143.jpg'),
    GalleryItem(fileName: 'IMG_8144.jpg'),
    GalleryItem(fileName: 'IMG_8146.jpg'),
    GalleryItem(fileName: 'IMG_8147.jpg'),
    GalleryItem(fileName: 'IMG_8148.jpg'),
    GalleryItem(fileName: 'IMG_8149.jpg'),
    GalleryItem(fileName: 'IMG_8150.jpg'),
    GalleryItem(fileName: 'IMG_8151.jpg'),
    GalleryItem(fileName: 'IMG_8152.jpg'),
    GalleryItem(fileName: 'IMG_8153.jpg'),
    GalleryItem(fileName: 'IMG_8154.jpg'),
    GalleryItem(fileName: 'IMG_8155.jpg'),
    GalleryItem(fileName: 'IMG_8156.jpg'),
  ];

  // ── ระบุเฉพาะรูปที่ต้องการขยับ position ──
  // รูปที่ไม่ได้ระบุจะใช้ Alignment.center (ค่า default)
  static const Map<String, Alignment> _prAlignments = {
    'IMG_8143.jpg': Alignment.bottomCenter,  
    'IMG_8147.jpg': Alignment.topCenter, 
    'IMG_8151.jpg': Alignment(0.0,-0.4),
    'IMG_8152.jpg': Alignment(0.0,0.2),
    'IMG_8153.jpg': Alignment.topCenter,
  };

  static final List<BannerSlide> _prBannerSlides = _galleryItems
      .map((item) => BannerSlide(
            imageUrl: item.imageUrl,
            fit: BoxFit.cover,
            alignment: _prAlignments[item.fileName] ?? Alignment.center,
          ))
      .toList();

  @override
  void initState() {
    super.initState();
    _loadUserData();

    // Setup fade in animation
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  // ดึงข้อมูลผู้ใช้จาก SharedPreferences (บันทึกโดย login_page.dart)
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final roles = prefs.getStringList('user_roles') ?? [];

    setState(() {
      _userName  = prefs.getString('user_name')  ?? '';
      _userEmail = prefs.getString('user_email') ?? '';
      _isLoggedIn = token != null;
      _hasAccess = token != null && (roles.contains('Admin') || roles.contains('Supervisor'));
    });
  }
  // ──────────────────────────────────────────────────────────────
  /// ฟังก์ชันสลับหน้า (ใช้ใน MyDrawer / ปุ่ม Quick Actions)
  // ──────────────────────────────────────────────────────────────
  void _switchContent(Widget? page) {
    if (page == null) {
      setState(() => _currentContent = null);
      return;
    }

    Widget newPage = page;
    if (page is SampleListPage) {
      newPage = SampleListPage(onPageChange: _switchContent);
    } else if (page is ScanQrcodePage) {
      newPage = ScanQrcodePage(onPageChange: _switchContent);
    }

    setState(() {
      _currentContent = newPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyContent;

    if (_currentContent != null) {
      bodyContent = _currentContent!;
    } else {
      final bool isMobileOrTablet = MediaQuery.of(context).size.width <= 900;

      bodyContent = Scaffold(


      key: _scaffoldKey,
      backgroundColor: kSoftBg,
      appBar: (_hasAccess && isMobileOrTablet)
          ? AppBar(
              backgroundColor: const Color(0xFF018051), // ให้ตรงกับสีเริ่มของ Gradient ด้านล่าง
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
            )
          : null,
      drawer: (_hasAccess && isMobileOrTablet)
          ? MyDrawer(
              userName: _userName,
              userEmail: _userEmail,
              activePage: "Home",
              onMenuTap: _switchContent,
            )
          : null,
      body: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Drawer แบบปักหมุดสำหรับ Desktop ──
              if (_hasAccess && !isMobileOrTablet)
                SizedBox(
                  width: 300,
                  child: MyDrawer(
                    userName: _userName,
                    userEmail: _userEmail,
                    activePage: "Home",
                    onMenuTap: _switchContent,
                  ),
                ),

              // ── เนื้อหาหลัก ──
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildMainContent(),
                ),
              ),
            ],
          ),
          
          // ── ปุ่ม Login ลอยอยู่มุมขวาบน ──
          if (!_hasAccess)
            Positioned(
              top: 16,
              right: 16,
              child: SafeArea(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: kPrimaryGreen,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    elevation: 4,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

    return PopScope(
      canPop: _currentContent == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentContent != null) {
          _switchContent(null);
        }
      },
      child: bodyContent,
    );
  }

  Widget _buildMainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final bool isDesktop = w > 900;
        final bool isTablet = w > 600;
        final double bannerHeight = isDesktop ? 550 : (isTablet ? 420 : 280);

        final double titleThSize = isDesktop ? 28 : (isTablet ? 22 : 17);
        final double titleEnSize = isDesktop ? 15 : (isTablet ? 12 : 10);
        final double paddingTop = isDesktop ? 48 : (isTablet ? 32 : 20);
        final double logoSize = isDesktop ? 120 : (isTablet ? 90 : 70);

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ════════════════════════════════════════════════
              // ส่วนที่ 1: ชื่อเว็บ/ศูนย์ — กึ่งกลาง บนสุด (RESTORED)
              // ════════════════════════════════════════════════
              _buildCenterTitle(
                titleThSize: titleThSize,
                titleEnSize: titleEnSize,
                paddingTop: paddingTop,
                logoSize: logoSize,
              ),

              const SizedBox(height: 32),

              // ══════════════════════════════════════════════════
              // § 2  Banner ภาพประชาสัมพันธ์ (PR)
              // ══════════════════════════════════════════════════
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
                child: Text(
                  'ภาพประชาสัมพันธ์',
                  style: GoogleFonts.notoSansThai(
                    fontSize: isDesktop ? 26 : 20,
                    fontWeight: FontWeight.bold,
                    color: kTextGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              BannerCarousel(
                slides: _prBannerSlides,
                height: bannerHeight,
                autoPlayDuration: const Duration(seconds: 5),
                activeDotColor: kAccentGreen,
                inactiveDotColor: kLightGreen,
                viewportFraction: 0.85,   // เห็นขอบของรูปถัดไป (Card Mode)
                slideRadius: 16,          // ขอบโค้งมน
                slideGap: 12,             // ช่องว่างระหว่างรูป
              ),

              // ══════════════════════════════════════════════════
              // § 3  ABOUT — เกี่ยวกับระบบ MCCC (อยู่เหนือปุ่ม)
              // ══════════════════════════════════════════════════
              Padding(
                padding: const EdgeInsets.only(top: 32, bottom: 8),
                child: AnimatedAboutSection(isDesktop: isDesktop, isTablet: isTablet),
              ),

              // ══════════════════════════════════════════════════
              // § 4  QUICK ACTIONS — 2 ปุ่มใหญ่
              // ══════════════════════════════════════════════════
              if (_isLoggedIn)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      isDesktop ? 32 : 16, 16, isDesktop ? 32 : 16, 48),
                  child: isTablet
                      ? Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.manage_search_rounded,
                                title: 'ค้นหาตัวอย่าง',
                                subtitle: 'ดูรายการตัวอย่างทั้งหมด',
                                color: kPrimaryGreen,
                                onTap: () => _switchContent(
                                    SampleListPage(onPageChange: _switchContent)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.qr_code_scanner_rounded,
                                title: 'สแกน QR Code',
                                subtitle: 'เข้าถึงตัวอย่างผ่าน QR',
                                color: kEarth,
                                onTap: () => _switchContent(
                                    ScanQrcodePage(onPageChange: _switchContent)),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildActionButton(
                              icon: Icons.manage_search_rounded,
                              title: 'ค้นหาตัวอย่าง',
                              subtitle: 'ดูรายการตัวอย่างทั้งหมด',
                              color: kPrimaryGreen,
                              onTap: () => _switchContent(
                                  SampleListPage(onPageChange: _switchContent)),
                            ),
                            const SizedBox(height: 12),
                            _buildActionButton(
                              icon: Icons.qr_code_scanner_rounded,
                              title: 'สแกน QR Code',
                              subtitle: 'เข้าถึงตัวอย่างผ่าน QR',
                              color: kEarth,
                              onTap: () => _switchContent(
                                  ScanQrcodePage(onPageChange: _switchContent)),
                            ),
                          ],
                        ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ──────────────────────────────────────────────────────────────
  /// ส่วนที่ 1: ชื่อศูนย์วิจัย (ไทย + อังกฤษ) จัดกึ่งกลาง
  // ──────────────────────────────────────────────────────────────
  Widget _buildCenterTitle({
    required double titleThSize,
    required double titleEnSize,
    required double paddingTop,
    required double logoSize,
  }) {
    return Container(
      width: double.infinity,
      // Gradient พื้นหลัง โทนเขียวธรรมชาติ
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF018051), // เขียวเข้มสุด
            Color(0xFF019B61),
            Color(0xFF02BC77), // สีหลักตามต้นแบบ
            Color(0xFF20D692), // เขียวสว่าง
          ],
        ),
      ),
      padding: EdgeInsets.only(
        top: paddingTop,
        bottom: paddingTop,
        left: 32,
        right: 32,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── โลโก้องค์กร (อว, วช, มก) ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // คุณสามารถปรับค่า scale เพื่อย่อหรือขยายโลโก้แต่ละอันได้อย่างอิสระ (1.0 = ขนาดปกติ, 1.2 = ใหญ่ขึ้น 20%, 0.8 = เล็กลง 20%)
              _buildHeaderLogo('images/อว.png', size: logoSize, scale: 1.5),
              const SizedBox(width: 20),
              _buildHeaderLogo('images/วช.webp', size: logoSize, scale: 0.8),
              const SizedBox(width: 20),
              _buildHeaderLogo('images/ku.png', size: logoSize, scale: 1.0),
            ],
          ),

          const SizedBox(height: 24),

          // ── ชื่อภาษาไทย (ตัวหลัก: ใหญ่, หนา) ──
          Text(
            'ศูนย์ข้อมูลและความหลากหลายของจุลินทรีย์\nเพื่อการใช้ประโยชน์ทางการเกษตร',
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSansThai(
              fontSize: titleThSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.55,
              shadows: const [
                Shadow(
                    color: Color(0x55000000),
                    blurRadius: 8,
                    offset: Offset(0, 2)),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── ชื่อภาษาอังกฤษ (ตัวรอง: เล็กกว่า, เอียง, สีอ่อน) ──
          Text(
            'Center for Microbial Information and Diversity\nfor Agricultural Utilization',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: titleEnSize,
              fontStyle: FontStyle.italic,
              color: Colors.white.withValues(alpha: 0.82),
              height: 1.65,
              letterSpacing: 0.4,
            ),
          ),


        ],
      ),
    );
  }

  Widget _buildHeaderLogo(String path, {double size = 80, double scale = 1.0}) {
    return SizedBox(
      width: size,
      height: size,
      child: Transform.scale(
        scale: scale,
        child: Image.network(
          path,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.image_not_supported, color: Colors.white70),
        ),
      ),
    );
  }

  /// ปุ่ม Action สี่เหลี่ยมมน (gradient)
  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.75)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.notoSansThai(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.notoSansThai(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Animated About Section (Carousel / Honeycomb)
// ──────────────────────────────────────────────────────────────
class AnimatedAboutSection extends StatefulWidget {
  final bool isDesktop;
  final bool isTablet;
  const AnimatedAboutSection({super.key, required this.isDesktop, required this.isTablet});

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
          padding: EdgeInsets.symmetric(horizontal: widget.isDesktop ? 32 : (widget.isTablet ? 32 : 16)),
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
        ),  // PageView.builder
      ),    // ScrollConfiguration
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
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
