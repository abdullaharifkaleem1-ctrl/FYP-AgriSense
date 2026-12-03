import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme.dart';

class AuroraBackground extends StatefulWidget {
  const AuroraBackground({
    super.key,
    required this.child,
    this.tomatoTop = 250,
    this.orangeBottom = 90,
    this.showFruits = true,
  });

  final Widget child;
  final double tomatoTop;
  final double orangeBottom;
  final bool showFruits;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B3D1E), Color(0xFF05180D), Color(0xFF031009)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) {
          final t = _c.value * 2 * math.pi;
          return Stack(
            children: [
              Positioned(
                  right: -110 + 40 * math.sin(t),
                  top: 40 + 30 * math.cos(t),
                  child: const _Glow(size: 300, color: Color(0x887CE23B))),
              Positioned(
                  left: -150 + 40 * math.cos(t),
                  bottom: 30 + 30 * math.sin(t),
                  child: const _Glow(size: 340, color: Color(0x881FB34A))),
              Positioned(
                  left: 40 + 30 * math.sin(t + 1),
                  top: 280 + 30 * math.cos(t + 2),
                  child: const _Glow(size: 220, color: Color(0x33FFC85C))),
              if (widget.showFruits) ...[
                Positioned(
                  right: 8,
                  top: widget.tomatoTop + 8 * math.sin(t),
                  child: const _Fruit(size: 96, light: Color(0xFFFF8A6B), dark: Color(0xFFC2321F)),
                ),
                Positioned(
                  left: 4,
                  bottom: widget.orangeBottom + 8 * math.cos(t),
                  child: const _Fruit(size: 80, light: Color(0xFFFFC85C), dark: Color(0xFFF29A1F)),
                ),
              ],
              child!,
            ],
          );
        },
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
        ),
      );
}

class _Fruit extends StatelessWidget {
  const _Fruit({required this.size, required this.light, required this.dark});
  final double size;
  final Color light, dark;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.4),
            radius: 0.9,
            colors: [light, dark],
          ),
        ),
      );
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = 34,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 40, offset: Offset(0, 20))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: Stack(
            children: [
              Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: r,
                  border: Border.all(color: const Color(0x59FFFFFF)),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0x2EFFFFFF), Color(0x0DFFFFFF), Color(0x1AFFFFFF)],
                  ),
                ),
                child: child,
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(-0.9, -1),
                        radius: 1.1,
                        colors: [Colors.white.withAlpha(60), Colors.white.withAlpha(0)],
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

class GlassField extends StatefulWidget {
  const GlassField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.validator,
    this.icon,
  });

  final IconData? icon;
  final String label, hint;
  final TextEditingController? controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  State<GlassField> createState() => _GlassFieldState();
}

class _GlassFieldState extends State<GlassField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0x47FFFFFF)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted)),
          const SizedBox(height: 6),
          TextFormField(
            controller: widget.controller,
            obscureText: widget.isPassword && _hidden,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.icon == null ? null : Icon(widget.icon, size: 20, color: AppColors.muted),
              hintStyle: const TextStyle(color: AppColors.hint),
              filled: true,
              fillColor: const Color(0x1AFFFFFF),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: const BorderSide(color: AppColors.lime, width: 2),
              ),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      tooltip: _hidden ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.muted,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class GlowButton extends StatelessWidget {
  const GlowButton({super.key, required this.label, required this.onPressed, this.loading = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(16);
    return Container(
      height: 54,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFAAFF64), Color(0xFF28BE50)],
        ),
        boxShadow: const [BoxShadow(color: Color(0x7346DC5A), blurRadius: 28, offset: Offset(0, 12))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: loading ? null : onPressed,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF032410)),
                  )
                : Text(
                    label,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF032410),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class GlassButton extends StatelessWidget {
  const GlassButton({super.key, required this.child, required this.onPressed, this.height = 52});
  final Widget child;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(16);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: const Color(0x17FFFFFF),
          child: InkWell(
            onTap: onPressed,
            child: Container(
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: r,
                border: Border.all(color: const Color(0x4DFFFFFF)),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Extra widgets
// ---------------------------------------------------------------------------

Color conditionColor(String c) {
  switch (c) {
    case 'Fresh':
    case 'Good':
      return AppColors.lime;
    case 'Ripe':
      return const Color(0xFFFFC85C);
    default: // Overripe, Visible Defect
      return const Color(0xFFFF8A6B);
  }
}

/// Fades and slides its child up when first shown. Use [delay] to stagger.
class FadeSlide extends StatelessWidget {
  const FadeSlide({super.key, required this.child, this.delay = 0, this.dy = 22});
  final Widget child;
  final int delay; // milliseconds
  final double dy;

  @override
  Widget build(BuildContext context) {
    final total = 550 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, dy * (1 - v)), child: child),
      ),
    );
  }
}

