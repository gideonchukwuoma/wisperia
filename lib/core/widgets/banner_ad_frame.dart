import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/constants/app_ad_units.dart';
import '../../app/providers/ads_providers.dart';
import '../utils/extensions.dart';

/// Pins an anchored adaptive AdMob banner to the bottom of [child].
///
/// iOS: the banner floats just above the liquid glass tab bar, and the bottom
/// inset seen by [child] grows by the banner height so screens using
/// `context.barInsets` keep their content clear of it. Elsewhere the banner
/// sits in a column directly above the Material navigation bar.
///
/// Nothing is shown until consent allows ads and a banner has loaded, and
/// the banner is removed during a rewarded ad-free break. The
/// tree around [child] never changes shape, so tab state survives the banner
/// appearing. Must be built inside the scaffold body to read bar insets.
class BannerAdFrame extends ConsumerStatefulWidget {
  const BannerAdFrame({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<BannerAdFrame> createState() => _BannerAdFrameState();
}

class _BannerAdFrameState extends ConsumerState<BannerAdFrame> {
  BannerAd? _banner;
  bool _isLoaded = false;

  /// Width the current banner was sized for; a change (rotation, foldable
  /// unfolding, split view, side navigation) triggers a reload at the new
  /// width.
  int? _requestedWidth;

  /// Width the frame is laid out at, which is narrower than the screen when
  /// a side navigation sits beside it.
  int? _availableWidth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIfNeeded();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  Future<void> _loadIfNeeded() async {
    final width = _availableWidth;
    if (!ref.read(adsControllerProvider).showAds || width == null) return;
    if (width == _requestedWidth) return;
    _requestedWidth = width;

    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null || width != _requestedWidth) return;

    // The old banner's AdWidget stays mounted until the next frame, so only
    // dispose it once the replacement has been built.
    final previous = _banner;
    WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
    setState(() {
      _isLoaded = false;
      _banner = BannerAd(
        adUnitId: AppAdUnits.banner,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _isLoaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            if (!mounted) return;
            setState(() {
              _banner = null;
              _requestedWidth = null;
            });
          },
        ),
      )..load();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(adsControllerProvider.select((ads) => ads.showAds), (
      previous,
      showAds,
    ) {
      if (showAds) {
        _loadIfNeeded();
        return;
      }
      final banner = _banner;
      setState(() {
        _banner = null;
        _isLoaded = false;
        _requestedWidth = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => banner?.dispose());
    });

    final banner = _isLoaded ? _banner : null;
    final bannerHeight = banner?.size.height.toDouble() ?? 0;
    final bannerView = banner == null
        ? null
        : ColoredBox(
            color: context.theme.scaffoldBackgroundColor,
            child: SizedBox(
              width: double.infinity,
              height: bannerHeight,
              child: Center(
                child: SizedBox(
                  width: banner.size.width.toDouble(),
                  height: bannerHeight,
                  child: AdWidget(ad: banner),
                ),
              ),
            ),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.truncate();
        if (width != _availableWidth) {
          _availableWidth = width;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _loadIfNeeded();
          });
        }
        return _layout(context, bannerView, bannerHeight);
      },
    );
  }

  /// Floats the banner above the glass tab bar on iOS; stacks it above the
  /// Material navigation bar elsewhere.
  Widget _layout(
    BuildContext context,
    Widget? bannerView,
    double bannerHeight,
  ) {
    if (context.isIOS) {
      final media = MediaQuery.of(context);
      return Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  bottom: media.padding.bottom + bannerHeight,
                ),
              ),
              child: widget.child,
            ),
          ),
          if (bannerView != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: media.padding.bottom,
              child: bannerView,
            ),
        ],
      );
    }

    return Column(
      children: [
        Expanded(child: widget.child),
        ?bannerView,
      ],
    );
  }
}
