import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// BannerCarousel â€” à¸ªà¹„à¸¥à¸”à¹Œà¸£à¸¹à¸› Banner à¸žà¸£à¹‰à¸­à¸¡:
///   â€¢ Auto-scroll à¸—à¸¸à¸ [autoPlayDuration]
///   â€¢ Drag à¸”à¹‰à¸§à¸¢à¹€à¸¡à¸²à¸ªà¹Œà¸šà¸™à¹€à¸§à¹‡à¸š (PointerDeviceKind.mouse)
///   â€¢ Dot Indicator à¸šà¸­à¸à¸•à¸³à¹à¸«à¸™à¹ˆà¸‡à¸ªà¹„à¸¥à¸”à¹Œà¸›à¸±à¸ˆà¸ˆà¸¸à¸šà¸±à¸™
///   â€¢ à¸£à¸­à¸‡à¸£à¸±à¸š AssetImage à¹à¸¥à¸° NetworkImage
///
/// à¸à¸²à¸£à¹ƒà¸Šà¹‰à¸‡à¸²à¸™:
///   BannerCarousel(
///     slides: [
///       BannerSlide(imagePath: 'assets/images/banner1.jpg', caption: 'à¸«à¸±à¸§à¸‚à¹‰à¸­'),
///       BannerSlide(imageUrl: 'https://...', caption: 'à¸«à¸±à¸§à¸‚à¹‰à¸­ 2'),
///     ],
///   )
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

/// à¹‚à¸¡à¹€à¸”à¸¥à¸‚à¹‰à¸­à¸¡à¸¹à¸¥à¸‚à¸­à¸‡à¹à¸•à¹ˆà¸¥à¸° Slide
class BannerSlide {
  final String? imagePath;
  final String? imageUrl;
  final String? caption;
  final String? subCaption;
  /// à¸›à¸£à¸±à¸šà¸ˆà¸¸à¸”à¹‚à¸Ÿà¸à¸±à¸ªà¸£à¸¹à¸›
  final Alignment alignment;
  /// à¸„à¸§à¸šà¸„à¸¸à¸¡à¸à¸²à¸£à¹à¸ªà¸”à¸‡à¸£à¸¹à¸›: BoxFit.cover = à¹€à¸•à¹‡à¸¡ (crop), BoxFit.contain = à¹€à¸«à¹‡à¸™à¸—à¸±à¹‰à¸‡à¸£à¸¹à¸›
  final BoxFit fit;
  /// à¸ªà¸µà¸žà¸·à¹‰à¸™à¸«à¸¥à¸±à¸‡ (à¹ƒà¸Šà¹‰à¸à¸±à¸š BoxFit.contain à¹€à¸žà¸·à¹ˆà¸­à¹„à¸¡à¹ˆà¹ƒà¸«à¹‰à¹€à¸«à¹‡à¸™à¹à¸–à¸šà¸‚à¸²à¸§)
  final Color backgroundColor;

  const BannerSlide({
    this.imagePath,
    this.imageUrl,
    this.caption,
    this.subCaption,
    this.alignment = Alignment.center,
    this.fit = BoxFit.cover,
    this.backgroundColor = Colors.black,
  }) : assert(
          imagePath != null || imageUrl != null,
          'à¸•à¹‰à¸­à¸‡à¸£à¸°à¸šà¸¸ imagePath à¸«à¸£à¸·à¸­ imageUrl à¸­à¸¢à¹ˆà¸²à¸‡à¹ƒà¸”à¸­à¸¢à¹ˆà¸²à¸‡à¸«à¸™à¸¶à¹ˆà¸‡',
        );
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class BannerCarousel extends StatefulWidget {
  final List<BannerSlide> slides;

  /// à¸„à¸§à¸²à¸¡à¸ªà¸¹à¸‡à¸‚à¸­à¸‡ banner (default: 420)
  final double height;

  /// à¸£à¸°à¸¢à¸°à¹€à¸§à¸¥à¸² auto-scroll (default: 4 à¸§à¸´à¸™à¸²à¸—à¸µ)
  final Duration autoPlayDuration;

  /// à¸£à¸°à¸¢à¸°à¹€à¸§à¸¥à¸² animation à¸•à¸­à¸™à¹€à¸¥à¸·à¹ˆà¸­à¸™ (default: 600ms)
  final Duration animationDuration;

  /// à¸ªà¸µà¸‚à¸­à¸‡ dot active (default: à¸ªà¸µà¸‚à¸²à¸§)
  final Color activeDotColor;

  /// à¸ªà¸µà¸‚à¸­à¸‡ dot inactive
  final Color inactiveDotColor;

  /// à¸ªà¸±à¸”à¸ªà¹ˆà¸§à¸™à¸‚à¸­à¸‡ slide à¸—à¸µà¹ˆà¸¡à¸­à¸‡à¹€à¸«à¹‡à¸™ (0.0-1.0)
  /// à¸„à¹ˆà¸²à¸™à¹‰à¸­à¸¢à¸à¸§à¹ˆà¸² 1.0 à¸ˆà¸°à¸—à¸³à¹ƒà¸«à¹‰à¹€à¸«à¹‡à¸™à¸‚à¸­à¸šà¸‚à¸­à¸‡ slide à¸–à¸±à¸”à¹„à¸› (Card Mode)
  final double viewportFraction;

  /// à¸„à¸§à¸²à¸¡à¹‚à¸„à¹‰à¸‡à¸¡à¸™à¸‚à¸­à¸š slide (Card Mode)
  final double slideRadius;

  /// à¸£à¸°à¸¢à¸°à¸«à¹ˆà¸²à¸‡à¸£à¸°à¸«à¸§à¹ˆà¸²à¸‡ slide (Card Mode)
  final double slideGap;

  const BannerCarousel({
    super.key,
    required this.slides,
    this.height = 420,
    this.autoPlayDuration = const Duration(seconds: 4),
    this.animationDuration = const Duration(milliseconds: 600),
    this.activeDotColor = Colors.white,
    this.inactiveDotColor = const Color(0x88FFFFFF),
    this.viewportFraction = 1.0,
    this.slideRadius = 0.0,
    this.slideGap = 0.0,
  });

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: widget.viewportFraction,
    );
    _startAutoPlay();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // à¹€à¸£à¸´à¹ˆà¸¡ timer auto-scroll
  void _startAutoPlay() {
    _scheduleNextAutoPlay();
  }

