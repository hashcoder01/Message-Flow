import 'package:flutter/material.dart';

/// A login screen matching the supplied reference.
///
/// The blue header uses [CustomClipper] paths rather than an image. Its lower
/// edge is curved while the keyboard is hidden and changes to a straight line
/// automatically while the phone field has the keyboard open.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onContinue});

  final ValueChanged<String>? onContinue;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  late final AnimationController _headerAnimation;
  var _rememberMe = false;
  bool? _keyboardWasOpen;

  @override
  void initState() {
    super.initState();
    _headerAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (_keyboardWasOpen == keyboardOpen) return;

    _keyboardWasOpen = keyboardOpen;
    if (keyboardOpen) {
      _headerAnimation.forward();
    } else {
      _headerAnimation.reverse();
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _headerAnimation.dispose();
    super.dispose();
  }

  void _continue() => widget.onContinue?.call(_phoneController.text.trim());

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final headerHeight = keyboardOpen ? 130.0 : 188.0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              height: headerHeight,
              width: double.infinity,
              child: AnimatedBuilder(
                animation: _headerAnimation,
                builder: (context, _) => _LoginHeader(
                  straightProgress: Curves.easeInOutCubic.transform(
                    _headerAnimation.value,
                  ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final contentTop = keyboardOpen ? 16.0 : 32.0;
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(18, contentTop, 18, 18),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - contentTop - 18)
                            .clamp(0, double.infinity)
                            .toDouble(),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'You will get a code via sms.',
                            style: TextStyle(
                              color: Color(0xFF1C5776),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _continue(),
                            decoration: const InputDecoration(
                              isDense: true,
                              prefixIconConstraints: BoxConstraints(minWidth: 48),
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(left: 4, right: 6),
                                child: Text('🇬🇧  +44'),
                              ),
                              hintText: '20 1234 5629',
                              hintStyle: TextStyle(color: Color(0xFFB8C5CC)),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF24333A)),
                              ),
                              focusedBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(0xFF18ADE8),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 11),
                          Row(
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: _rememberMe,
                                  onChanged: (value) {
                                    setState(() => _rememberMe = value ?? false);
                                  },
                                  activeColor: const Color(0xFF18ADE8),
                                  side: const BorderSide(
                                    color: Color(0xFFB4C0C5),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Text(
                                'Remember me',
                                style: TextStyle(
                                  color: Color(0xFF263A44),
                                  fontSize: 11,
                                ),
                              ),
                              const Spacer(),
                              Material(
                                color: const Color(0xFF20ADE8),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: _continue,
                                  customBorder: const CircleBorder(),
                                  child: const SizedBox(
                                    width: 46,
                                    height: 46,
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 25,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.straightProgress});

  /// 0.0 is the idle curve; 1.0 is the straight keyboard-open edge.
  final double straightProgress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(
          clipper: LoginHeaderClipper(straightProgress: straightProgress),
          child: const ColoredBox(color: Color(0xFF18ADE8)),
        ),
        ClipPath(
          clipper: LoginHeaderBandClipper(straightProgress: straightProgress),
          child: const ColoredBox(color: Color(0xFFEAF8FF)),
        ),
        const Positioned(
          left: 20,
          top: 25,
          child: Text(
            'Login',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        Positioned(
          right: 16,
          top: 21,
          child: FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              backgroundColor: const Color(0xFFEAF8FF),
              foregroundColor: const Color(0xFF1688B7),
              elevation: 0,
              textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
            child: const Text('Register'),
          ),
        ),
        const Positioned(
          left: 20,
          top: 61,
          child: Text(
            'Enter your\nmobile phone',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}

/// Interpolates from a curved blue edge to a straight keyboard-open edge.
class LoginHeaderClipper extends CustomClipper<Path> {
  const LoginHeaderClipper({required this.straightProgress});

  final double straightProgress;

  @override
  Path getClip(Size size) {
    const rightBottom = 102.0;
    final leftBottom = _mix(size.height * .67, rightBottom, straightProgress);
    final controlY = _mix(size.height * .82, rightBottom, straightProgress);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, rightBottom)
      ..quadraticBezierTo(size.width * .56, controlY, 0, leftBottom);

    return path..close();
  }

  @override
  bool shouldReclip(covariant LoginHeaderClipper oldClipper) {
    return oldClipper.straightProgress != straightProgress;
  }
}

/// A filled soft band beneath the main path, never a simple line/stroke.
class LoginHeaderBandClipper extends CustomClipper<Path> {
  const LoginHeaderBandClipper({required this.straightProgress});

  final double straightProgress;

  @override
  Path getClip(Size size) {
    const topRight = 102.0;
    const bottomStraight = 130.0;
    final topLeft = _mix(size.height * .67, topRight, straightProgress);
    final topControl = _mix(size.height * .82, topRight, straightProgress);
    final bottomLeft = _mix(
      size.height * .81,
      bottomStraight,
      straightProgress,
    );
    final bottomControl = _mix(
      size.height,
      bottomStraight,
      straightProgress,
    );
    final bottomRight = _mix(128, bottomStraight, straightProgress);
    final path = Path()
      ..moveTo(0, topLeft)
      ..quadraticBezierTo(size.width * .56, topControl, size.width, topRight)
      ..lineTo(size.width, bottomRight)
      ..quadraticBezierTo(
        size.width * .56,
        bottomControl,
        0,
        bottomLeft,
      );
    return path..close();
  }

  @override
  bool shouldReclip(covariant LoginHeaderBandClipper oldClipper) {
    return oldClipper.straightProgress != straightProgress;
  }
}

double _mix(double from, double to, double progress) {
  return from + (to - from) * progress;
}
