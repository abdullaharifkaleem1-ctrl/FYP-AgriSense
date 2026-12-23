import 'package:flutter/material.dart' hide Text;

import '../widgets/tr_text.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/glass.dart';

class ResetScreen extends StatefulWidget {
  const ResetScreen({super.key});
  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _resend(String email) async {
    try {
      await AuthService.instance.api.forgotPassword(email);
      if (mounted) showMsg(context, 'A new reset code has been requested.');
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    }
  }

  Future<void> _reset(String email) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.instance.api.resetPassword(
        email,
        _code.text,
        _password.text,
      );
      if (!mounted) return;
      showMsg(context, 'Password changed. Please log in.');
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (r) => r.settings.name == '/welcome' || r.isFirst,
      );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = (ModalRoute.of(context)?.settings.arguments as String?) ?? '';
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      extendBodyBehindAppBar: true,
      body: AuroraBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Create a new password',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'You’re almost back in. Enter the one-time code for $email.',
                      style: const TextStyle(
                        color: AppColors.muted,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GlassCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: const Color(0x1F9DEB79),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0x447EE8B1),
                                ),
                              ),
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.mark_email_read_outlined,
                                    color: AppColors.lime,
                                    size: 18,
                                  ),
                                  SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      'Check your email for the 6-digit code. The code is valid for 15 minutes.',
                                      style: TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 11,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GlassField(
                              label: 'Reset code',
                              hint: '6-digit code',
                              icon: Icons.pin_outlined,
                              controller: _code,
                              keyboardType: TextInputType.number,
                              validator: (v) =>
                                  (v == null || v.trim().length < 4)
                                  ? 'Enter the code'
                                  : null,
                            ),
                            GlassField(
                              label: 'New password',
                              hint: '8+ characters, letters and numbers',
                              icon: Icons.lock_outline_rounded,
                              controller: _password,
                              isPassword: true,
                              validator: validatePassword,
                            ),
                            GlassField(
                              label: 'Confirm password',
                              hint: 'Repeat new password',
                              icon: Icons.lock_reset_rounded,
                              controller: _confirm,
                              isPassword: true,
                              validator: (v) => v != _password.text
                                  ? 'Passwords do not match'
                                  : null,
                            ),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: Color(0xFFFF8A80),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            GlowButton(
                              label: 'Save new password',
                              loading: _loading,
                              onPressed: () => _reset(email),
                            ),
                            const SizedBox(height: 9),
                            Center(
                              child: TextButton.icon(
                                onPressed: _loading
                                    ? null
                                    : () => _resend(email),
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                ),
                                label: const Text('Resend reset code'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.lime,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
