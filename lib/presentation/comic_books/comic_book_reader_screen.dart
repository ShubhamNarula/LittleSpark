import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/comic_book_model.dart';
import '../../services/ad_service.dart';
import '../../services/audio_service.dart';
import '../../services/progress_service.dart';
import '../../services/tts_service.dart';

/// Single-page realistic 3D Book Reader with page curl & flip animation.
/// Shows exactly 1 page at a time with full-width illustrations and bilingual narration.
class ComicBookReaderScreen extends StatefulWidget {
  final BilingualBookModel book;

  const ComicBookReaderScreen({super.key, required this.book});

  @override
  State<ComicBookReaderScreen> createState() => _ComicBookReaderScreenState();
}

class _ComicBookReaderScreenState extends State<ComicBookReaderScreen>
    with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  bool _isHindi = false;
  bool _isSpeaking = false;

  // Page-turn animation controls
  late AnimationController _turnController;
  late Animation<double> _turnAnimation;
  bool _isTurningForward = true;
  bool _isDragging = false;
  double _dragStartX = 0.0;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));

    _turnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _turnAnimation = CurvedAnimation(
      parent: _turnController,
      curve: Curves.easeInOutCubic,
    );

    _turnController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          if (_isTurningForward) {
            if (_currentPage < widget.book.pages.length - 1) {
              _currentPage++;
            }
          } else {
            if (_currentPage > 0) {
              _currentPage--;
            }
          }
          _turnController.reset();
        });
        _speakCurrentPage();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakCurrentPage();
    });
  }

  @override
  void dispose() {
    _turnController.dispose();
    _confettiController.dispose();
    try {
      if (Get.isRegistered<TtsService>()) {
        Get.find<TtsService>().stop();
      }
    } catch (_) {}
    super.dispose();
  }

  void _speakCurrentPage() {
    if (!Get.isRegistered<TtsService>()) return;
    if (_currentPage >= widget.book.pages.length) return;

    final page = widget.book.pages[_currentPage];
    final title = page.title(_isHindi);
    final dialogue = page.dialogue(_isHindi);
    final story = page.story(_isHindi);

    final textToSpeak = _isHindi
        ? "$title। $dialogue। $story"
        : "$title. $dialogue. $story";

    setState(() => _isSpeaking = true);
    Get.find<TtsService>().speak(
      textToSpeak,
      languageCode: _isHindi ? 'hi-IN' : 'en-US',
    );

    Future.delayed(Duration(milliseconds: (textToSpeak.length * 75).clamp(2500, 8000)), () {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  void _turnToNextPage() {
    if (_turnController.isAnimating) return;
    if (_currentPage >= widget.book.pages.length - 1) {
      _finishBook();
      return;
    }

    HapticUtil.selection();
    if (Get.isRegistered<AudioService>()) {
      AudioService.to.playTap();
    }

    setState(() {
      _isTurningForward = true;
    });
    _turnController.forward(from: 0.0);
  }

  void _turnToPrevPage() {
    if (_turnController.isAnimating) return;
    if (_currentPage <= 0) return;

    HapticUtil.selection();
    if (Get.isRegistered<AudioService>()) {
      AudioService.to.playTap();
    }

    setState(() {
      _isTurningForward = false;
    });
    _turnController.forward(from: 0.0);
  }

  void _handleHorizontalDragStart(DragStartDetails details) {
    if (_turnController.isAnimating) return;
    _isDragging = true;
    _dragStartX = details.localPosition.dx;
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details, double bookWidth) {
    if (!_isDragging || bookWidth <= 0) return;

    final dx = details.localPosition.dx - _dragStartX;
    if (dx < 0 && _currentPage < widget.book.pages.length - 1) {
      // Swiping left -> Turn forward
      if (!_isTurningForward) {
        setState(() => _isTurningForward = true);
      }
      final progress = (-dx / bookWidth).clamp(0.0, 1.0);
      _turnController.value = progress;
    } else if (dx > 0 && _currentPage > 0) {
      // Swiping right -> Turn backward
      if (_isTurningForward) {
        setState(() => _isTurningForward = false);
      }
      final progress = (dx / bookWidth).clamp(0.0, 1.0);
      _turnController.value = progress;
    }
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;

    final velocity = details.primaryVelocity ?? 0.0;
    final value = _turnController.value;

    if (value > 0.3 || velocity.abs() > 400.0) {
      // Commit page turn
      _turnController.forward(from: value);
    } else {
      // Spring back
      _turnController.reverse(from: value);
    }
  }

  void _finishBook() {
    HapticUtil.medium();
    _confettiController.play();
    if (Get.isRegistered<AudioService>()) {
      AudioService.to.playStar();
    }
    if (Get.isRegistered<ProgressService>()) {
      ProgressService.to.addXP(30);
      ProgressService.to.addCoins(20);
      ProgressService.to.addStar();
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        title: Text(
          _isHindi ? "🎉 कहानी पूरी हुई! 🎉" : "🎉 Story Complete! 🎉",
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'FredokaOne',
            fontSize: 22.0,
            color: AppColors.primary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("📖 ⭐ 🏆", style: TextStyle(fontSize: 48.0)),
            const SizedBox(height: 12.0),
            Text(
              _isHindi
                  ? "आपने '${widget.book.titleHi}' पढ़ ली!\nकमाए +30 XP, +20 सिक्के & +1 स्टार! 🌟"
                  : "You read '${widget.book.titleEn}'!\nEarned +30 XP, +20 Coins & +1 Star! 🌟",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 15.0,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
                if (Get.isRegistered<AdService>()) {
                  AdService.to.showInterstitialAd();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 12.0),
              ),
              child: Text(
                _isHindi ? "शानदार! 🚀" : "Awesome! 🚀",
                style: const TextStyle(
                  fontFamily: 'FredokaOne',
                  fontSize: 16.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = widget.book.pages.length;
    final isLastPage = _currentPage >= totalPages - 1;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.magicalPurpleGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.35, 0.70, 1.0],
          ),
        ),
        child: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ── Top Navigation & Language Toggle ──────────────────
                _buildTopBar(),

                // ── 1 Single Page Book with 3D Page Curl Animation ────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          onHorizontalDragStart: _handleHorizontalDragStart,
                          onHorizontalDragUpdate: (d) =>
                              _handleHorizontalDragUpdate(d, constraints.maxWidth),
                          onHorizontalDragEnd: _handleHorizontalDragEnd,
                          child: _buildBookContainer(constraints),
                        );
                      },
                    ),
                  ),
                ),

                // ── Bottom Page Controls (Single Page 1 of N) ─────────
                _buildBottomControls(isLastPage, totalPages),
              ],
            ),
          ),

          // Confetti celebration
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 35,
              gravity: 0.25,
            ),
          ),
        ],
      ),
    ),
  );
}

  // ── Top Bar ────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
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
                size: 18.0,
              ),
            ),
          ),

          // Bilingual Toggle (English 🇬🇧 / हिन्दी 🇮🇳)
          Container(
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22.0),
              border: Border.all(color: AppColors.cardBorder, width: 1.0),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLangChip("English", !_isHindi, () {
                  HapticUtil.selection();
                  setState(() => _isHindi = false);
                  _speakCurrentPage();
                }),
                _buildLangChip("हिन्दी", _isHindi, () {
                  HapticUtil.selection();
                  setState(() => _isHindi = true);
                  _speakCurrentPage();
                }),
              ],
            ),
          ),

          // Read Aloud (TTS) Button
          GestureDetector(
            onTap: _speakCurrentPage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 44.0,
              height: 44.0,
              decoration: BoxDecoration(
                color: _isSpeaking ? AppColors.mintAccent : Colors.white,
                borderRadius: BorderRadius.circular(14.0),
                border: Border.all(
                  color: _isSpeaking ? AppColors.mintAccent : AppColors.cardBorder,
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _isSpeaking
                        ? AppColors.mintAccent.withValues(alpha: 0.35)
                        : const Color(0x0A000000),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                _isSpeaking ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                color: _isSpeaking ? Colors.white : AppColors.textPrimary,
                size: 22.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLangChip(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 7.0),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(18.0),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  // ── Physical Book Container Frame ──────────────────────────────────
  Widget _buildBookContainer(BoxConstraints constraints) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F7C5CFC),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // ── The Book Page Surface (Single-Page View & Turn Animation) ──
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _turnAnimation,
              builder: (context, _) {
                final t = _turnAnimation.value;

                if (t == 0.0) {
                  // Static idle state: single page
                  return _buildSinglePage(
                    widget.book.pages[_currentPage],
                    _currentPage,
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                }

                // Page turn in progress
                return _buildAnimatedPageFlip(
                  t,
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
              },
            ),
          ),

          // ── Left Spine Binding Accent (Authentic Book Look) ─────────
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 14.0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF5A36E8),
                    Color(0xFF7C5CFC),
                    Color(0xFF4C27D6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.horizontal(left: Radius.circular(24.0)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  8,
                  (index) => Container(
                    width: 3.5,
                    height: 3.5,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFE082), // Golden book stitching dots
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Spine Crease Shadow Gradient ───────────────────────────
          Positioned(
            left: 14.0,
            top: 0,
            bottom: 0,
            width: 18.0,
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0x33000000),
                      Color(0x0F000000),
                      Colors.transparent,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
          ),

          // ── Right Page-Edges Effect (Pages stacked underneath) ─────
          Positioned(
            right: 0,
            top: 12.0,
            bottom: 12.0,
            width: 4.0,
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0x1F000000),
                      Color(0x33000000),
                    ],
                  ),
                  borderRadius: BorderRadius.horizontal(right: Radius.circular(20.0)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Animated 3D Page Turn with Cylinder Curl & Dynamic Shadow ──────
  Widget _buildAnimatedPageFlip(double t, double width, double height) {
    final int topPageIndex;
    final int bottomPageIndex;
    final double curlProgress;

    if (_isTurningForward) {
      // Forward turn: current page curls away to reveal next page
      topPageIndex = _currentPage;
      bottomPageIndex = math.min(_currentPage + 1, widget.book.pages.length - 1);
      curlProgress = t; // 0.0 -> 1.0 (right to left)
    } else {
      // Backward turn: previous page curls back over current page
      topPageIndex = math.max(_currentPage - 1, 0);
      bottomPageIndex = _currentPage;
      curlProgress = 1.0 - t; // 1.0 -> 0.0 (left to right)
    }

    final foldX = width * (1.0 - curlProgress);
    final curlWidth = (width * 0.16).clamp(24.0, 52.0) * math.sin(curlProgress * math.pi);

    return Stack(
      children: [
        // 1. Revealed Bottom Page (Next Page)
        Positioned.fill(
          child: _buildSinglePage(
            widget.book.pages[bottomPageIndex],
            bottomPageIndex,
            width,
            height,
          ),
        ),

        // 2. Cast Shadow on Revealed Page
        if (curlProgress > 0.05 && curlProgress < 0.95)
          Positioned(
            left: foldX,
            top: 0,
            bottom: 0,
            width: (width * 0.22).clamp(20.0, 70.0),
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(
                        alpha: (0.36 * math.sin(curlProgress * math.pi)).clamp(0.0, 0.4),
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

        // 3. Top Page clipped up to the curl line
        Positioned.fill(
          child: ClipPath(
            clipper: _PageCurlClipper(foldX: foldX, curlWidth: curlWidth),
            child: Stack(
              children: [
                _buildSinglePage(
                  widget.book.pages[topPageIndex],
                  topPageIndex,
                  width,
                  height,
                ),
                // Inner crease shadow along the curl fold
                Positioned(
                  left: (foldX - curlWidth * 1.5).clamp(0.0, width),
                  top: 0,
                  bottom: 0,
                  width: curlWidth * 1.5,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(
                              alpha: (0.28 * math.sin(curlProgress * math.pi)).clamp(0.0, 0.35),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 4. Curled Paper Cylinder with Specular Light Crest
        if (curlWidth > 2.0)
          Positioned(
            left: (foldX - curlWidth).clamp(0.0, width),
            top: 0,
            bottom: 0,
            width: curlWidth * 2.0,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.18),
                      const Color(0xFFF7F2E7), // Paper underside
                      Colors.white.withValues(alpha: 0.90), // Specular light highlight!
                      const Color(0xFFECE4D5),
                      Colors.black.withValues(alpha: 0.22),
                    ],
                    stops: const [0.0, 0.28, 0.52, 0.78, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(3, 0),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── 1 Single Page Full View (Child Perspective) ────────────────────
  Widget _buildSinglePage(StoryPage page, int pageIndex, double width, double height) {
    final title = page.title(_isHindi);
    final dialogue = page.dialogue(_isHindi);
    final story = page.story(_isHindi);

    return Container(
      color: page.pageBg,
      padding: const EdgeInsets.only(left: 28.0, right: 20.0, top: 16.0, bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Page Number Badge & Category ─────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: const Color(0x1F000000), width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("📖 ", style: TextStyle(fontSize: 12.0)),
                    Text(
                      _isHindi
                          ? "पृष्ठ ${page.pageNumber} / ${widget.book.pages.length}"
                          : "Page ${page.pageNumber} of ${widget.book.pages.length}",
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: widget.book.coverColor.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Text(
                  widget.book.category,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11.0,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),

          // ── Scene Title ──────────────────────────────────────────
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'FredokaOne',
              fontSize: 19.0,
              color: AppColors.textPrimary,
              letterSpacing: 0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10.0),

          // ── Large Comic Illustration Card ────────────────────────
          Expanded(
            flex: 6,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22.0),
                border: Border.all(color: const Color(0x14000000), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Scenic emojis
                  Positioned(
                    top: 12.0,
                    right: 16.0,
                    child: Text(
                      page.sceneryEmoji,
                      style: const TextStyle(fontSize: 26.0),
                    ),
                  ),

                  // Giant Character Mascot
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 40.0),
                      child: Text(
                        page.characterEmoji,
                        style: const TextStyle(fontSize: 82.0),
                      ),
                    ),
                  ),

                  // Comic Dialogue Speech Bubble
                  Positioned(
                    bottom: 12.0,
                    left: 14.0,
                    right: 14.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: AppColors.pastelYellow,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: const Color(0x26000000), width: 1.2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        dialogue,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'FredokaOne',
                          fontSize: 13.0,
                          height: 1.25,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12.0),

          // ── Story Narration Text ─────────────────────────────────
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(18.0),
                border: Border.all(color: const Color(0x0F000000), width: 1.0),
              ),
              alignment: Alignment.center,
              child: SingleChildScrollView(
                child: Text(
                  story,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 15.0,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2D3748),
                  ),
                ),
              ),
            ),
          ),

          // ── Turn Page Hint ───────────────────────────────────────
          const SizedBox(height: 6.0),
          Center(
            child: Text(
              _isHindi ? "पन्ना पलटने के लिए स्वाइप करें या 'अगला' दबाएं ➜" : "Swipe or tap Next to turn ➜",
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom Controls ────────────────────────────────────────────────
  Widget _buildBottomControls(bool isLastPage, int totalPages) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Page Button
          ElevatedButton(
            onPressed: _currentPage > 0 ? _turnToPrevPage : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              disabledBackgroundColor: Colors.white54,
              disabledForegroundColor: Colors.black26,
              elevation: _currentPage > 0 ? 3 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18.0),
                side: BorderSide(
                  color: _currentPage > 0 ? AppColors.cardBorder : Colors.transparent,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back_rounded, size: 18.0),
                const SizedBox(width: 4.0),
                Text(
                  _isHindi ? "पिछला" : "Prev",
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 14.0,
                  ),
                ),
              ],
            ),
          ),

          // Animated Page Dots Indicator
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(totalPages, (index) {
              final isCurrent = index == _currentPage;
              final isDone = index < _currentPage;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                width: isCurrent ? 20.0 : 7.0,
                height: 7.0,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppColors.primary
                      : isDone
                          ? AppColors.mintAccent
                          : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(4.0),
                ),
              );
            }),
          ),

          // Next / Finish Button
          ElevatedButton(
            onPressed: isLastPage ? _finishBook : _turnToNextPage,
            style: ElevatedButton.styleFrom(
              backgroundColor: isLastPage ? AppColors.mintAccent : AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: (isLastPage ? AppColors.mintAccent : AppColors.primary).withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.0)),
              padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 12.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isLastPage
                      ? (_isHindi ? "समाप्त 🌟" : "Finish 🌟")
                      : (_isHindi ? "अगला" : "Next"),
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 14.0,
                  ),
                ),
                if (!isLastPage) ...[
                  const SizedBox(width: 4.0),
                  const Icon(Icons.arrow_forward_rounded, size: 18.0),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Clipper for curved page curl edge.
class _PageCurlClipper extends CustomClipper<Path> {
  final double foldX;
  final double curlWidth;

  const _PageCurlClipper({required this.foldX, required this.curlWidth});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(foldX, 0);

    // Natural page curvature arc in the middle
    final arcBuldge = (curlWidth * 0.4).clamp(0.0, 16.0);
    path.quadraticBezierTo(
      foldX - arcBuldge,
      size.height / 2,
      foldX,
      size.height,
    );

    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_PageCurlClipper oldClipper) =>
      oldClipper.foldX != foldX || oldClipper.curlWidth != curlWidth;
}