/// Round glass badge with a glowing icon, used as the app logo.
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, this.size = 76, this.icon = Icons.eco_rounded});
  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: AppColors.lime.withAlpha(90), blurRadius: size * 0.5, spreadRadius: 1),
          ],
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x73FFFFFF), width: 1.2),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x5CBEFF78), Color(0x1A1FB34A)],
                ),
              ),
              child: Icon(icon, size: size * 0.5, color: const Color(0xFFD6FBB0)),
            ),
          ),
        ),
      );
}

/// Big glowing glass orb that holds an emoji (onboarding illustrations).
class EmojiOrb extends StatelessWidget {
  const EmojiOrb(this.emoji, {super.key, this.size = 128});
  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.lime.withAlpha(70), blurRadius: 50)],
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x66FFFFFF)),
                gradient: const RadialGradient(
                  center: Alignment(-0.4, -0.5),
                  radius: 1,
                  colors: [Color(0x40FFFFFF), Color(0x0DFFFFFF)],
                ),
              ),
              child: Text(emoji, style: TextStyle(fontSize: size * 0.46)),
            ),
          ),
        ),
      );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.text, this.color, {super.key});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(38),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(140)),
        ),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      );
}

class ConfidenceRing extends StatelessWidget {
  const ConfidenceRing({super.key, required this.percent, required this.color, this.size = 46});
  final int percent;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: percent / 100,
                strokeWidth: 4,
                color: color,
                backgroundColor: const Color(0x26FFFFFF),
              ),
            ),
            Text('$percent%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

/// Thin rounded progress bar.
class SlimBar extends StatelessWidget {
  const SlimBar({super.key, required this.value, required this.color});
  final double value; // 0..1
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          minHeight: 6,
          color: color,
          backgroundColor: const Color(0x26FFFFFF),
        ),
      );
}

class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Floating glass navigation bar with a glowing centre scan button.
/// [items] must have 3 entries; the scan button sits between item 2 and 3.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onScan,
  });
  final List<NavItem> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;

  Widget _item(int i) {
    final on = i == selected;
    final it = items[i];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelect(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(horizontal: on ? 14 : 10, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: on ? const Color(0x407CE23B) : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(it.icon, size: 22, color: on ? const Color(0xFFD6FBB0) : AppColors.muted),
            if (on) ...[
              const SizedBox(width: 6),
              Text(it.label,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFD6FBB0))),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(32);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(color: const Color(0x4DFFFFFF)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0x33FFFFFF), Color(0x12FFFFFF)],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _item(0),
                _item(1),
                GestureDetector(
                  onTap: onScan,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFAAFF64), Color(0xFF28BE50)],
                      ),
                      boxShadow: [BoxShadow(color: Color(0x8046DC5A), blurRadius: 22, offset: Offset(0, 6))],
                    ),
                    child: const Icon(Icons.photo_camera_rounded, color: Color(0xFF032410)),
                  ),
                ),
                _item(2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
