import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:messageflow/Adapter/FirebaseAuthAdapter.dart';
import 'package:messageflow/Adapter/UserProfileAdapter.dart';
import 'package:messageflow/widgets/AuthWidgets.dart';

class UsernameSetupScreen extends StatefulWidget {
  const UsernameSetupScreen({
    super.key,
    required this.user,
    required this.initialDisplayName,
    required this.initialPhoneNumber,
    required this.needsPhoneNumber,
  });

  final User user;
  final String initialDisplayName;
  final String initialPhoneNumber;
  final bool needsPhoneNumber;

  @override
  State<UsernameSetupScreen> createState() => _UsernameSetupScreenState();
}

class _UsernameSetupScreenState extends State<UsernameSetupScreen> {
  final _profileAdapter = UserProfileAdapter();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _nameWasEdited = false;
  bool _phoneWasEdited = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _countryDialCode = '+92';

  String get _fullPhoneNumber => UserProfileAdapter.normalizePhoneNumber(
    '$_countryDialCode${_phoneController.text}',
  );

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialDisplayName;
    _phoneController.text = widget.initialPhoneNumber;
  }

  @override
  void didUpdateWidget(covariant UsernameSetupScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_nameWasEdited &&
        oldWidget.initialDisplayName != widget.initialDisplayName) {
      _nameController.text = widget.initialDisplayName;
    }
    if (!_phoneWasEdited &&
        oldWidget.initialPhoneNumber != widget.initialPhoneNumber) {
      _phoneController.text = widget.initialPhoneNumber;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final displayName =
        widget.initialDisplayName.trim().isNotEmpty && !_nameWasEdited
        ? widget.initialDisplayName.trim()
        : _nameController.text.trim();
    final phoneNumber = widget.needsPhoneNumber
        ? _fullPhoneNumber
        : widget.initialPhoneNumber;

    try {
      await _profileAdapter.claimUsername(
        user: widget.user,
        username: _usernameController.text.trim(),
        displayName: displayName,
        phoneNumber: phoneNumber,
      );
      TextInput.finishAutofillContext();
    } on UsernameAlreadyTakenException {
      if (mounted)
        setState(
          () => _errorMessage =
              'That username is already taken. Try another one.',
        );
    } on PhoneNumberRequiredException {
      if (mounted)
        setState(() => _errorMessage = 'Enter a valid phone number.');
    } on TimeoutException {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Firestore did not respond. Make sure the default database exists, then try again.',
        );
      }
    } on FirebaseException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'not-found' =>
          'The default Firestore database is not created for this Firebase project.',
        'permission-denied' =>
          'Firestore denied access. Check that the deployed rules allow this signed-in user.',
        _ =>
          'Could not save your profile. Check your connection and try again.',
      };
      setState(() => _errorMessage = message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Could not save your profile. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
    final needsName = widget.initialDisplayName.trim().isEmpty;
    return AuthPageFrame(
      title: 'Choose your username',
      subtitle: 'Create a unique username people can use to find you.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (needsName) ...[
                AuthTextField(
                  controller: _nameController,
                  label: 'Full name',
                  hint: 'Your name',
                  icon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => _nameWasEdited = true,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your name.'
                      : null,
                ),
                const SizedBox(height: 14),
              ],
              AuthTextField(
                controller: _usernameController,
                label: 'Username',
                hint: 'yourname',
                icon: Icons.alternate_email_rounded,
                textInputAction: widget.needsPhoneNumber
                    ? TextInputAction.next
                    : TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!widget.needsPhoneNumber) _submit();
                },
                validator: UserProfileAdapter.validateUsername,
              ),
              const Padding(
                padding: EdgeInsets.only(left: 4, top: 7),
                child: Text(
                  '3–20 characters: letters, numbers, dots, or underscores.',
                  style: TextStyle(color: AuthColors.muted, fontSize: 12),
                ),
              ),
              if (widget.needsPhoneNumber) ...[
                const SizedBox(height: 16),
                AuthCountryCodePicker(
                  onChanged: (dialCode) => setState(() {
                    _countryDialCode = dialCode;
                    _phoneWasEdited = true;
                  }),
                ),
                const SizedBox(height: 12),
                AuthTextField(
                  controller: _phoneController,
                  label: 'Phone number',
                  hint: 'Enter number without country code',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => _phoneWasEdited = true,
                  validator: _validateLocalPhoneNumber,
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                AuthInlineError(message: _errorMessage!),
              ],
              const SizedBox(height: 22),
              AuthPrimaryButton(
                label: 'Continue',
                onPressed: _submit,
                isLoading: _isSubmitting,
              ),
            ],
          ),
        ),
      ),
      footer: Column(
        children: [
          const Text(
            'Your username is visible to other users. Your phone number stays private.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AuthColors.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          TextButton(
            onPressed: _isSubmitting
                ? null
                : () => FirebaseAuthAdapter().signOut(),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
