import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// Photo Gallery Grid + Lightbox à¸ªà¸³à¸«à¸£à¸±à¸šà¸£à¸¹à¸›à¸›à¸£à¸°à¸Šà¸²à¸ªà¸±à¸¡à¸žà¸±à¸™à¸˜à¹Œ
///
/// âœ… à¹ƒà¸Šà¹‰ Image.network à¹‚à¸”à¸¢à¸Šà¸µà¹‰à¹„à¸›à¸—à¸µà¹ˆ web/images/
/// âœ… à¹„à¸¡à¹ˆà¸•à¹‰à¸­à¸‡ register à¹ƒà¸™ pubspec.yaml
/// âœ… à¹€à¸žà¸´à¹ˆà¸¡à¸£à¸¹à¸›à¹ƒà¸«à¸¡à¹ˆ â†’ à¸§à¸²à¸‡à¹ƒà¸™ web/images/ â†’ Hot Restart à¹€à¸—à¹ˆà¸²à¸™à¸±à¹‰à¸™!
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

/// à¸‚à¹‰à¸­à¸¡à¸¹à¸¥à¸‚à¸­à¸‡à¹à¸•à¹ˆà¸¥à¸°à¸£à¸¹à¸›à¹ƒà¸™à¹à¸à¸¥à¹€à¸¥à¸­à¸£à¸µà¹ˆ
class GalleryItem {
  /// à¸Šà¸·à¹ˆà¸­à¹„à¸Ÿà¸¥à¹Œà¸£à¸¹à¸›à¸ à¸²à¸ž à¹€à¸Šà¹ˆà¸™ 'IMG_8140.jpg'
  /// à¸£à¸¹à¸›à¸ˆà¸°à¸–à¸¹à¸à¹‚à¸«à¸¥à¸”à¸ˆà¸²à¸ `web/images/<fileName>`
  final String fileName;
  final String? caption;

  const GalleryItem({required this.fileName, this.caption});

  /// URL à¸—à¸µà¹ˆà¹ƒà¸Šà¹‰à¹‚à¸«à¸¥à¸”à¸ˆà¸£à¸´à¸‡ (relative path à¸šà¸™ Flutter Web dev server)
  String get imageUrl => 'images/$fileName';
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// Widget à¸«à¸¥à¸±à¸: Grid à¸‚à¸­à¸‡à¸£à¸¹à¸›à¸ à¸²à¸ž
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class PhotoGallery extends StatefulWidget {
  final List<GalleryItem> items;
  final String? title;

  /// à¸ˆà¸³à¸™à¸§à¸™à¸£à¸¹à¸›à¸—à¸µà¹ˆà¹à¸ªà¸”à¸‡à¸•à¸­à¸™à¹à¸£à¸ (à¸à¹ˆà¸­à¸™à¸à¸” "à¸”à¸¹à¸—à¸±à¹‰à¸‡à¸«à¸¡à¸”")
  final int initialVisible;

  const PhotoGallery({
    super.key,
    required this.items,
    this.title,
    this.initialVisible = 8, // à¹à¸ªà¸”à¸‡ 8 à¸£à¸¹à¸›à¹à¸£à¸ (2 à¹à¸–à¸§à¸šà¸™ desktop)
  });

  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final bool isDesktop = w > 900;
        final bool isTablet = w > 600;
        // â”€â”€ à¸¥à¸”à¸„à¸­à¸¥à¸±à¸¡à¸™à¹Œà¸¥à¸‡à¸«à¸™à¹ˆà¸­à¸¢à¹ƒà¸«à¹‰à¸£à¸¹à¸›à¹ƒà¸«à¸à¹ˆà¸‚à¸¶à¹‰à¸™ â”€â”€
        final int crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 2);

