import 'package:flutter/material.dart';
import '../../../data/models/letter_model.dart';
import '../../../data/datasources/phonics_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class LetterCardWidget extends StatelessWidget {
  final LetterModel letter;
  final bool isVisited;
  final VoidCallback onTap;

  const LetterCardWidget({
    Key? key,
    required this.letter,
    required this.isVisited,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cardColor = Color(letter.colorHex);
    final phonics = PhonicsData.getByLetter(letter.letter);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16.0),
          border: isVisited
              ? Border.all(color: AppColors.gold, width: 2.5)
              : Border.all(color: Colors.white.withOpacity(0.15), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: cardColor.withOpacity(0.45),
              blurRadius: 8.0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Letter and Emoji content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    letter.letter,
                    style: AppTextStyles.displayMedium.copyWith(
                      fontSize: 34.0,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    letter.emoji,
                    style: const TextStyle(fontSize: 18.0),
                  ),
                  if (phonics != null)
                    Container(
                      margin: const EdgeInsets.only(top: 2.0),
                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 1.0),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: Text(
                        phonics.phonicSound,
                        style: const TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Checkmark overlay for visited items
            if (isVisited)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 18.0,
                  height: 18.0,
                  decoration: const BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 11.0,
                    color: AppColors.bgDark,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
