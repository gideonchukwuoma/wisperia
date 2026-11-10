import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wisperia/core/utils/extensions.dart';

import '../../../../app/constants/app_anims.dart';
import '../../../../app/constants/app_colors.dart';
import '../../../../app/constants/app_spacing.dart';
import '../../../../core/widgets/app_dot_lottie.dart';
import '../../../../core/widgets/platform/platform_button.dart';
import '../../../../core/widgets/platform/platform_scaffold.dart';
import '../../../navigation/presentation/screens/main_shell_screen.dart';
import '../../viewmodels/onboarding_viewmodel.dart';

/// Stacked-card onboarding slides. All cycling/swipe behavior lives in
/// [OnboardingViewmodel]; this widget renders the stack and drives the
/// progress animation.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const routeName = 'onboarding';
  static const routePath = '/onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;

  // Presentation-only slide content; the viewmodel works with indices.
  static const _slides = <_OnboardingSlideData>[
    _OnboardingSlideData(
      title: 'Build Better Days',
      description: 'Daily quotes curated for focus, discipline, and growth.',
      icon: CupertinoIcons.sparkles,
      gradient: [Color(0xFFEEF2FF), Color(0xFFDDE7FF)],
      animation: _SlideAnimation.meditation,
    ),
    _OnboardingSlideData(
      title: 'Save What Moves You',
      description:
          'Favorite quotes instantly and revisit them anytime offline.',
      icon: CupertinoIcons.heart_circle_fill,
      gradient: [Color(0xFFFFF1E4), Color(0xFFFFE2C4)],
      animation: _SlideAnimation.savedQuotes,
    ),
    _OnboardingSlideData(
      title: 'Share Beautiful Cards',
      description: 'Turn quotes into shareable visuals for social platforms.',
      icon: CupertinoIcons.photo_fill_on_rectangle_fill,
      gradient: [Color(0xFFE6FBF2), Color(0xFFCFF6E5)],
      animation: _SlideAnimation.share,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: OnboardingViewmodel.slideDuration,
    )..forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _restartProgress() {
    _progressController
      ..stop()
      ..reset()
      ..forward();
  }

  Future<void> _completeOnboarding() async {
    HapticFeedback.mediumImpact();
    await ref.read(onboardingViewmodelProvider.notifier).complete();
    if (!mounted) return;
    context.go(MainShellScreen.routePath);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingViewmodelProvider);
    final viewmodel = ref.read(onboardingViewmodelProvider.notifier);

    // Restart the progress bar whenever a new slide becomes current.
    ref.listen(
      onboardingViewmodelProvider.select((value) => value.slideEpoch),
      (previous, next) => _restartProgress(),
    );

    viewmodel.attachViewportWidth(MediaQuery.sizeOf(context).width);

    return PlatformScaffold(
      // Builder so bar insets resolve inside the scaffold body.
      body: Builder(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(AppSpacing.xl) + context.barInsets,
          child: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  onPanUpdate: (details) =>
                      viewmodel.onDragUpdate(details.delta.dx),
                  onPanEnd: (_) {
                    if (viewmodel.onDragEnd()) {
                      HapticFeedback.mediumImpact();
                    }
                  },
                  child: Stack(
                    children: [
                      for (int i = state.order.length - 1; i >= 0; i--)
                        _StackedSlideCard(
                          key: ValueKey(state.order[i]),
                          slide: _slides[state.order[i]],
                          depth: i,
                          dragDx: i == 0 ? state.dragDx : 0,
                          isDismissing: i == 0 && state.isDismissing,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _ProgressBars(
                currentPage: state.currentPage,
                totalPages: _slides.length,
                progressAnimation: _progressController,
              ),
              const SizedBox(height: AppSpacing.xl),
              // CTA only visible on the final slide.
              AnimatedOpacity(
                opacity: state.isLastSlide ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: SizedBox(
                  width: double.infinity,
                  child: PlatformButton(
                    onPressed: state.isLastSlide ? _completeOnboarding : null,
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

class _StackedSlideCard extends StatelessWidget {
  const _StackedSlideCard({
    super.key,
    required this.slide,
    required this.depth,
    required this.dragDx,
    required this.isDismissing,
  });

  final _OnboardingSlideData slide;
  final int depth;
  final double dragDx;
  final bool isDismissing;

  // Top card fades out while dismissing/dragging; back cards sit slightly
  // dimmed so promotion to the top reads as a subtle fade-in.
  double get _opacity {
    if (depth == 0) {
      if (isDismissing) return 0.0;
      return (1 - (dragDx.abs() / 600)).clamp(0.55, 1.0);
    }
    return depth == 1 ? 0.85 : 0.7;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      left: depth == 0 ? dragDx : 0,
      right: depth == 0 ? -dragDx : 0,
      top: depth * 14.0,
      bottom: 0,
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        child: Transform.scale(
          scale: 1 - (depth * 0.04),
          child: _SlideCardBody(slide: slide),
        ),
      ),
    );
  }
}

class _SlideCardBody extends StatelessWidget {
  const _SlideCardBody({required this.slide});

  final _OnboardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? AppColors.kcBorderDark : AppColors.kcBorderLight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 20,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _AnimatedSlideIcon(slide: slide)),
          const SizedBox(height: AppSpacing.xxl),
          Text(slide.title, style: textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Text(
            slide.description,
            style: textTheme.bodyLarge?.copyWith(
              color: isDark
                  ? AppColors.kcTextSecondaryDark
                  : AppColors.kcTextSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gradient animation panel with a gentle floating motion. Shows the
/// slide's Lottie animation, falling back to the original icon if the
/// asset fails to load.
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

  /// Original icon visual, kept as the fallback when Lottie fails.
  Widget get _iconFallback => Center(
    child: Icon(widget.slide.icon, size: 96, color: AppColors.kcPrimary),
  );

  Widget _buildAnimation() {
    switch (widget.slide.animation) {
      case _SlideAnimation.meditation:
        return AppDotLottie(
          asset: AppAnims.meditation,
          fallback: _iconFallback,
        );
      case _SlideAnimation.savedQuotes:
        // Bookmark overlapping a heart that leans toward the north-east.
        // The lean is applied via [animationBuilder] so the fallback icon
        // stays upright if the animation fails to load.
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: const Offset(26, 22),
              child: AppDotLottie(
                asset: AppAnims.heart,
                width: 150,
                height: 150,
                fallback: _iconFallback,
                animationBuilder: (animation) =>
                    Transform.rotate(angle: -0.4, child: animation),
              ),
            ),
            Transform.translate(
              offset: const Offset(-28, -26),
              child: const AppDotLottie(
                asset: AppAnims.bookmark,
                width: 130,
                height: 130,
              ),
            ),
          ],
        );
      case _SlideAnimation.share:
        return AppDotLottie(asset: AppAnims.share, fallback: _iconFallback);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fadeColor = widget.slide.gradient.last;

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
        width: double.infinity,
        height: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: widget.slide.gradient),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Center(child: _buildAnimation()),
            ),

            // Blurred gradient at the bottom so the animation appears to
            // fade into the panel background.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 72,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          fadeColor.withValues(alpha: 0),
                          fadeColor.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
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

/// Which Lottie animation a slide displays.
enum _SlideAnimation { meditation, savedQuotes, share }

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.animation,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final _SlideAnimation animation;
}
