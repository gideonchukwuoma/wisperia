import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wisperia/app/constants/app_pngs.dart';
import 'package:wisperia/core/widgets/bounce_scale.dart';
import 'package:wisperia/core/widgets/image_view.dart';
import 'package:wisperia/core/widgets/platform/platform_scaffold.dart';

import '../../../navigation/presentation/screens/main_shell_screen.dart';
import '../../../onboarding/presentation/screens/onboarding_screen.dart';
import '../../viewmodels/splash_viewmodel.dart';

/// Animated brand splash. Routing is owned by [SplashViewmodel]; this widget
/// only renders the logo animation and reacts to the resolved destination.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const routeName = 'splash';
  static const routePath = '/';

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDestinationResolved(SplashDestination destination) {
    switch (destination) {
      case SplashDestination.main:
        context.go(MainShellScreen.routePath);
      case SplashDestination.onboarding:
        context.go(OnboardingScreen.routePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(splashViewmodelProvider, (previous, next) {
      if (next != null) {
        _onDestinationResolved(next);
      }
    });

    return PlatformScaffold(
      body: Column(
        crossAxisAlignment: .center,
        mainAxisAlignment: .center,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.all(40.0),
            child: ScaleTransition(
              scale: CurvedAnimation(
                parent: _controller,
                curve: Curves.elasticOut,
              ),
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _controller,
                  curve: Curves.easeIn,
                ),
                child: BounceScale(
                  child: Center(
                    child: ImageView.asset(
                      AppPngs.appWordLogo,

                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Center(
          //   child: ScaleTransition(
          //     scale: CurvedAnimation(
          //       parent: _controller,
          //       curve: Curves.elasticOut,
          //     ),
          //     child: FadeTransition(
          //       opacity: CurvedAnimation(
          //         parent: _controller,
          //         curve: Curves.easeIn,
          //       ),
          //       child: Text(
          //         'Wisperia',
          //         style: Theme.of(context).textTheme.displaySmall?.copyWith(
          //           fontWeight: FontWeight.w800,
          //           color: isDarkMode
          //               ? AppColors.kcSurfaceLight
          //               : AppColors.kcPrimary,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
