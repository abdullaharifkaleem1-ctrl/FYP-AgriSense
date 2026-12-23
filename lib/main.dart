import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/scan_history.dart';
import 'l10n.dart';
import 'screens/details_screen.dart';
import 'screens/expert_screen.dart';
import 'screens/forgot_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/reset_screen.dart';
import 'screens/result_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/auth_service.dart';
import 'theme.dart';
import 'widgets/motion.dart';
import 'widgets/responsive.dart';

/// Ask Android for the display's highest refresh rate (90/120 Hz).
/// Flutter already renders at whatever rate the OS grants; this removes the
/// OS cap that keeps many phones at 60 Hz for third-party apps.
Future<void> _enableHighRefreshRate() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await FlutterDisplayMode.setHighRefreshRate();
  } catch (_) {
    // Device without multiple display modes: nothing to do.
  }
}

/// Android can fall back to 60 Hz after the app was in the background, so the
/// high-refresh request is repeated whenever the app comes back.
class _RefreshRateKeeper with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _enableHighRefreshRate();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await _enableHighRefreshRate();
  WidgetsBinding.instance.addObserver(_RefreshRateKeeper());
  await AuthService.instance.init();
  await ScanHistory.instance.load();
  // Load the main fonts before the first frame so text never jumps/re-lays out
  // mid-animation. Short timeout: offline start-up is not delayed.
  try {
    await GoogleFonts.pendingFonts([
      GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      GoogleFonts.inter(fontWeight: FontWeight.w400),
      GoogleFonts.inter(fontWeight: FontWeight.w600),
    ]).timeout(const Duration(seconds: 2));
  } catch (_) {}
  runApp(const AgriSenseApp());
}

class AgriSenseApp extends StatelessWidget {
  const AgriSenseApp({super.key});

  Route<dynamic> _route(RouteSettings s) {
    switch (s.name) {
      case '/welcome':
        return AppRoute(settings: s, builder: (_) => const WelcomeScreen());
      case '/onboarding':
        return AppRoute(settings: s, builder: (_) => const OnboardingScreen());
      case '/login':
        return AppRoute(settings: s, builder: (_) => const LoginScreen());
      case '/signup':
        return AppRoute(settings: s, builder: (_) => const SignupScreen());
      case '/forgot':
        return AppRoute(settings: s, builder: (_) => const ForgotScreen());
      case '/reset':
        return AppRoute(settings: s, builder: (_) => const ResetScreen());
      case '/home':
        return AppRoute(settings: s, builder: (_) => const HomeScreen());
      case '/scan':
        return AppRoute(
          settings: s,
          rise: true,
          builder: (_) => const ScanScreen(),
        );
      case '/result':
        return AppRoute(
          settings: s,
          builder: (_) => ResultScreen(args: s.arguments as ResultArgs?),
        );
      case '/details':
        return AppRoute(
          settings: s,
          builder: (_) => DetailsScreen(args: s.arguments as DetailsArgs),
        );
      case '/expert':
        return AppRoute(
          settings: s,
          rise: true,
          builder: (_) => const ExpertScreen(),
        );
      case '/inventory':
        return AppRoute(settings: s, builder: (_) => const InventoryScreen());
      case '/history':
        return AppRoute(settings: s, builder: (_) => const HistoryScreen());
      case '/':
      default:
        return PageRouteBuilder<void>(
          settings: s,
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const SplashScreen(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
        );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppLang.instance,
    builder: (context, _) => MaterialApp(
      title: 'AgriSense',
      debugShowCheckedModeBanner: false,
      // flutter run --profile --dart-define=SHOW_FPS=true  -> live frame graph
      showPerformanceOverlay: const bool.fromEnvironment('SHOW_FPS'),
      theme: buildAppTheme(),
      scrollBehavior: const SmoothScroll(),
      initialRoute: '/',
      onGenerateRoute: _route,
      // Urdu is right-to-left: flip the whole layout.
      builder: (context, child) => Directionality(
        textDirection: AppLang.instance.isUrdu
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: ResponsiveFrame(child: child ?? const SizedBox.shrink()),
      ),
    ),
  );
}
