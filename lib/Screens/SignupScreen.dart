import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:messageflow/Adapter/FirebaseAuthAdapter.dart';
import 'package:messageflow/Adapter/UserProfileAdapter.dart';
import 'package:messageflow/widgets/AuthWidgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _authAdapter = FirebaseAuthAdapter();
  final _profileAdapter = UserProfileAdapter();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _isSubmitting = false;
  bool _isGoogleSubmitting = false;
  String? _errorMessage;
  String _countryDialCode = '+92';

  bool get _isBusy => _isSubmitting || _isGoogleSubmitting;
  String get _fullPhoneNumber => UserProfileAdapter.normalizePhoneNumber(
    '$_countryDialCode${_phoneController.text}',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isBusy || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final displayName = _nameController.text.trim();
      final email = _emailController.text.trim().toLowerCase();
      final credential = await _authAdapter.createAccount(
        displayName: displayName,
        email: email,
        password: _passwordController.text,
      );
      final user = credential.user;
      if (user == null)
        throw StateError('Firebase did not return the new user.');

      await _profileAdapter.saveInitialProfile(
        uid: user.uid,
        displayName: displayName,
        email: email,
        phoneNumber: _fullPhoneNumber,
      );

      TextInput.finishAutofillContext();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = friendlyFirebaseAuthError(error));
      }
    } catch (_) {
      if (!mounted) return;
      if (_authAdapter.currentUser != null) {
        // The account exists; AuthGate can continue profile setup if Firestore failed.
        TextInput.finishAutofillContext();
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        setState(() {
          _errorMessage =
              'Unable to create your account. Check your connection and try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isBusy) return;
    setState(() {
      _isGoogleSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _authAdapter.signInWithGoogle();
      TextInput.finishAutofillContext();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on GoogleSignInCancelledException {
      return;
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = friendlyFirebaseAuthError(error));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Unable to continue with Google. Check Firebase Google sign-in settings and try again.';
      });
    } finally {
      if (mounted) setState(() => _isGoogleSubmitting = false);
    }
  }

  String? _validateLocalPhoneNumber(String? value) {
    final localNumber = UserProfileAdapter.normalizePhoneNumber(value ?? '');
    if (localNumber.isEmpty) return 'Enter your phone number.';
    if (!RegExp(r'^\d+$').hasMatch(localNumber)) {
      return 'Use digits only; the country code is selected above.';
    }
    return UserProfileAdapter.validatePhoneNumber(
      '$_countryDialCode$localNumber',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageFrame(
      title: 'Create your account',
      subtitle: 'Join Message Flow and start connecting.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _nameController,
                label: 'Full name',
                hint: 'Your name',
                icon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                validator: (value) {
                  if (value == null || value.trim().isEmpty)
                    return 'Enter your name';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _emailController,
                label: 'Email address',
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: _validateSignupEmail,
              ),
              const SizedBox(height: 14),
              AuthCountryCodePicker(
                onChanged: (dialCode) =>
                    setState(() => _countryDialCode = dialCode),
              ),
              const SizedBox(height: 12),
              AuthTextField(
                controller: _phoneController,
                label: 'Phone number',
                hint: 'Enter number without country code',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _validateLocalPhoneNumber,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Create a password',
                icon: Icons.lock_outline_rounded,
                obscureText: _hidePassword,
                onToggleObscure: () =>
                    setState(() => _hidePassword = !_hidePassword),
                autofillHints: const [AutofillHints.newPassword],
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Create a password';
                  if (value.length < 6) return 'Use at least 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _confirmPasswordController,
                label: 'Confirm password',
                hint: 'Enter the password again',
                icon: Icons.lock_outline_rounded,
                obscureText: _hideConfirmPassword,
                onToggleObscure: () {
                  setState(() => _hideConfirmPassword = !_hideConfirmPassword);
                },
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Confirm your password';
                  if (value != _passwordController.text)
                    return 'Passwords do not match';
                  return null;
                },
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                AuthInlineError(message: _errorMessage!),
              ],
              const SizedBox(height: 22),
              AuthPrimaryButton(
                label: 'Create account',
                onPressed: _isBusy ? null : _submit,
                isLoading: _isSubmitting,
              ),
              const AuthOrDivider(),
              AuthGoogleButton(
                onPressed: _isBusy ? null : _signInWithGoogle,
                isLoading: _isGoogleSubmitting,
              ),
            ],
          ),
        ),
      ),
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Already have an account?',
            style: TextStyle(color: AuthColors.muted, fontSize: 14),
          ),
          TextButton(
            onPressed: _isBusy ? null : () => Navigator.of(context).pop(),
            child: const Text(
              'Sign in',
              style: TextStyle(
                color: AuthColors.blue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String? _validateSignupEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email address';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
}
