import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../app/providers/user_preferences_providers.dart';
import '../../../navigation/presentation/screens/main_shell_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const routeName = 'onboarding';
  static const routePath = '/onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const _slideDuration = Duration(seconds: 5);

  final _pageController = PageController();
  late final AnimationController _progressController;
  Timer? _autoAdvanceTimer;
  int _currentPage = 0;

  static const _slides = <_OnboardingSlideData>[
    _OnboardingSlideData(
      title: 'Build Better Days',
      description: 'Daily quotes curated for focus, discipline, and growth.',
      icon: CupertinoIcons.sparkles,
      gradient: [Color(0xFFEEF2FF), Color(0xFFDDE7FF)],
    ),
    _OnboardingSlideData(
      title: 'Save What Moves You',
      description:
          'Favorite quotes instantly and revisit them anytime offline.',
      icon: CupertinoIcons.heart_circle_fill,
      gradient: [Color(0xFFFFF1E4), Color(0xFFFFE2C4)],
    ),
    _OnboardingSlideData(
      title: 'Share Beautiful Cards',
      description: 'Turn quotes into shareable visuals for social platforms.',
      icon: CupertinoIcons.photo_fill_on_rectangle_fill,
      gradient: [Color(0xFFE6FBF2), Color(0xFFCFF6E5)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: _slideDuration,
    );
    _startSlide(0);
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _progressController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Single entry point for all slide changes — resets progress and timer.
  void _startSlide(int page) {
    _autoAdvanceTimer?.cancel();
    _progressController.stop();
    _progressController.reset();
    _progressController.forward();
    _autoAdvanceTimer = Timer(_slideDuration, _onTimerFired);
  }

  void _onTimerFired() {
    if (!mounted) return;
    final next = (_currentPage + 1) % _slides.length;
    _navigateToPage(next);
  }

  void _navigateToPage(int page) {
    if (!mounted) return;
    setState(() => _currentPage = page);
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeInOutCubic,
    );
    _startSlide(page);
  }

  Future<void> _completeOnboarding() async {
    HapticFeedback.mediumImpact();
    _autoAdvanceTimer?.cancel();
    await ref.read(onboardingCompletedProvider.notifier).complete();
    if (!mounted) return;
    context.go(MainShellScreen.routePath);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    // Only handle manual swipes — programmatic changes already
                    // update _currentPage before the animation starts.
                    if (index != _currentPage) {
                      setState(() => _currentPage = index);
                      _startSlide(index);
                    }
                  },
                  itemCount: _slides.length,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.xl),
                        _AnimatedSlideIcon(slide: slide),
                        const SizedBox(height: AppSpacing.xxl),
                        Text(slide.title, style: textTheme.headlineSmall),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          slide.description,
                          style: textTheme.bodyLarge?.copyWith(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.kcTextSecondaryDark
                                : AppColors.kcTextSecondaryLight,
                          ),
                        ),
                        const Spacer(),
                      ],
                    );
                  },
                ),
              ),
              // Progress bars live OUTSIDE the PageView so there is exactly
              // one set of bars driven by a single AnimationController.
              _ProgressBars(
                currentPage: _currentPage,
                totalPages: _slides.length,
                progressAnimation: _progressController,
              ),
              const SizedBox(height: AppSpacing.xl),
              // CTA only visible on the final slide.
              AnimatedOpacity(
                opacity: _currentPage == _slides.length - 1 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _currentPage == _slides.length - 1
                        ? _completeOnboarding
                        : null,
                    child: const Text('Get Started'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedSlideIcon extends StatefulWidget {
  const _AnimatedSlideIcon({required this.slide});

  final _OnboardingSlideData slide;

  @override
  State<_AnimatedSlideIcon> createState() => _AnimatedSlideIconState();
}

class _AnimatedSlideIconState extends State<_AnimatedSlideIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -8 * t),
          child: Transform.scale(scale: 1 + (0.04 * t), child: child),
        );
      },
      child: Container(
        height: 280,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: widget.slide.gradient),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Center(
          child: Icon(widget.slide.icon, size: 96, color: AppColors.kcPrimary),
        ),
      ),
    );
  }
}

class _ProgressBars extends StatelessWidget {
  const _ProgressBars({
    required this.currentPage,
    required this.totalPages,
    required this.progressAnimation,
  });

  final int currentPage;
  final int totalPages;
  final Animation<double> progressAnimation;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.kcBorderDark
        : AppColors.kcBorderLight;

    return Row(
      children: List.generate(totalPages, (index) {
        final isCurrent = index == currentPage;
        final isCompleted = index < currentPage;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == totalPages - 1 ? 0 : AppSpacing.md,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 8,
                child: AnimatedBuilder(
                  animation: progressAnimation,
                  builder: (context, _) {
                    final value = isCompleted
                        ? 1.0
                        : isCurrent
                        ? progressAnimation.value
                        : 0.0;
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: trackColor,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.kcPrimary,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
}
