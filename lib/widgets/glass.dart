import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart' hide Text;

import 'tr_text.dart';

import '../data/produce_data.dart';
import '../theme.dart';
import 'mango_art.dart';
import '../l10n.dart';
import 'motion.dart';

export 'motion.dart';

// ---------------------------------------------------------------------------
// Background
// ---------------------------------------------------------------------------

/// Deep teal-green background. Performance note: the gradient + bokeh are
/// painted ONCE (cached in a RepaintBoundary) and the soft light orbs are a
/// second cached layer that is only translated each frame, so the GPU just
/// moves textures and nothing is re-rasterised.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({
    super.key,
    required this.child,
    this.showFruits = true,
    // legacy parameters kept so older screens still compile
    this.tomatoTop = 250,
    this.orangeBottom = 90,
  });

  final Widget child;
  final bool showFruits;
  final double tomatoTop;
  final double orangeBottom;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 30),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const RepaintBoundary(
        child: CustomPaint(painter: _AuroraPainter(false), size: Size.infinite),
      ),
      AnimatedBuilder(
        animation: _c,
        child: const RepaintBoundary(
          child: CustomPaint(
            painter: _AuroraPainter(true),
            size: Size.infinite,
          ),
        ),
        builder: (context, child) {
          final t = _c.value * 2 * math.pi;
          return Transform.translate(
            offset: Offset(26 * math.sin(t), 34 * math.cos(t)),
            child: child,
          );
        },
      ),
      widget.child,
    ],
  );
}

class _Orb {
  const _Orb(this.x, this.y, this.r, this.color);
  final double x, y, r;
  final Color color;
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter(this.orbsLayer);
  final bool orbsLayer;

  static const _orbs = [
    _Orb(.88, .08, .62, Color(0x553DDC97)),
    _Orb(.05, .62, .70, Color(0x4430B58A)),
    _Orb(.62, .95, .55, Color(0x30FFB23E)),
    _Orb(.25, .12, .40, Color(0x2A9BE8C9)),
  ];

  // x, y, radius(px), alpha(0-255)
  static const _bokeh = [
    [.12, .20, 16.0, 26],
    [.78, .30, 22.0, 20],
    [.55, .12, 10.0, 28],
    [.90, .55, 18.0, 18],
    [.30, .75, 26.0, 16],
    [.68, .82, 12.0, 24],
    [.08, .90, 14.0, 20],
    [.45, .45, 9.0, 18],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (orbsLayer) {
      final base = math.max(size.width, size.height);
      for (final o in _orbs) {
        final c = Offset(size.width * o.x, size.height * o.y);
        final r = base * o.r * 0.5;
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..shader = RadialGradient(colors: [o.color, o.color.withAlpha(0)])
                .createShader(Rect.fromCircle(center: c, radius: r)),
        );
      }
      return;
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E3A2C), Color(0xFF082219), Color(0xFF04120E)],
          stops: [0, .5, 1],
        ).createShader(rect),
    );
    for (final b in _bokeh) {
      canvas.drawCircle(
        Offset(size.width * b[0], size.height * b[1]),
        b[2].toDouble(),
        Paint()
          ..color = Color.fromARGB(b[3].toInt(), 200, 255, 225)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter old) =>
      old.orbsLayer != orbsLayer;
}

// ---------------------------------------------------------------------------
// Cards, buttons, fields
// ---------------------------------------------------------------------------

class _GradientBorder extends CustomPainter {
  const _GradientBorder(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius),
    ).deflate(.5);
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x99FFFFFF), Color(0x0FFFFFFF), Color(0x55FFFFFF)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _GradientBorder old) => old.radius != radius;
}

