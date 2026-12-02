import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:messageflow/widgets/AuthWidgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const int _cooldownSeconds = 60;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  Timer? _cooldownTimer;
  int _secondsRemaining = 0;
  bool _isSending = false;
  bool _emailSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _onEmailChanged(String _) {
    if (!_emailSent) return;
    _cooldownTimer?.cancel();
    setState(() {
      _emailSent = false;
      _secondsRemaining = 0;
      _errorMessage = null;
    });
  }

  Future<void> _sendResetEmail() async {
    if (_isSending || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text.trim().toLowerCase(),
      );
      TextInput.finishAutofillContext();
      if (!mounted) return;
      setState(() => _emailSent = true);
      _startCooldown();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.code == 'network-request-failed'
            ? 'Check your internet connection and try again.'
            : error.code == 'too-many-requests'
            ? 'Too many attempts. Please wait and try again.'
            : 'Could not send the reset email. Check the address and try again.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Could not send the reset email. Check your connection and try again.';
      });
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _secondsRemaining = _cooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _secondsRemaining--;
        if (_secondsRemaining <= 0) {
          _secondsRemaining = 0;
          timer.cancel();
          _cooldownTimer = null;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageFrame(
      title: 'Forgot password?',
      subtitle:
          'Enter your account email and we will send a secure reset link.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _emailController,
                label: 'Email address',
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onChanged: _onEmailChanged,
                onFieldSubmitted: (_) => _sendResetEmail(),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Enter your email address.';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                    return 'Enter a valid email address.';
                  }
                  return null;
                },
              ),
              if (_emailSent) ...[
                const SizedBox(height: 14),
                const Text(
                  'If this email has a Message Flow account, a password reset link will arrive shortly.',
                  style: TextStyle(
                    color: Color(0xFF287347),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                AuthInlineError(message: _errorMessage!),
              ],
              const SizedBox(height: 22),
              if (!_emailSent)
                AuthPrimaryButton(
                  label: 'Send reset email',
                  onPressed: _sendResetEmail,
                  isLoading: _isSending,
                )
              else if (_secondsRemaining > 0)
                Center(
                  child: Text(
                    'Resend email in ' +
                        (_secondsRemaining ~/ 60).toString().padLeft(2, '0') +
                        ':' +
                        (_secondsRemaining % 60).toString().padLeft(2, '0'),
                    style: const TextStyle(
                      color: AuthColors.muted,
                      fontSize: 14,
                    ),
                  ),
                )
              else
                TextButton.icon(
                  onPressed: _isSending ? null : _sendResetEmail,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Resend email'),
                  style: TextButton.styleFrom(
                    foregroundColor: AuthColors.blue,
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
      ),
      footer: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(
          'Back to sign in',
          style: TextStyle(color: AuthColors.blue, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
