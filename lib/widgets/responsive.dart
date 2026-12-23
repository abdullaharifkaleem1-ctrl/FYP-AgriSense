import 'package:flutter/material.dart';

import '../theme.dart';

/// Keeps layouts safe on every screen:
/// * system font scaling is clamped so large-text settings cannot overflow
///   the carefully sized glass cards;
/// * on tablets / desktop / web the app is centred in a phone-width column and
///   MediaQuery reports that width, so screens that size themselves from
///   `MediaQuery.sizeOf` stay proportional.
class ResponsiveFrame extends StatelessWidget {
  const ResponsiveFrame({super.key, required this.child});
  final Widget child;

  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final scaler = mq.textScaler.clamp(
      minScaleFactor: 0.9,
      maxScaleFactor: 1.2,
    );
    if (mq.size.width <= maxWidth) {
      return MediaQuery(
        data: mq.copyWith(textScaler: scaler),
        child: child,
      );
    }
    return ColoredBox(
      color: AppColors.bg,
      child: Center(
        child: ClipRect(
          child: SizedBox(
            width: maxWidth,
            child: MediaQuery(
              data: mq.copyWith(
                size: Size(maxWidth, mq.size.height),
                textScaler: scaler,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