/// Frosted-glass surface with a light-catching gradient border.
/// Set [blur] only for a few large surfaces (nav bar, sheets): blur is the
/// most expensive effect and stacking it hurts frame rate.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.blur = false,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    Widget body = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint ?? const Color(0x1CFFFFFF), const Color(0x08FFFFFF)],
        ),
      ),
      // soft light catching the top edge, like polished glass
      foregroundDecoration: BoxDecoration(
        borderRadius: r,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment(0, -.35),
          colors: [Color(0x1AFFFFFF), Color(0x00FFFFFF)],
        ),
      ),
      child: child,
    );
    if (blur) {
      body = ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: body,
        ),
      );
    }
    return RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: _GradientBorder(radius),
        child: body,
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
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0x40FFFFFF)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: AppText.body(13, weight: FontWeight.w500)),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: Motion.base,
            curve: Motion.out,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mint.withAlpha(_focus.hasFocus ? 60 : 0),
                  blurRadius: 18,
                ),
              ],
            ),
            child: TextFormField(
              focusNode: _focus,
              controller: widget.controller,
              obscureText: widget.isPassword && _hidden,
              keyboardType: widget.keyboardType,
              validator: widget.validator == null
                  ? null
                  : (v) {
                      final r = widget.validator!(v);
                      return r == null ? null : tr(r);
                    },
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: tr(widget.hint),
                prefixIcon: widget.icon == null
                    ? null
                    : Icon(
                        widget.icon,
                        size: 20,
                        color: _focus.hasFocus
                            ? AppColors.mint
                            : AppColors.muted,
                      ),
                hintStyle: const TextStyle(color: AppColors.hint),
                filled: true,
                fillColor: const Color(0x14FFFFFF),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: const BorderSide(
                    color: AppColors.mint,
                    width: 1.6,
                  ),
                ),
                suffixIcon: widget.isPassword
                    ? IconButton(
                        tooltip: _hidden ? 'Show password' : 'Hide password',
                        icon: Icon(
                          _hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.muted,
                        ),
                        onPressed: () => setState(() => _hidden = !_hidden),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Primary mint call-to-action. [shimmer] adds a slow light sweep.
class GlowButton extends StatefulWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.shimmer = false,
    this.height = 56,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool loading, shimmer;
  final IconData? icon;
  final double height;

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    if (widget.shimmer) {
      _c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 3400),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(18);
    final enabled = widget.onPressed != null && !widget.loading;
    return AnimatedOpacity(
      duration: Motion.base,
      opacity: widget.onPressed == null ? .5 : 1,
      child: Pressable(
        onTap: enabled ? widget.onPressed : null,
        glow: true,
        glowRadius: 18,
        child: Container(
          height: widget.height,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF9CF2C4), Color(0xFF34C48F)],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x5934C48F),
                blurRadius: 26,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (_c != null)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _c!,
                      builder: (context, _) {
                        final t = Curves.easeInOut.transform(
                          (_c!.value / .6).clamp(0.0, 1.0),
                        );
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(-2 + 4 * t, -1),
                              end: Alignment(-1 + 4 * t, 1),
                              colors: const [
                                Color(0x00FFFFFF),
                                Color(0x55FFFFFF),
                                Color(0x00FFFFFF),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                AnimatedSwitcher(
                  duration: Motion.base,
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: a, child: c),
                  ),
                  child: widget.loading
                      ? const SizedBox(
                          key: ValueKey('loading'),
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.ink,
                          ),
                        )
                      : Row(
                          key: const ValueKey('label'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(widget.icon, size: 20, color: AppColors.ink),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              widget.label,
                              style: AppText.display(16, color: AppColors.ink),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.height = 52,
  });
  final Widget child;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onPressed,
    glow: true,
    glowRadius: 16,
    child: CustomPaint(
      foregroundPainter: const _GradientBorder(16),
      child: Container(
        height: height,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x22FFFFFF), Color(0x0AFFFFFF)],
          ),
        ),
        child: child,
      ),
    ),
  );
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton(
    this.icon, {
    super.key,
    required this.onTap,
    this.size = 44,
    this.color,
  });
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: .88,
    glow: true,
    glowRadius: size / 2,
    child: CustomPaint(
      foregroundPainter: _GradientBorder(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x24FFFFFF), Color(0x08FFFFFF)],
          ),
        ),
        child: Icon(icon, size: size * .46, color: color ?? AppColors.text),
      ),
    ),
  );
}

/// Back button + title row used at the top of pushed screens.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.showBack = true,
    this.trailing,
    this.onBack,
  });
  final String title;
  final bool showBack;
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (showBack) ...[
        GlassIconButton(
          Icons.arrow_back_ios_new_rounded,
          onTap: onBack ?? () => Navigator.maybePop(context),
        ),
        const SizedBox(width: 14),
      ],
      Expanded(child: Text(title, style: AppText.display(21))),
      if (trailing != null) trailing!,
    ],
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: AppText.display(18))),
      if (action != null)
        Pressable(
          onTap: onAction,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(
              action!,
              style: AppText.body(
                13,
                weight: FontWeight.w600,
                color: AppColors.mint,
              ),
            ),
          ),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Tabs / chips
// ---------------------------------------------------------------------------