  void _scheduleNextAutoPlay() {
    _autoPlayTimer?.cancel();
    if (widget.slides.isEmpty) return;

    _autoPlayTimer = Timer(widget.autoPlayDuration, () {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % widget.slides.length;
      _pageController.animateToPage(
        next,
        duration: widget.animationDuration,
        curve: Curves.easeInOut,
      ).then((_) {
        if (mounted) _scheduleNextAutoPlay();
      });
    });
  }

  // à¸«à¸¢à¸¸à¸” timer à¹€à¸¡à¸·à¹ˆà¸­à¸œà¸¹à¹‰à¹ƒà¸Šà¹‰à¹à¸•à¸°/à¸¥à¸²à¸à¹€à¸­à¸‡
  void _pauseAutoPlay() => _autoPlayTimer?.cancel();

  // à¹€à¸£à¸´à¹ˆà¸¡ timer à¹ƒà¸«à¸¡à¹ˆà¸«à¸¥à¸±à¸‡à¸œà¸¹à¹‰à¹ƒà¸Šà¹‰à¸›à¸¥à¹ˆà¸­à¸¢à¸¡à¸·à¸­ (à¸«à¸™à¹ˆà¸§à¸‡ 2 à¸§à¸´à¸™à¸²à¸—à¸µ)
  void _resumeAutoPlay() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _startAutoPlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        // â”€â”€ PageView + à¸›à¸¸à¹ˆà¸¡à¸¥à¸¹à¸à¸¨à¸£ à¸‹à¹‰à¸­à¸™à¸—à¸±à¸šà¸”à¹‰à¸§à¸¢ Stack â”€â”€
        SizedBox(
          height: widget.height,
          child: Stack(
            children: [
              // â”€â”€ PageView (à¸£à¸¹à¸›à¸«à¸¥à¸±à¸) â”€â”€
              Positioned.fill(
                child: ScrollConfiguration(
                  behavior: _WebMouseDragScrollBehavior(),
                  child: Listener(
                    onPointerDown: (_) => _pauseAutoPlay(),
                    onPointerUp: (_) => _resumeAutoPlay(),
                    onPointerCancel: (_) => _resumeAutoPlay(),
                    child: PageView.builder(
                        controller: _pageController,
                        itemCount: widget.slides.length,
                        onPageChanged: (i) => setState(() => _currentPage = i),
                        itemBuilder: (context, index) {
                          final slide = widget.slides[index];
                          final Widget slideWidget = _BannerSlideWidget(
                            slide: slide,
                            radius: widget.slideRadius,
                          );
                          // Card Mode: à¹ƒà¸ªà¹ˆ padding à¸£à¸­à¸šà¹ƒà¸«à¹‰à¹€à¸«à¹‡à¸™à¸Šà¹ˆà¸­à¸‡à¸§à¹ˆà¸²à¸‡à¸£à¸°à¸«à¸§à¹ˆà¸²à¸‡ slide
                          if (widget.slideGap > 0) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: widget.slideGap / 2),
                              child: slideWidget,
                            );
                          }
                          return slideWidget;
                        },
                      ),
                  ),
                ),
              ),

