import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:example/models/news_item.dart';
import 'package:example/utils/app_colors.dart';

// ──────────────────────────────────────────────────────────────
/// สไลด์รูปภาพข่าวสาร (ปุ่มลูกศร, Dot Indicator, ลากเมาส์, Auto-play)
// ──────────────────────────────────────────────────────────────
class NewsImageSlider extends StatefulWidget {
  final List<String> imageUrls;

  const NewsImageSlider({super.key, required this.imageUrls});

  @override
  State<NewsImageSlider> createState() => _NewsImageSliderState();
}

class _NewsImageSliderState extends State<NewsImageSlider> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _autoPlayTimer;

  static const Duration _autoPlayDuration = Duration(seconds: 5);
  static const Duration _animDuration = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _scheduleAutoPlay();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _scheduleAutoPlay() {
    _autoPlayTimer?.cancel();
    if (widget.imageUrls.length <= 1) return;
    _autoPlayTimer = Timer(_autoPlayDuration, () {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % widget.imageUrls.length;
      _pageController
          .animateToPage(next, duration: _animDuration, curve: Curves.easeInOut)
          .then((_) {
        if (mounted) _scheduleAutoPlay();
      });
    });
  }

  void _goToPage(int index) {
    _autoPlayTimer?.cancel();
    _pageController
        .animateToPage(index, duration: _animDuration, curve: Curves.easeInOut)
        .then((_) {
      if (mounted) _scheduleAutoPlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) {
      return Container(
        color: kCardGreen,
        child: const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 36,
            color: kAccentGreen,
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ScrollConfiguration(
          behavior: _NewsWebMouseDragBehavior(),
          child: Listener(
            onPointerDown: (_) => _autoPlayTimer?.cancel(),
            onPointerUp: (_) => _scheduleAutoPlay(),
            onPointerCancel: (_) => _scheduleAutoPlay(),
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.imageUrls.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, index) => Image.network(
                widget.imageUrls[index],
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: kCardGreen,
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kAccentGreen,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  color: kCardGreen,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 36,
                      color: kAccentGreen,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.imageUrls.length > 1) ...[
          Positioned(
            left: 10,
            top: 0,
            bottom: 0,
            child: Center(
              child: _buildArrow(
                icon: Icons.chevron_left_rounded,
                onTap: () => _goToPage(
                  (_currentPage - 1 + widget.imageUrls.length) %
                      widget.imageUrls.length,
                ),
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: Center(
              child: _buildArrow(
                icon: Icons.chevron_right_rounded,
                onTap: () =>
                    _goToPage((_currentPage + 1) % widget.imageUrls.length),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.imageUrls.length,
                (i) => GestureDetector(
                  onTap: () => _goToPage(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _currentPage == i ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? kPrimaryGreen
                          : Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 3),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildArrow({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: CircleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.3), width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
/// การ์ดแสดงรายการข่าวสาร
// ──────────────────────────────────────────────────────────────
class NewsCard extends StatelessWidget {
  final NewsItem item;
  final VoidCallback? onTap;

  const NewsCard({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 2,
      shadowColor: kPrimaryGreen.withValues(alpha: 0.12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap ?? () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: NewsImageSlider(imageUrls: item.imageUrls),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansThai(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kTextGreen,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'เผยแพร่ : ${item.publishedDate}',
                    style: GoogleFonts.notoSansThai(
                      fontSize: 12,
                      color: Colors.black45,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.summary,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansThai(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onTap ?? () {},
                      style: TextButton.styleFrom(
                        foregroundColor: kAccentGreen,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'อ่านเพิ่มเติม',
                            style: GoogleFonts.notoSansThai(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: kAccentGreen,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: kAccentGreen,
                          ),
                        ],
                      ),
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
}

class _NewsWebMouseDragBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      };
}