/// Segmented control whose highlight glides between options.
class PillTabs extends StatelessWidget {
  const PillTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = (box.maxWidth - 8) / labels.length;
      return CustomPaint(
        foregroundPainter: const _GradientBorder(22),
        child: Container(
          height: 44,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: const Color(0x14FFFFFF),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                left: selected * w,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x557EE8B1), Color(0x2E2FB98A)],
                    ),
                    border: Border.all(color: const Color(0x667EE8B1)),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    SizedBox(
                      width: w,
                      height: 36,
                      child: Pressable(
                        scale: .94,
                        onTap: () => onChanged(i),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: Motion.fast,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: i == selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == selected
                                  ? AppColors.text
                                  : AppColors.muted,
                            ),
                            child: Text(labels[i]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Horizontally scrolling filter chips with animated selection.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      itemCount: labels.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (context, i) {
        final on = i == selected;
        return Pressable(
          onTap: () => onChanged(i),
          glow: true,
          glowRadius: 20,
          child: AnimatedContainer(
            duration: Motion.base,
            curve: Motion.out,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: on ? const Color(0xFF7EE8B1) : const Color(0x1AFFFFFF),
              border: Border.all(
                color: on ? const Color(0xFF7EE8B1) : const Color(0x33FFFFFF),
              ),
            ),
            child: Text(
              labels[i],
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: on ? AppColors.ink : AppColors.muted,
              ),
            ),
          ),
        );
      },
    ),
  );
}

// ---------------------------------------------------------------------------
// Produce visuals
// ---------------------------------------------------------------------------

/// Square thumbnail: uses assets/images/<id>.jpg when present, otherwise
/// built-in artwork (painted mango or an emoji on a glowing tile).
class ProduceThumb extends StatelessWidget {
  const ProduceThumb(
    this.p, {
    super.key,
    this.size = 56,
    this.radius = 18,
    this.hero = false,
  });
  final Produce p;
  final double size, radius;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final tile = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: !kUsePhotos
            ? _ArtTile(p, size)
            : Image.asset(
                'assets/images/${p.id}.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _ArtTile(p, size),
              ),
      ),
    );
    if (!hero) return tile;
    return Hero(
      tag: 'produce-${p.id}',
      child: Material(type: MaterialType.transparency, child: tile),
    );
  }
}

class _ArtTile extends StatelessWidget {
  const _ArtTile(this.p, this.size);
  final Produce p;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: const Alignment(-.3, -.4),
        radius: 1.1,
        colors: [p.accent.withAlpha(110), const Color(0xFF0B2A20)],
      ),
    ),
    child: Center(
      child: p.isMango
          ? MangoArt(size: size * .78, float: false)
          : Text(p.emoji, style: TextStyle(fontSize: size * .52)),
    ),
  );
}

/// Large artwork block (scan result, details). Shows a picked photo if given.
class ProduceHero extends StatelessWidget {
  const ProduceHero(this.p, {super.key, this.height = 220, this.photo});
  final Produce p;
  final double height;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: photo != null
          ? Image(image: photo!, fit: BoxFit.cover)
          : Image.asset(
              'assets/images/${p.id}.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -.2),
                    radius: .9,
                    colors: [p.accent.withAlpha(120), const Color(0xFF0B2A20)],
                  ),
                ),
                child: Center(
                  child: p.isMango
                      ? MangoArt(size: height * .86)
                      : Text(p.emoji, style: TextStyle(fontSize: height * .5)),
                ),
              ),
            ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Small widgets
// ---------------------------------------------------------------------------

Color conditionColor(String c) {
  switch (c) {
    case 'Fresh':
    case 'Good':
    case 'Very Fresh':
    case 'Excellent':
      return AppColors.mint;
    case 'Ripe':
    case 'Fair':
      return AppColors.mango;
    default: // Overripe, Visible Defect, Use soon
      return AppColors.coral;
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
        BoxShadow(color: AppColors.mint.withAlpha(80), blurRadius: size * .5),
      ],
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x66A5F5CB), Color(0x1A1FB38A)],
      ),
      border: Border.all(color: const Color(0x80FFFFFF), width: 1.2),
    ),
    child: Icon(icon, size: size * .5, color: const Color(0xFFD9FBE9)),
  );
}

/// Big glowing glass orb that holds an emoji.
class EmojiOrb extends StatelessWidget {
  const EmojiOrb(this.emoji, {super.key, this.size = 128});
  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(color: AppColors.mint.withAlpha(60), blurRadius: 40),
      ],
      border: Border.all(color: const Color(0x66FFFFFF)),
      gradient: const RadialGradient(
        center: Alignment(-.4, -.5),
        radius: 1,
        colors: [Color(0x40FFFFFF), Color(0x0DFFFFFF)],
      ),
    ),
    child: Text(emoji, style: TextStyle(fontSize: size * .46)),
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
      color: color.withAlpha(36),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withAlpha(120)),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

class ConfidenceRing extends StatelessWidget {
  const ConfidenceRing({
    super.key,
    required this.percent,
    required this.color,
    this.size = 46,
  });
  final int percent;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: percent / 100),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: v,
              strokeWidth: 4,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: const Color(0x26FFFFFF),
            ),
          ),
          Text(
            '$percent%',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

/// Thin rounded progress bar that fills in when first shown.
class SlimBar extends StatelessWidget {
  const SlimBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 6,
  });
  final double value; // 0..1
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
    duration: const Duration(milliseconds: 900),
    curve: Curves.easeOutCubic,
    builder: (context, v, _) => ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: v,
        minHeight: height,
        color: color,
        backgroundColor: const Color(0x26FFFFFF),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Navigation bar
