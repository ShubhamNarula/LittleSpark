import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.0),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x187C5CFC),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_rounded, "Home", "🏠"),
          _buildNavItem(1, Icons.school_rounded, "Learn", "📚"),
          _buildNavItem(2, Icons.sports_esports_rounded, "Games", "🎮"),
          _buildNavItem(3, Icons.palette_rounded, "Stickers", "🎨"),
          _buildNavItem(4, Icons.person_rounded, "Profile", "👦"),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, String activeEmoji) {
    final bool isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          HapticUtil.selection();
          AudioService.to.playPop();
          onTap(index);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 14.0 : 10.0,
          vertical: 6.0,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.pastelLavender : Colors.transparent,
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x1F7C5CFC),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
              : const [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Icon with playful bounce when selected
            AnimatedScale(
              scale: isSelected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.elasticOut,
              child: isSelected
                  ? Text(
                      activeEmoji,
                      style: const TextStyle(fontSize: 22.0),
                    )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(begin: 0, end: -2, duration: 800.ms, curve: Curves.easeInOut)
                  : Icon(
                      icon,
                      size: 22.0,
                      color: AppColors.textMuted,
                    ),
            ),
            const SizedBox(height: 2.0),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11.0,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textMuted,
              ),
            ),
            // Tiny glowing dot underneath active tab
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 2.0),
                width: 4.0,
                height: 4.0,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              )
                  .animate()
                  .scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 200.ms),
          ],
        ),
      ),
    );
  }
}
