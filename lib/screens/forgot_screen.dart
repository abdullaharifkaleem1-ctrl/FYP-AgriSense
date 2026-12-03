import 'package:flutter/material.dart';

import '../config.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/glass.dart';

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});
  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.instance.api.forgotPassword(_email.text);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/reset', arguments: _email.text.trim());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
                      const Text('Forgot password?',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      const Text('Enter your email and we will send you a reset code.',
                          style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 24),
                      GlassCard(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GlassField(
                                label: 'Email',
                                hint: 'you@example.com',
                                icon: Icons.mail_outline_rounded,
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                validator: validateEmail,
                              ),
                              if (_error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(_error!,
                                      style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 13)),
                                ),
                              GlowButton(label: 'Send code', loading: _loading, onPressed: _send),
                              if (AppConfig.useMock)
                                const Padding(
                                  padding: EdgeInsets.only(top: 12),
                                  child: Text('Demo mode: the code is ${ApiService.mockResetCode}',
                                      style: TextStyle(color: AppColors.hint, fontSize: 12)),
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
