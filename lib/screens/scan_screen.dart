import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import 'package:image_picker/image_picker.dart';

import '../data/produce_data.dart';
import '../data/scan_history.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/glass.dart';
import '../widgets/mango_art.dart';
import 'details_screen.dart';
import 'result_screen.dart';
import '../services/freshness_classifier.dart';
import '../widgets/scan_dialogs.dart';
import '../services/not_produce.dart';
import '../l10n.dart';

/// Scanner screen. The shutter opens the system camera (or the gallery) via
/// image_picker, then the app shows an analysis state and the result.
/// Freshness is checked on the phone by [FreshnessClassifier] (TensorFlow Lite).
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with TickerProviderStateMixin {
  final _picker = ImagePicker();
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat();
  bool _front = false;
  bool _busy = false;
  final _classifier = FreshnessClassifier();

  @override
  void initState() {
    super.initState();
    // Ask for the accuracy notice before anything can be scanned.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!await _ensureConsent() && mounted) Navigator.maybePop(context);
    });
  }

  Future<bool> _ensureConsent() async {
    if (await ScanConsent.isAccepted()) return true;
    if (!mounted) return false;
    final ok = await showScanConsent(context) ?? false;
    if (ok) await ScanConsent.accept();
    return ok;
  }

  @override
  void dispose() {
    _sweep.dispose();
    _pulse.dispose();
    _classifier.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    if (_busy || !await _ensureConsent()) return;
    try {
      // SPRINT2-2: take a photo with the camera or pick one from the gallery.
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
        preferredCameraDevice: _front ? CameraDevice.front : CameraDevice.rear,
      );
      if (image != null && mounted) await _analyze(image.path);
    } catch (_) {
      if (mounted) showMsg(context, 'Could not open the camera or gallery.');
    }
  }

  /// Runs the on-device freshness model on the chosen photo.
  Future<void> _analyze(String path) async {
    setState(() => _busy = true);
    try {
      final result = await _classifier.classify(path);
      if (!mounted) return;
      setState(() => _busy = false);
      // Saved in the background so the result appears straight away.
      ScanHistory.instance.add(result, path);
      await _showResult(result, path);
    } on BlurryPhotoException {
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, tr(blurryPhotoMessage));
    } on NotProduceException {
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, tr(notProduceMessage));
    } catch (e, st) {
      debugPrint('Freshness error: $e\n$st');
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, 'We could not check this photo. Please try again.');
    }
  }

  Future<void> _showResult(FreshnessResult r, String path) async {
    // Pause the idle animations while the dialog covers the screen.
    _sweep.stop();
    _pulse.stop();
    final action = await showFreshnessResult(context, r, photoPath: path);
    if (!mounted) return;
    _sweep.repeat(reverse: true);
    _pulse.repeat();
    if (action == 'again') {
      _pick(ImageSource.camera);
    } else if (action != null && action.startsWith('details:')) {
      Navigator.pushNamed(
        context,
        '/details',
        arguments: DetailsArgs(produceById(action.substring(8))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final frame = (w * .76).clamp(220.0, 320.0);
    return Scaffold(
      body: AuroraBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0x99000000),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Row(
                      children: [
                        GlassIconButton(
                          Icons.close_rounded,
                          onTap: () => Navigator.maybePop(context),
                        ),
                        const Spacer(),
                        GlassIconButton(
                          Icons.tips_and_updates_outlined,
                          onTap: () => showScanConsent(context, readOnly: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlide(
                    child: GlassCard(
                      radius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Position the fruit within the frame',
                            style: AppText.body(
                              14,
                              weight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Well-lit & clear images give better results',
                            style: AppText.body(11.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: AnimatedScale(
                        scale: _busy ? .94 : 1,
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.easeOutBack,
                        child: SizedBox(
                          width: frame,
                          height: frame * 1.18,
                          child: Stack(
                            children: [
                              Center(
                                child: Opacity(
                                  opacity: .32,
                                  child: MangoArt(size: frame * .8),
                                ),
                              ),
                              Positioned.fill(
                                child: CustomPaint(painter: _Brackets(_pulse)),
                              ),
                              Positioned.fill(
                                child: AnimatedBuilder(
                                  animation: _sweep,
                                  builder: (context, _) => Align(
                                    alignment: Alignment(
                                      0,
                                      -.92 +
                                          1.84 *
                                              Curves.easeInOut.transform(
                                                _sweep.value,
                                              ),
                                    ),
                                    child: Container(
                                      height: 3,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(3),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0x007EE8B1),
                                            AppColors.mint,
                                            Color(0x007EE8B1),
                                          ],
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xAA7EE8B1),
                                            blurRadius: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 18,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 320),
                                  child: _busy
                                      ? const Center(
                                          key: ValueKey('busy'),
                                          child: StatusChip(
                                            'Analyzing your produce…',
                                            AppColors.mint,
                                          ),
                                        )
                                      : const SizedBox(key: ValueKey('idle')),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: const Color(0x337EE8B1),
                      border: Border.all(color: const Color(0x667EE8B1)),
                    ),
                    child: Text(
                      'Photo',
                      style: AppText.display(13.5, color: AppColors.mint),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 34),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _SideControl(
                          Icons.photo_library_outlined,
                          'Gallery',
                          () => _pick(ImageSource.gallery),
                        ),
                        _Shutter(
                          pulse: _pulse,
                          busy: _busy,
                          onTap: () => _pick(ImageSource.camera),
                        ),
                        _SideControl(
                          Icons.cameraswitch_outlined,
                          _front ? 'Front' : 'Rear',
                          () => setState(() => _front = !_front),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Pressable(
                    onTap: _busy ? null : () => _pick(ImageSource.gallery),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        'No camera? Choose from gallery',
                        style: AppText.body(
                          12.5,
                          weight: FontWeight.w600,
                          color: AppColors.mint,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideControl extends StatelessWidget {
  const _SideControl(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 64,
    child: Column(
      children: [
        GlassIconButton(icon, size: 54, onTap: onTap),
        const SizedBox(height: 6),
        Text(label, style: AppText.body(11.5)),
      ],
    ),
  );
}

class _Shutter extends StatelessWidget {
  const _Shutter({
    required this.pulse,
    required this.busy,
    required this.onTap,
  });
  final Animation<double> pulse;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: busy ? null : onTap,
    scale: .9,
    child: SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: pulse,
            builder: (context, _) {
              final t = Curves.easeOut.transform(pulse.value);
              return Opacity(
                opacity: (1 - t) * .7,
                child: Container(
                  width: 78 + 14 * t,
                  height: 78 + 14 * t,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.mint, width: 2),
                  ),
                ),
              );
            },
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xAAFFFFFF), width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x557EE8B1), blurRadius: 24),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: Alignment(-.3, -.4),
                    colors: [Colors.white, Color(0xFFB8F3D3)],
                  ),
                ),
                child: busy
                    ? const Padding(
                        padding: EdgeInsets.all(22),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.mintDeep,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Brackets extends CustomPainter {
  _Brackets(this.anim) : super(repaint: anim);
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final breathe = .5 + .5 * (1 - (anim.value * 2 - 1).abs());
    final len = 34.0 + 6 * breathe;
    final p = Paint()
      ..color = AppColors.mint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    const r = 22.0;
    Path corner(double x, double y, double dx, double dy) => Path()
      ..moveTo(x, y + dy * len)
      ..lineTo(x, y + dy * r)
      ..quadraticBezierTo(x, y, x + dx * r, y)
      ..lineTo(x + dx * len, y);
    canvas.drawPath(corner(0, 0, 1, 1), p);
    canvas.drawPath(corner(size.width, 0, -1, 1), p);
    canvas.drawPath(corner(0, size.height, 1, -1), p);
    canvas.drawPath(corner(size.width, size.height, -1, -1), p);
  }

  @override
  bool shouldRepaint(covariant _Brackets old) => false;
}
