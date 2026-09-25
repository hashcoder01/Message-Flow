import 'package:flutter/material.dart';

import 'LoginScreen.dart';

/// Replace the existing `lib/Screens/introScreen.dart` with this file.
///
/// Example:
/// Navigator.of(context).push(
///   MaterialPageRoute(
///     builder: (_) => IntroScreen(
///       onCompleted: () => Navigator.of(context).pop(),
///     ),
///   ),
/// );
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, this.onCompleted});

  /// Called when the user presses Skip or Next on page four.
  final VoidCallback? onCompleted;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  static const _pages = <_OnboardingPageData>[
    _OnboardingPageData(
      imageAsset: 'assets/images/intro1.png',
      imageWidth: 280,
      imageHeight: 250,
      topMargin: 120,
      title: 'Group Chatting',
      description: 'Connect with multiple members in group chats.',
    ),
    _OnboardingPageData(
      imageAsset: 'assets/images/intro2.png',
      imageWidth: 260,
      imageHeight: 250,
      topMargin: 120,
      title: 'Video And Voice Calls',
      description: 'Instantly connect via video and voice calls.',
    ),
    _OnboardingPageData(
      imageAsset: 'assets/images/intro3.png',
      imageWidth: 280,
      imageHeight: 250,
      topMargin: 100,
      title: 'Message Encryption',
      description: 'Ensure privacy with encrypted messages.',
    ),
    _OnboardingPageData(
      imageAsset: 'assets/images/intro4.png',
      imageWidth: 280,
      imageHeight: 250,
      topMargin: 100,
      title: 'Cross-Platform Compatibility',
      description: 'Access chats on any device seamlessly.',
    ),
  ];

  final PageController _pageController = PageController();
  var _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    if (_currentPage == _pages.length - 1) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _skip() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // Do not set a white/black background here. Scaffold uses the active
      // theme's surface color, which remains visible above the painted curves.
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: OnboardingBackgroundPainter(
              isDark: isDark,
              themeBackground: theme.scaffoldBackgroundColor,
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final controlsHeight = (constraints.maxHeight * .28)
                    .clamp(150.0, 220.0)
                    .toDouble();

                return Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        itemCount: 4,
                        controller: _pageController,
                        onPageChanged: (index) {
                          setState(() => _currentPage = index);
                        },
                        itemBuilder: (context, index) {
                          return OnboardingPage(data: _pages[index]);
                        },
                      ),
                    ),
                    SizedBox(
                      height: controlsHeight,
                      child: _OnboardingControls(
                        currentPage: _currentPage,
                        pageCount: _pages.length,
                        onNext: _goToNextPage,
                        onSkip: _skip,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingBackgroundPainter extends CustomPainter {
  const OnboardingBackgroundPainter({
    required this.isDark,
    required this.themeBackground,
  });

  static const Color _mainBlue = Color(0xFFC4EDFF);

  final bool isDark;
  final Color themeBackground;

  @override
  void paint(Canvas canvas, Size size) {
    // Deliberately leave the upper part of the canvas untouched. This lets the
    // app's actual light or dark theme show through it.
    final mainTop = _mainCurve(size);
    canvas.drawPath(mainTop, Paint()..color = _mainBlue);

    final secondaryBand = _secondaryBand(size);
    final secondaryColor = Color.lerp(
      isDark ? themeBackground : Colors.white,
      _mainBlue,
      isDark ? .22 : .30,
    )!;
    canvas.drawPath(secondaryBand, Paint()..color = secondaryColor);
  }

  Path _mainCurve(Size size) {
    final path = Path()..moveTo(0, size.height * .585);
    path.quadraticBezierTo(
      size.width * .21,
      size.height * .715,
      size.width * .52,
      size.height * .690,
    );
    path.quadraticBezierTo(
      size.width * .83,
      size.height * .675,
      size.width,
      size.height * .545,
    );
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  Path _secondaryBand(Size size) {
    // Its top follows the same organic character as the main curve; the lower
    // edge meets the main blue shape, making this a filled layer rather than a
    // stroke or a straight border.
    final path = Path()..moveTo(0, size.height * .495);
    path.quadraticBezierTo(
      size.width * .22,
      size.height * .635,
      size.width * .52,
      size.height * .610,
    );
    path.quadraticBezierTo(
      size.width * .83,
      size.height * .595,
      size.width,
      size.height * .455,
    );
    path
      ..lineTo(size.width, size.height * .545)
      ..quadraticBezierTo(
        size.width * .83,
        size.height * .675,
        size.width * .52,
        size.height * .690,
      )
      ..quadraticBezierTo(
        size.width * .21,
        size.height * .715,
        0,
        size.height * .585,
      )
      ..close();
    return path;
  }

  @override
  bool shouldRepaint(covariant OnboardingBackgroundPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.themeBackground != themeBackground;
  }
}

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark
        ? const Color(0xFFE9F8FF)
        : const Color(0xFF075C8B);
    final descriptionColor = isDark
        ? const Color(0xFFD1ECF9)
        : const Color(0xFF34718E);

    return LayoutBuilder(
      builder: (context, constraints) {
        // The values below are deliberately stored per page above, so you can
        // make any intro image larger/smaller without changing the layout.
        // On small screens they contract before content can overflow.
        final topMargin = data.topMargin
            .clamp(28.0, constraints.maxHeight * .28)
            .toDouble();
        final safeImageHeight = (constraints.maxHeight - topMargin - 92)
            .clamp(72.0, data.imageHeight)
            .toDouble();
        final safeImageWidth = data.imageWidth
            .clamp(72.0, constraints.maxWidth)
            .toDouble();

        return Padding(
          padding: EdgeInsets.fromLTRB(35, topMargin, 35, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // This remains in the transparent, upper area above the curve.
              SizedBox(
                width: safeImageWidth,
                height: safeImageHeight,
                child: Image.asset(
                  data.imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data.description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: descriptionColor, fontSize: 18),
              ),
              const Spacer(),
            ],
          ),
        );
      },
    );
  }
}

class _OnboardingControls extends StatelessWidget {
  const _OnboardingControls({
    required this.currentPage,
    required this.pageCount,
    required this.onNext,
    required this.onSkip,
  });

  final int currentPage;
  final int pageCount;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 2, 25, 100),
      child: Align(
        // Keeps Skip, dots and Next 100px from the bottom, as requested.
        alignment: Alignment.bottomCenter,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1981AA),
                minimumSize: const Size(52, 40),
                padding: EdgeInsets.zero,
              ),
              child: const Text('Skip', style: TextStyle(fontSize: 18)),
            ),
            Row(
              children: List.generate(
                pageCount,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: currentPage == index
                        ? const Color(0xFF19AFE8)
                        : const Color(0xFF75D6F8),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            // Material(
            //   color: const Color(0xFFB2E7FA),
            //   shape: const CircleBorder(),
            //   child: InkWell(
            //     onTap: onNext,
            //     customBorder: const CircleBorder(),
            //     child: const SizedBox(
            //       width: 45,
            //       height: 45,
            //       child: Center(
            //         child: Text(
            //           'Next',
            //           style: TextStyle(
            //             color: Color(0xFF177FA7),
            //             fontSize: 10,
            //             fontWeight: FontWeight.w600,
            //           ),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            SizedBox(
              width: 80,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1981AA),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: onNext,
                child: Text(
                  'Next',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.imageAsset,
    required this.imageWidth,
    required this.imageHeight,
    required this.topMargin,
    required this.title,
    required this.description,
  });

  final String imageAsset;
  final double imageWidth;
  final double imageHeight;
  final double topMargin;
  final String title;
  final String description;
}