        final int visibleCount = _showAll
            ? widget.items.length
            : widget.initialVisible.clamp(0, widget.items.length);
        final bool hasMore = widget.items.length > widget.initialVisible;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // â”€â”€ à¸«à¸±à¸§à¸‚à¹‰à¸­ + à¸ˆà¸³à¸™à¸§à¸™à¸£à¸¹à¸›à¸—à¸±à¹‰à¸‡à¸«à¸¡à¸” â”€â”€
            if (widget.title != null) ...[
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.title!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF018051),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${widget.items.length} à¸£à¸¹à¸›)',
                    style: const TextStyle(fontSize: 13, color: Colors.black45),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // â”€â”€ Grid â”€â”€
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12, // à¹€à¸žà¸´à¹ˆà¸¡ spacing à¹ƒà¸«à¹‰à¹‚à¸›à¸£à¹ˆà¸‡à¸‚à¸¶à¹‰à¸™
                crossAxisSpacing: 12,
                childAspectRatio: 4 / 3,
              ),
              itemCount: visibleCount,
              itemBuilder: (context, index) {
                return _GalleryThumbnail(
                  item: widget.items[index],
                  onTap: () => _openLightbox(context, index),
                );
              },
            ),

            // â”€â”€ à¸›à¸¸à¹ˆà¸¡ à¸”à¸¹à¸—à¸±à¹‰à¸‡à¸«à¸¡à¸” / à¸¢à¹ˆà¸­ â”€â”€
            if (hasMore) ...[
              const SizedBox(height: 16),
              Center(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  icon: Icon(
                    _showAll
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                  ),
                  label: Text(
                    _showAll
                        ? 'à¸¢à¹ˆà¸­à¸£à¸¹à¸›à¸ à¸²à¸ž'
                        : 'à¸”à¸¹à¸ à¸²à¸žà¸—à¸±à¹‰à¸‡à¸«à¸¡à¸” (${widget.items.length} à¸£à¸¹à¸›)',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2E7D32),
                    side: const BorderSide(color: Color(0xFF2E7D32)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  void _openLightbox(BuildContext context, int startIndex) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _LightboxDialog(
        items: widget.items,
        initialIndex: startIndex,
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// Thumbnail Card à¹à¸•à¹ˆà¸¥à¸°à¸£à¸¹à¸›à¹ƒà¸™ Grid
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _GalleryThumbnail extends StatefulWidget {
  final GalleryItem item;
  final VoidCallback onTap;
  const _GalleryThumbnail({required this.item, required this.onTap});

  @override
  State<_GalleryThumbnail> createState() => _GalleryThumbnailState();
}

class _GalleryThumbnailState extends State<_GalleryThumbnail> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withValues(alpha: _isHovering ? 0.25 : 0.08),
                blurRadius: _isHovering ? 16 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          transform: _isHovering
              ? (Matrix4.identity()..scaleByDouble(1.05, 1.05, 1.05, 1.0))
              : Matrix4.identity(),
          transformAlignment: Alignment.center,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // â”€â”€ à¸£à¸¹à¸›à¸ à¸²à¸ž (à¹‚à¸«à¸¥à¸”à¸ˆà¸²à¸ web/images/) â”€â”€
                Image.network(
                  widget.item.imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: const Color(0xFFE8F5E9),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF019B61),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFE8F5E9),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported_outlined,
                            color: Colors.black26, size: 32),
                        SizedBox(height: 4),
                        Text('à¹„à¸¡à¹ˆà¸žà¸šà¸£à¸¹à¸›',
                            style:
                                TextStyle(fontSize: 10, color: Colors.black38)),
                      ],
                    ),
                  ),
                ),

                // â”€â”€ Overlay à¹€à¸¡à¸·à¹ˆà¸­ hover â”€â”€
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: _isHovering ? 1.0 : 0.0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.6),
                        ],
                        stops: const [0.4, 1.0],
                      ),
                    ),
                    child: const Align(
                      alignment: Alignment.center,
                      child: Icon(Icons.zoom_in_rounded,
                          color: Colors.white, size: 36),
                    ),
                  ),
                ),

                // â”€â”€ Caption (à¸–à¹‰à¸²à¸¡à¸µ) â”€â”€
                if (widget.item.caption != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _isHovering ? 1.0 : 0.0,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                        child: Text(
                          widget.item.caption!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 4)
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
/// Lightbox Dialog: à¸”à¸¹à¸£à¸¹à¸›à¹€à¸•à¹‡à¸¡à¸ˆà¸­ + à¹€à¸¥à¸·à¹ˆà¸­à¸™à¸‹à¹‰à¸²à¸¢/à¸‚à¸§à¸² + à¸›à¸´à¸”
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _LightboxDialog extends StatefulWidget {
  final List<GalleryItem> items;
  final int initialIndex;
  const _LightboxDialog({required this.items, required this.initialIndex});

  @override
  State<_LightboxDialog> createState() => _LightboxDialogState();
}

class _LightboxDialogState extends State<_LightboxDialog> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.items.length) return;
    _pageController.animateToPage(index,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            _goTo(_currentIndex - 1);
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            _goTo(_currentIndex + 1);
          }
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Stack(
            children: [
              // â”€â”€ PageView à¸£à¸¹à¸›à¸«à¸¥à¸±à¸ â”€â”€
              PageView.builder(
                controller: _pageController,
                itemCount: widget.items.length,
                onPageChanged: (i) => setState(() => _currentIndex = i),
                itemBuilder: (context, index) {
                  final item = widget.items[index];
                  return GestureDetector(
                    onTap: () {},
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                item.imageUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.black26,
                                  child: const Icon(Icons.broken_image,
                                      color: Colors.white54, size: 64),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.caption ??
                                '${index + 1} / ${widget.items.length}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              shadows: [
                                Shadow(color: Colors.black, blurRadius: 4)
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // â”€â”€ à¸›à¸¸à¹ˆà¸¡à¸›à¸´à¸” â”€â”€
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 32),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.5),
                    shape: const CircleBorder(),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),

              // â”€â”€ à¸¥à¸¹à¸à¸¨à¸£à¸‹à¹‰à¸²à¸¢ â”€â”€
              if (_currentIndex > 0)
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                      child: _LightboxArrow(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => _goTo(_currentIndex - 1),
                  )),
                ),

              // â”€â”€ à¸¥à¸¹à¸à¸¨à¸£à¸‚à¸§à¸² â”€â”€
              if (_currentIndex < widget.items.length - 1)
                Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                      child: _LightboxArrow(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => _goTo(_currentIndex + 1),
                  )),
                ),

              // â”€â”€ Dot indicator â”€â”€
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.items.length > 10 ? 0 : widget.items.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentIndex == i ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color:
                            _currentIndex == i ? Colors.white : Colors.white38,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// â”€â”€ à¸›à¸¸à¹ˆà¸¡à¸¥à¸¹à¸à¸¨à¸£à¹ƒà¸™ Lightbox â”€â”€
class _LightboxArrow extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _LightboxArrow({required this.icon, required this.onTap});

  @override
  State<_LightboxArrow> createState() => _LightboxArrowState();
}

class _LightboxArrowState extends State<_LightboxArrow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: _hover ? 1.0 : 0.75,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: _hover ? 0.75 : 0.5),
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Icon(widget.icon, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
