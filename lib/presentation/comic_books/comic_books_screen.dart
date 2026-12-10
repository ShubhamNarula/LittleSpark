import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/comic_books_data.dart';
import '../../data/models/comic_book_model.dart';
import '../../services/audio_service.dart';
import '../shared/widgets/ad_banner_widget.dart';
import '../shared/widgets/bouncy_tap_widget.dart';
import '../shared/widgets/magical_living_background.dart';
import 'comic_book_reader_screen.dart';

class ComicBooksScreen extends StatefulWidget {
  const ComicBooksScreen({super.key});

  @override
  State<ComicBooksScreen> createState() => _ComicBooksScreenState();
}

class _ComicBooksScreenState extends State<ComicBooksScreen> {
  String _selectedCategory = 'All';
  bool _isHindi = false;

  final List<String> _categories = ['All', 'Panchatantra', 'Moral Tale', 'Adventure', 'Fantasy'];
  final Map<String, GlobalKey> _catKeys = {};

  void _scrollToCategory(String cat) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _catKeys[cat]?.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOutCubic,
          alignment: 0.5,
        );
      }
    });
  }

  void _openBook(BilingualBookModel book) {
    HapticUtil.medium();
    if (Get.isRegistered<AudioService>()) {
      AudioService.to.playTap();
    }
    Get.to(
      () => ComicBookReaderScreen(book: book),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredBooks = _selectedCategory == 'All'
        ? ComicBooksData.books
        : ComicBooksData.books.where((b) => b.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Top Bar ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticUtil.light();
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 44.0,
                        height: 44.0,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: AppColors.cardBorder, width: 1.0),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0A000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.textPrimary,
                          size: 20.0,
                        ),
                      ),
                    ),
                    Text(
                      _isHindi ? "कहानी की किताबें 📖" : "Comic Books 📖",
                      style: AppTextStyles.headingMedium.copyWith(
                        fontSize: 19.0,
                        color: Colors.white,
                      ),
                    ),
                  // Language Switcher
                  GestureDetector(
                    onTap: () {
                      HapticUtil.selection();
                      setState(() => _isHindi = !_isHindi);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.0),
                      ),
                      child: Text(
                        _isHindi ? "हिन्दी 🇮🇳" : "Eng 🇬🇧",
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12.0,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6.0),

            // ── Hero Banner ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x338B5CF6),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Text("📚", style: TextStyle(fontSize: 36.0)),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isHindi ? "3D जादुई किताबें ✨" : "3D Page-Flip Books ✨",
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 17.0,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            _isHindi
                                ? "असली किताब की तरह पन्ने पलटें और मज़ा लें!"
                                : "Turn pages with real 3D mesh curls & listen!",
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12.0),

            // ── Category Filter Pills ──────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: _categories.map((cat) {
                  final active = _selectedCategory == cat;
                  final catKey = _catKeys.putIfAbsent(cat, () => GlobalKey());
                  return GestureDetector(
                    key: catKey,
                    onTap: () {
                      HapticUtil.light();
                      setState(() => _selectedCategory = cat);
                      _scrollToCategory(cat);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 8.0),
                      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: active ? AppColors.gold : Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(
                          color: active ? Colors.white : AppColors.cardBorder,
                          width: active ? 2.0 : 1.2,
                        ),
                        boxShadow: active
                            ? const [
                                BoxShadow(
                                  color: Color(0x55FFD13B),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                )
                              ]
                            : AppColors.softShadow,
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13.0,
                          fontWeight: active ? FontWeight.w900 : FontWeight.w700,
                          color: active ? AppColors.textPrimary : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12.0),

            // ── Book List ──────────────────────────────────────────
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                itemCount: filteredBooks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                itemBuilder: (context, index) {
                  final book = filteredBooks[index];
                  return _buildBookCard(book)
                      .animate(delay: (index * 60).ms)
                      .slideY(begin: 0.15, duration: 250.ms)
                      .fadeIn(duration: 250.ms);
                },
              ),
            ),

            // ── AdMob Banner Docked at Bottom ──────────────────────
            const AdBannerWidget(
              margin: EdgeInsets.only(top: 2.0, bottom: 4.0),
            ),
          ],
        ),
      ),
    ),
  );
  }

  Widget _buildBookCard(BilingualBookModel book) {
    final title = book.title(_isHindi);
    final subtitle = book.subtitle(_isHindi);

    return BouncyTapWidget(
      onTap: () => _openBook(book),
      child: Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.0),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
          boxShadow: AppColors.clayShadow,
        ),
        child: Row(
          children: [
            // 3D Hardcover Book Preview with Spine
            Container(
              width: 74.0,
              height: 94.0,
              decoration: BoxDecoration(
                color: book.coverColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(14.0),
                  bottomRight: Radius.circular(14.0),
                  topLeft: Radius.circular(4.0),
                  bottomLeft: Radius.circular(4.0),
                ),
                border: Border.all(color: book.accentColor.withValues(alpha: 0.4), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x24000000),
                    blurRadius: 10,
                    offset: Offset(4, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Spine crease
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 8.0,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black26, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      book.coverEmoji,
                      style: const TextStyle(fontSize: 38.0),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16.0),

            // Book Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                    decoration: BoxDecoration(
                      color: book.coverColor,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      book.category,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: book.accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 16.0,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    children: [
                      const Icon(Icons.auto_stories_rounded, size: 14.0, color: AppColors.textMuted),
                      const SizedBox(width: 4.0),
                      Text(
                        _isHindi
                            ? "${book.pages.length} पन्ने • 3D पेज फ्लिप"
                            : "${book.pages.length} Pages • 3D Page Flip",
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Open Arrow
            Container(
              width: 38.0,
              height: 38.0,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x337C5CFC),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 18.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
