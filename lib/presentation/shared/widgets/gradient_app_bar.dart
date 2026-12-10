import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_theme.dart';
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
      Get.offAllNamed(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final topColor = gradient.isNotEmpty ? gradient.first : Theme.of(context).primaryColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.statusBarStyleForColor(topColor),
      child: Container(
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
            color: gradient[0].withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back Button / Left Spacer
          SizedBox(
            width: showLeading ? 54.0 : 12.0,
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
                            color: Colors.white.withOpacity(0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 22.0,
                      fontWeight: FontWeight.normal,
                      letterSpacing: 0.4,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 2),
                          blurRadius: 4.0,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                ),
              ),
            ),
          ),
          
          // Trailing Action Widget / Right Spacer
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: showLeading ? 54.0 : 12.0,
              maxWidth: 96.0,
            ),
            child: trailing != null
                ? Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: trailing!,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    ),
    );
  }
}