              // â”€â”€ à¸›à¸¸à¹ˆà¸¡à¸¥à¸¹à¸à¸¨à¸£ à¸‹à¹‰à¸²à¸¢ â”€â”€
              Positioned(
                left: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _ArrowButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: () {
                      _pauseAutoPlay();
                      _pageController.animateToPage(
                        (_currentPage - 1 + widget.slides.length) % widget.slides.length,
                        duration: widget.animationDuration,
                        curve: Curves.easeInOut,
                      );
                      _resumeAutoPlay();
                    },
                  ),
                ),
              ),

              // â”€â”€ à¸›à¸¸à¹ˆà¸¡à¸¥à¸¹à¸à¸¨à¸£ à¸‚à¸§à¸² â”€â”€
              Positioned(
                right: 16,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _ArrowButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: () {
                      _pauseAutoPlay();
                      _pageController.animateToPage(
                        (_currentPage + 1) % widget.slides.length,
                        duration: widget.animationDuration,
                        curve: Curves.easeInOut,
                      );
                      _resumeAutoPlay();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // â”€â”€ Dot Indicator â”€â”€
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.slides.length,
            (i) => GestureDetector(
              onTap: () {
                // à¹à¸•à¸°à¸—à¸µà¹ˆ dot à¹€à¸žà¸·à¹ˆà¸­à¸à¸£à¸°à¹‚à¸”à¸”à¹„à¸›à¸ªà¹„à¸¥à¸”à¹Œà¸™à¸±à¹‰à¸™
                _pageController.animateToPage(
                  i,
                  duration: widget.animationDuration,
                  curve: Curves.easeInOut,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width:  _currentPage == i ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == i
                      ? widget.activeDotColor
                      : widget.inactiveDotColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),
      ],
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// Widget à¹à¸ªà¸”à¸‡à¸£à¸¹à¸›à¸ à¸²à¸žà¸‚à¸­à¸‡à¹à¸•à¹ˆà¸¥à¸° Slide à¸žà¸£à¹‰à¸­à¸¡ caption overlay
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _BannerSlideWidget extends StatelessWidget {
  final BannerSlide slide;
  final double radius;
  const _BannerSlideWidget({required this.slide, this.radius = 0.0});

  @override
  Widget build(BuildContext context) {
    // â”€â”€ à¹€à¸¥à¸·à¸­à¸à¸§à¹ˆà¸²à¸ˆà¸°à¹‚à¸«à¸¥à¸”à¸ˆà¸²à¸ Asset à¸«à¸£à¸·à¸­ Network â”€â”€
    final Widget imageWidget = slide.imagePath != null
        ? Image.asset(
            slide.imagePath!,
            width: double.infinity,
            height: double.infinity,
            fit: slide.fit,
            alignment: slide.alignment,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('âš ï¸ Banner image error: $error');
              return _buildFallback();
            },
          )
        : Image.network(
            slide.imageUrl!,
            width: double.infinity,
            height: double.infinity,
            fit: slide.fit,
            alignment: slide.alignment,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return _buildFallback();
            },
            errorBuilder: (context, error, stackTrace) {
              debugPrint('âš ï¸ Banner network image error: $error');
              return _buildFallback();
            },
          );

    // à¹à¸ªà¸”à¸‡ container à¸«à¸¥à¸±à¸ (à¹ƒà¸ªà¹ˆ ClipRRect à¸–à¹‰à¸²à¹„à¸¡à¹ˆà¹ƒà¸Šà¹ˆà¹à¸šà¸š fullscreen)
    final Widget content = Container(
      width: double.infinity,
      color: slide.backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // â”€â”€ à¸£à¸¹à¸›à¸ à¸²à¸žà¸žà¸·à¹‰à¸™à¸«à¸¥à¸±à¸‡ â”€â”€
          Positioned.fill(child: imageWidget),

          // Gradient overlay à¸”à¹‰à¸²à¸™à¸¥à¹ˆà¸²à¸‡ (à¹ƒà¸«à¹‰à¸‚à¹‰à¸­à¸„à¸§à¸²à¸¡à¸­à¹ˆà¸²à¸™à¸‡à¹ˆà¸²à¸¢)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                  stops: const [0.5, 1.0],
                ),
              ),
            ),
          ),

          // Caption à¸”à¹‰à¸²à¸™à¸¥à¹ˆà¸²à¸‡ (à¹à¸ªà¸”à¸‡à¹€à¸‰à¸žà¸²à¸°à¹€à¸¡à¸·à¹ˆà¸­à¸¡à¸µà¸‚à¹‰à¸­à¸„à¸§à¸²à¸¡)
          if (slide.caption != null || slide.subCaption != null)
            Positioned(
              left: 28,
              right: 28,
              bottom: 24,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // â”€â”€ à¸„à¸³à¸™à¸§à¸“à¸‚à¸™à¸²à¸” font à¸•à¸²à¸¡à¸„à¸§à¸²à¸¡à¸à¸§à¹‰à¸²à¸‡à¸«à¸™à¹‰à¸²à¸ˆà¸­ â”€â”€
                  final double w = MediaQuery.of(context).size.width;
                  final bool isDesktop = w > 900;
                  final bool isTablet  = w > 600;

                  final double titleSize = isDesktop ? 34 : (isTablet ? 26 : 18);
                  final double subSize   = isDesktop ? 18 : (isTablet ? 15 : 12);

                  return Column(
                    mainAxisSize: MainAxisSize.min, // à¸ªà¸³à¸„à¸±à¸! à¸›à¹‰à¸­à¸‡à¸à¸±à¸™à¹„à¸¡à¹ˆà¹ƒà¸«à¹‰ Column à¸‚à¸¢à¸²à¸¢à¹€à¸•à¹‡à¸¡à¸„à¸§à¸²à¸¡à¸ªà¸¹à¸‡
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (slide.caption != null)
                        Text(
                          slide.caption!,
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: const [
                              Shadow(color: Colors.black54, blurRadius: 6),
                            ],
                          ),
                        ),
                      if (slide.subCaption != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          slide.subCaption!,
                          style: TextStyle(
                            fontSize: subSize,
                            color: Colors.white.withValues(alpha: 0.9),
                            shadows: const [
                              Shadow(color: Colors.black38, blurRadius: 4),
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );

    // Card Mode: à¹ƒà¸ªà¹ˆà¸‚à¸­à¸šà¹‚à¸„à¹‰à¸‡à¸¡à¸™à¹à¸¥à¸°à¹€à¸‡à¸²
    if (radius > 0) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: content,
        ),
      );
    }
    return content;
  }

  /// Fallback widget à¸—à¸µà¹ˆà¹à¸ªà¸”à¸‡à¹€à¸¡à¸·à¹ˆà¸­à¸£à¸¹à¸›à¹‚à¸«à¸¥à¸”à¹„à¸¡à¹ˆà¹„à¸”à¹‰
  Widget _buildFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF018051), Color(0xFF019B61)],
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_not_supported_outlined,
                size: 48, color: Colors.white54),
            SizedBox(height: 8),
            Text(
              'à¹„à¸¡à¹ˆà¸žà¸šà¸£à¸¹à¸›à¸ à¸²à¸ž\nà¸•à¸£à¸§à¸ˆà¸ªà¸­à¸š path à¹ƒà¸™ pubspec.yaml',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// ScrollBehavior à¸žà¸´à¹€à¸¨à¸©: à¹€à¸›à¸´à¸”à¹ƒà¸«à¹‰ drag à¸”à¹‰à¸§à¸¢à¹€à¸¡à¸²à¸ªà¹Œà¸šà¸™ Flutter Web à¹„à¸”à¹‰
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _WebMouseDragScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse, // âœ… à¹€à¸›à¸´à¸” mouse drag
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      };
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// à¸›à¸¸à¹ˆà¸¡à¸¥à¸¹à¸à¸¨à¸£à¸ªà¸³à¸«à¸£à¸±à¸šà¹€à¸¥à¸·à¹ˆà¸­à¸™à¸£à¸¹à¸›
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ArrowButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  State<_ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<_ArrowButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit:  (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _isHovering ? 1.0 : 0.85, // à¸¡à¸­à¸‡à¹€à¸«à¹‡à¸™à¸Šà¸±à¸”à¸‚à¸¶à¹‰à¸™
          child: Container(
            padding: const EdgeInsets.all(12), // à¹ƒà¸«à¸à¹ˆà¸‚à¸¶à¹‰à¸™
            decoration: BoxDecoration(
              // à¹€à¸‚à¹‰à¸¡à¸‚à¸¶à¹‰à¸™ à¹à¸¥à¸°à¹€à¸‚à¹‰à¸¡à¸ªà¸¸à¸”à¸•à¸­à¸™ hover
              color: Colors.black.withValues(alpha: _isHovering ? 0.8 : 0.65),
              shape: BoxShape.circle,
              // à¸‚à¸­à¸šà¸‚à¸²à¸§à¸šà¸²à¸‡à¹† à¹ƒà¸«à¹‰à¸›à¸¸à¹ˆà¸¡à¸¥à¸­à¸¢à¹€à¸”à¹ˆà¸™à¸­à¸­à¸à¸¡à¸²
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Icon(
              widget.icon,
              color: Colors.white,
              size: 32, // à¹„à¸­à¸„à¸­à¸™à¹ƒà¸«à¸à¹ˆà¸‚à¸¶à¹‰à¸™
            ),
          ),
        ),
      ),
    );
  }
}
