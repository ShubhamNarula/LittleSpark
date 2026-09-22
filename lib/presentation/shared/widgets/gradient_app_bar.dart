import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import 'bouncy_button.dart';

class GradientAppBar extends StatelessWidget {
  final String title;
  final List<Color> gradient;
  final Widget? trailing;
  final bool showLeading;
  final VoidCallback? onLeadingPressed;

  GradientAppBar({
    Key? key,
    required this.title,
    required this.gradient,
    this.trailing,
    this.showLeading = true,
    this.onLeadingPressed,
  }) : super(key: key);

  void _handleBack(BuildContext context) {
    HapticUtil.light();
    try {
      if (Get.isRegistered<AudioService>()) {
        AudioService.to.playTap();
      }
    } catch (_) {}

    if (onLeadingPressed != null) {
      onLeadingPressed!();
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Get.offAllNamed(AppRoutes.mainNav);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final bool isLight = gradient.isNotEmpty &&
        ThemeData.estimateBrightnessForColor(gradient.first) == Brightness.light;
    final Color foregroundColor = isLight ? AppColors.textPrimary : Colors.white;
    final Color buttonBg = isLight ? Colors.black.withOpacity(0.08) : Colors.white.withOpacity(0.25);
    
    return Container(
      height: 100.0 + statusBarHeight,
      padding: EdgeInsets.only(
        top: statusBarHeight + 8.0,
        bottom: 12.0,
        left: 16.0,
        right: 16.0,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28.0),
          bottomRight: Radius.circular(28.0),
        ),
        boxShadow: [
          BoxShadow(
            color: (gradient.isNotEmpty ? gradient[0] : Colors.black).withOpacity(isLight ? 0.08 : 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back Button / Left Spacer
          SizedBox(
            width: 72.0,
            child: showLeading
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: BouncyButton(
                        onTap: () => _handleBack(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: buttonBg,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: foregroundColor,
                              size: 20.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          
          // Title
          Expanded(
            child: Center(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'FredokaOne',
                  fontSize: 22.0,
                  fontWeight: FontWeight.normal,
                  letterSpacing: 0.5,
                  color: foregroundColor,
                  shadows: isLight
                      ? null
                      : const [
                          Shadow(
                            color: Colors.black26,
                            offset: Offset(0, 2),
                            blurRadius: 4.0,
                          ),
                        ],
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          
          // Trailing Action Widget / Right Spacer
          SizedBox(
            width: 72.0,
            child: trailing != null
                ? Align(
                    alignment: Alignment.centerRight,
                    child: trailing!,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
