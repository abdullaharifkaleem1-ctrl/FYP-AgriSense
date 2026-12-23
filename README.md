# AgriSense Flutter app (fixed starter)

## Requirements

## Run in Google Chrome (Windows)

1. Install the Flutter SDK and add its `bin` folder to your Windows PATH.
2. Open PowerShell in this project folder (`agri`).
3. Run:
   ```powershell
   flutter doctor
   flutter config --enable-web
   flutter pub get
   flutter run -d chrome --dart-define=USE_MOCK=true
   ```
4. Chrome opens the app. `USE_MOCK=true` enables the local demo account flow, so you do not need to start the API for a UI demo.

For real email/password accounts, start the FastAPI backend using the steps below and run Chrome without `USE_MOCK=true`. The browser API URL defaults to `http://localhost:8000`.

**Chrome limitation:** camera/gallery image selection is available through the browser, but the bundled TensorFlow Lite model is native-mobile only. The web build deliberately reports that on-device AI scanning is unavailable instead of showing a false freshness prediction. To enable real web scanning, connect a browser-compatible vision API.

- Flutter SDK installed and added to Windows PATH
- VS Code with Flutter and Dart extensions
- Android Studio for an Android emulator, or a connected Android phone with USB debugging

## Quick start (works on Windows/Mac/Linux)

**1. Start the backend** (new terminal, folder `backend`):
```powershell
pip install -r requirements.txt
$env:AGRI_DEV_MODE="true"      # prints password-reset codes in this console (no email needed)
uvicorn main:app --host 0.0.0.0 --port 8000
```
Check http://localhost:8000/api/health in a browser - it must show `{"ok":true,...}`.

**2. Prepare Android once** (project folder). This creates `android/` and allows the app to reach the
http:// backend - without it, sign-up shows "Cannot reach the server":
```powershell
powershell -ExecutionPolicy Bypass -File setup_android.ps1     # Windows
bash setup_android.sh                                           # Mac/Linux
```

**3. Run the app**
```powershell
flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID
```
- Android emulator: works as-is (uses 10.0.2.2).
- Real phone: add `--dart-define=API_BASE_URL=http://YOUR_PC_LAN_IP:8000` (phone and PC on same Wi-Fi; allow port 8000 in Windows Firewall).
- Run unit tests (mock backend): `flutter test --dart-define=USE_MOCK=true`
- Email/password sign-up, login and password reset work without Google. Google sign-in works on Android/iOS only.

**Password reset:** with `AGRI_DEV_MODE=true` and no SMTP settings, the 6-digit code is printed in the backend console. For real emails, configure SMTP (below) and drop dev mode.



## Password reset email setup
The backend sends a six-digit reset code by email. Codes expire after 15 minutes. Configure the SMTP settings on the backend host before using the forgot-password flow:

