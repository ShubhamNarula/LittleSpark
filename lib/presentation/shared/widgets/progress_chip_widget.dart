import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ProgressChipWidget extends StatelessWidget {
  final int done;
  final int total;

  const ProgressChipWidget({
    Key? key,
    required this.done,
    required this.total,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(18.0),
      ),
      child: Text(
        "✓ $done/$total",
        style: AppTextStyles.bodySmallBold.copyWith(color: Colors.white),
      ),
    );
  }
}
