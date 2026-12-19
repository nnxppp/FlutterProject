import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:example/models/news_item.dart';
import 'package:example/utils/app_colors.dart';
import 'package:example/widgets/news_card.dart';

// ──────────────────────────────────────────────────────────────
/// หน้าแสดงรายละเอียดข่าวสารฉบับเต็ม
// ──────────────────────────────────────────────────────────────
class NewsDetailPage extends StatelessWidget {
  final NewsItem item;

  const NewsDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: kSoftBg,
      appBar: AppBar(
        backgroundColor: const Color(0xFF018051),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'ข่าวสาร',
          style: GoogleFonts.notoSansThai(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 16,
          vertical: 24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Card(
              margin: EdgeInsets.zero,
              color: Colors.white,
              elevation: 2,
              shadowColor: kPrimaryGreen.withValues(alpha: 0.12),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: EdgeInsets.all(isDesktop ? 28 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: GoogleFonts.notoSansThai(
                        fontSize: isDesktop ? 26 : 20,
                        fontWeight: FontWeight.bold,
                        color: kTextGreen,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: kLightGreen, height: 1),
                    const SizedBox(height: 10),
                    Text(
                      'เผยแพร่ : ${item.publishedDate}',
                      style: GoogleFonts.notoSansThai(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: NewsImageSlider(imageUrls: item.imageUrls),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      item.summary,
                      style: GoogleFonts.notoSansThai(
                        fontSize: 15,
                        color: Colors.black87,
                        height: 1.8,
                      ),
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