// ---------------------------------------------------------------------------

class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Floating glass tab bar. The highlight pill glides (with a slight spring
/// overshoot) to the selected tab.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });
  final List<NavItem> items;
  final int selected; // -1 = none highlighted
  final ValueChanged<int> onSelect;

  /// Boosts the colours behind the glass, as iOS materials do (1.8x).
  static const _vivid = ColorFilter.matrix(<double>[
    1.6296, -0.5720, -0.0576, 0, 0, //
    -0.1704, 1.2280, -0.0576, 0, 0, //
    -0.1704, -0.5720, 1.7424, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(35);
    return DecoratedBox(
      // Soft shadow outside the capsule only, so the glass stays clear.
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 28,
            offset: Offset(0, 10),
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: _vivid,
            inner: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          ),
          child: ColoredBox(
            color: const Color(0x3D0A1F18),
            child: CustomPaint(
              foregroundPainter: const _GradientBorder(35),
              child: Container(
              height: 70,
              decoration: BoxDecoration(
                borderRadius: r,
                // Light catching the top and bottom rims of the glass.
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x40FFFFFF),
                    Color(0x12FFFFFF),
                    Color(0x08FFFFFF),
                    Color(0x1FFFFFFF),
                  ],
                  stops: [0, .3, .75, 1],
                ),
              ),
              child: LayoutBuilder(
                builder: (context, box) {
                  final slot = box.maxWidth / items.length;
                  return Stack(
                    children: [
                      if (selected >= 0)
                        _NavLens(
                          // Urdu lays the row out right-to-left.
                          index:
                              Directionality.of(context) == TextDirection.rtl
                              ? items.length - 1 - selected
                              : selected,
                          slot: slot,
                        ),
                      Row(
                        children: [
                          for (var i = 0; i < items.length; i++)
                            Expanded(
                              child: Pressable(
                                scale: .9,
                                glow: true,
                                glowRadius: 24,
                                onTap: () => onSelect(i),
                                child: SizedBox(
                                  height: 70,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedScale(
                                        scale: i == selected ? 1.14 : 1,
                                        duration: const Duration(
                                          milliseconds: 360,
                                        ),
                                        curve: Curves.easeOutBack,
                                        child: TweenAnimationBuilder<Color?>(
                                          tween: ColorTween(
                                            end: i == selected
                                                ? AppColors.mint
                                                : AppColors.muted,
                                          ),
                                          duration: Motion.base,
                                          builder: (context, color, _) => Icon(
                                            items[i].icon,
                                            size: 23,
                                            color: color,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      AnimatedDefaultTextStyle(
                                        duration: Motion.fast,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: i == selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: i == selected
                                              ? AppColors.mint
                                              : AppColors.muted,
                                        ),
                                        child: Text(items[i].label),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

/// The sliding glass bubble behind the selected tab. Its front edge moves
/// ahead of its back edge, so it stretches and then settles like liquid.
class _NavLens extends StatefulWidget {
  const _NavLens({required this.index, required this.slot});
  final int index; // position counted from the left
  final double slot;

  @override
  State<_NavLens> createState() => _NavLensState();
}

class _NavLensState extends State<_NavLens>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );

  // Edges are measured in tab slots, so a screen resize needs no animation.
  late double _fromL = widget.index.toDouble(), _toL = _fromL;
  late double _fromR = _fromL + 1, _toR = _fromR;

  static const _lead = Interval(0, .7, curve: Curves.easeOutCubic);
  static const _trail = Interval(.12, 1, curve: Curves.easeInOutCubic);

  bool get _movingRight => _toL > _fromL;
  double get _left =>
      lerpDouble(_fromL, _toL, (_movingRight ? _trail : _lead).transform(_c.value))!;
  double get _right =>
      lerpDouble(_fromR, _toR, (_movingRight ? _lead : _trail).transform(_c.value))!;

  @override
  void didUpdateWidget(_NavLens old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    // Start from wherever the bubble is now, even in the middle of a move.
    final l = _left, r = _right;
    _fromL = l;
    _fromR = r;
    _toL = widget.index.toDouble();
    _toR = _toL + 1;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x47FFFFFF), Color(0x17FFFFFF)],
        ),
        border: Border.all(color: const Color(0x52FFFFFF)),
      ),
    ),
    builder: (context, child) => Positioned(
      left: _left * widget.slot + 4,
      top: 7,
      width: (_right - _left) * widget.slot - 8,
      height: 56,
      child: child!,
    ),
  );
}
