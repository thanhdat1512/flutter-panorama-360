import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PhoneFrame extends StatefulWidget {
  final Widget child;

  const PhoneFrame({super.key, required this.child});

  @override
  State<PhoneFrame> createState() => _PhoneFrameState();
}

class _PhoneFrameState extends State<PhoneFrame> {
  // Default to Fullscreen on desktop for best panoramic immersion, with 1-click toggle to Phone Mockup
  bool _mockupMode = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktopOrWeb = size.width > 680;

    if (!isDesktopOrWeb) {
      return widget.child;
    }

    if (!_mockupMode) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Stack(
          children: [
            Positioned.fill(child: widget.child),

            // Top-right Floating Switcher to Phone Mockup
            Positioned(
              top: 16,
              right: 16,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () {
                    setState(() {
                      _mockupMode = true;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.darkMidnight.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.phone_iphone_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Phone Preview',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Phone Mockup Mode with Responsive Dynamic Auto-Fit (Never Overflows)
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = constraints.maxHeight;
        final availableWidth = constraints.maxWidth;

        // Base phone aspect ratio ~ 9 : 19.5 (412 x 890)
        const baseWidth = 412.0;
        const baseHeight = 880.0;
        const aspectRatio = baseWidth / baseHeight;

        // Reserve vertical padding for desktop frame
        final maxFrameHeight = math.max(300.0, availableHeight - 48.0);
        final calcHeight = math.min(baseHeight, maxFrameHeight);
        final calcWidth = math.min(calcHeight * aspectRatio, availableWidth - 32.0);
        final frameHeight = calcWidth / aspectRatio;
        // final scale = frameHeight / baseHeight;

        return Scaffold(
          backgroundColor: const Color(0xFFE8ECEF),
          body: Stack(
            children: [
              // Subtle ambient gradient wallpaper
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0.0, -0.3),
                      radius: 1.2,
                      colors: [
                        Color(0xFFF4F6F9),
                        Color(0xFFDFE4EA),
                        Color(0xFFCDD4DF),
                      ],
                    ),
                  ),
                ),
              ),

              // Responsive Centered Phone Device
              Center(
                child: SizedBox(
                  width: calcWidth,
                  height: frameHeight,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Container(
                      width: baseWidth,
                      height: baseHeight,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(54),
                        color: Colors.black,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF001550).withValues(alpha: 0.22),
                            blurRadius: 40,
                            spreadRadius: 4,
                            offset: const Offset(0, 20),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(
                          color: const Color(0xFF2C323B),
                          width: 5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(48),
                        child: Stack(
                          children: [
                            // Child Application with custom top & bottom safe padding
                            Positioned.fill(
                              child: MediaQuery(
                                data: MediaQuery.of(context).copyWith(
                                  padding: const EdgeInsets.only(
                                    top: 44,
                                    bottom: 28,
                                  ),
                                  viewPadding: const EdgeInsets.only(
                                    top: 44,
                                    bottom: 28,
                                  ),
                                ),
                                child: widget.child,
                              ),
                            ),

                            // Top Dynamic Island Pill (Properly positioned above content)
                            Positioned(
                              top: 10,
                              left: 0,
                              right: 0,
                              child: IgnorePointer(
                                child: Center(
                                  child: Container(
                                    width: 116,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 9,
                                          height: 9,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF151922),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Container(
                                          width: 11,
                                          height: 11,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF0B1426),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: const Color(0xFF1E293B),
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Bottom Home Indicator Bar
                            Positioned(
                              bottom: 8,
                              left: 0,
                              right: 0,
                              child: IgnorePointer(
                                child: Center(
                                  child: Container(
                                    width: 130,
                                    height: 4.5,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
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

              // Floating Controls Bar (Bottom Right)
              Positioned(
                bottom: 20,
                right: 20,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton.extended(
                      heroTag: 'fullscreen_btn',
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      icon: const Icon(Icons.fullscreen_rounded, size: 22),
                      label: const Text(
                        'Full Screen 360',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onPressed: () {
                        setState(() {
                          _mockupMode = false;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