1. Copy `backend/.env.example` to a private environment configuration (do not commit credentials).
2. Set `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, and `SMTP_FROM`. For Gmail, use a Google App Password rather than your normal account password.
3. Export those variables in the shell/service that starts FastAPI, then restart the backend. Example (PowerShell):
   ```powershell
   $env:SMTP_HOST="smtp.gmail.com"
   $env:SMTP_PORT="587"
   $env:SMTP_USERNAME="your-sender@gmail.com"
   $env:SMTP_PASSWORD="your-app-password"
   $env:SMTP_FROM="AgriSense <your-sender@gmail.com>"
   uvicorn main:app --host 0.0.0.0 --port 8000
   ```
4. If SMTP is not configured, the endpoint returns an error instead of pretending an email was sent.

## AI scan screen status
The updated app includes camera/gallery image selection and a presentation-ready scan interface. Actual freshness classification is not connected yet: configure an AI vision model endpoint and connect it to the selected image before presenting real AI results.

## Updated Flutter dependencies
Run `flutter pub get` after extracting the project. The scan interface uses `image_picker` for camera/gallery selection.


## Google sign-in setup (required for real Google accounts)

Google sign-in uses an OAuth 2.0 ID token. The Flutter app sends that token to FastAPI; the backend verifies the signature, audience, and verified email with Google before creating or signing in the AgriSense account. The app never receives or stores a Google password.

1. In Google Cloud Console, create/select a project and configure the OAuth consent screen.
2. Create an **OAuth 2.0 Client ID** for a **Web application**. Use that Web client ID as both `GOOGLE_CLIENT_ID` in the backend environment and `GOOGLE_WEB_CLIENT_ID` when launching Flutter.
3. Create an **Android OAuth client** for your app's Android package name and SHA-1 signing certificate fingerprint (debug and release fingerprints as needed). Ensure the package name matches the Android app. If your Flutter project has no Android platform folder yet, run `flutter create .` first.
4. Install backend dependencies: `pip install -r requirements.txt`. Set `GOOGLE_CLIENT_ID` in the backend environment and restart FastAPI.
5. Run Flutter with the same Web client ID: `flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID`.
6. Set `useMock=false` in `lib/config.dart` (already set in this version), and ensure `baseUrl` points to the machine running FastAPI. On a physical Android phone, replace the emulator host `10.0.2.2` with your computer's LAN IP.

For Android, configure the Android OAuth client with the correct package name and SHA-1 fingerprint in Google Cloud Console. Never put a client secret in Flutter; only the public client ID belongs in the app. Keep server credentials private. Existing email/password accounts can sign in with Google when the Google account has the same verified email address.

## Animation and rendering performance update

The presentation UI has been tuned to reduce frame-time spikes on mid-range and
older Android devices:

- The full-screen aurora background is now static, so it no longer rebuilds its
  decorative layers continuously.
- Large glass cards and the bottom navigation no longer apply expensive backdrop
  blur filters; their translucent gradients preserve the visual style.
- Remaining small blur effects use lower blur radii.
- The splash logo uses a short ease-out scale/fade instead of an elastic bounce.

For a fair performance check, run on a physical device in profile or release mode:

```bash
flutter run --profile
```

Debug mode can be noticeably slower and should not be used as the final animation
performance benchmark.

## Mango slice animation (login / signup)
`lib/widgets/mango_slice_hero.dart` paints a mango that is cut into slabs, floats apart to show golden flesh and the stone, then rejoins (9 s loop). Pure Flutter `CustomPainter` — no extra packages, assets or internet. `mango_peel_background.dart` layers it behind the forms.


## UI redesign (glassmorphism showcase)
- New design system: `lib/theme.dart`, `lib/widgets/glass.dart`, `lib/widgets/motion.dart`.
- Screens: welcome, scan, scan result, details (overview / nutrition / health / recipes), recipes, AI expert chat, inventory, history, health goals, profile.
- Optional photos (set `kUsePhotos = true` in `lib/data/produce_data.dart`): drop `assets/images/<produce-id>.jpg` (see `assets/images/README.txt`); otherwise built-in artwork is used.
- Smooth motion: spring press feedback, glide page transitions, staggered reveals, animated rings/bars.
- **90/120 Hz**: Android is handled in code (`flutter_displaymode`). For iPhone ProMotion add to `ios/Runner/Info.plist`:
  `<key>CADisableMinimumFrameDurationOnPhone</key><true/>`. Test with `flutter run --profile` on a real device (debug mode is slower).
- Placeholder data: AI scan result, expert chat answers, health goals/progress are sample data until the backend is wired in.

## v13 smoothness / responsiveness notes
- `FadeSlide` now runs on one controller + FadeTransition (no per-frame rebuilds) and respects Reduce Motion.
- `GlassCard` is wrapped in a RepaintBoundary so animated neighbours do not repaint it.
- `AppRoute` is opaque, so covered pages stop painting and ticking.
- `ResponsiveFrame` (lib/widgets/responsive.dart): clamps system text scale to 0.9-1.2 and centres the app in a 560 px column on tablets, desktop and web.

## 120 Hz
- Android: requested at start-up and again on every app resume (flutter_displaymode).
- iPhone (ProMotion): run `bash tools/enable_120hz_ios.sh` once after creating the ios folder.
- Check it: `flutter run --profile --dart-define=SHOW_FPS=true` shows the frame graph; each bar should stay under 8.3 ms.
- The phone must allow it: Battery Saver / Low Power Mode and "Smooth display" or refresh-rate settings can cap apps at 60 Hz.

## v15 glass + button feedback
- Glass is more transparent: lighter fills, brighter rim light, soft top sheen; the nav bar is now a real frosted blur.
- `Pressable(glow: true)` adds a shaped press highlight on top of the spring scale (used by all glass/primary buttons, chips and nav items).
- `GlowButton` cross-fades between its label and the loading spinner.

## Scan flow (v19)
- Opening the scanner shows an accuracy/terms notice once (stored with shared_preferences key `scan_terms_v1`; the tips button re-opens it read-only).
- The freshness result is a centred, solid dialog with confidence bars, advice and Scan again / Done.
- Photo pre-processing runs on a background isolate, so the UI never freezes while scanning.

## Produce model (5 classes)
`assets/agrisense_produce.tflite` (converted from AgriSense_Model_keras.zip; checked against the Keras model, max difference 0.00001).
**Edit `assets/agrisense_produce_labels.txt` and `backend/model/agrisense_produce_labels.txt`** (same text, one class name per line, in the order used during training). They currently say "Class 1..5".
If a name matches an entry in `lib/data/produce_data.dart` (e.g. "Mango" or "Banana"), the result dialog shows a "View nutrition details" button.
