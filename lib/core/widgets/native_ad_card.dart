import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/constants/app_ad_units.dart';
import '../../app/constants/app_colors.dart';
import '../../app/constants/app_spacing.dart';
import '../../app/providers/ads_providers.dart';

/// Full-width AdMob native ad (Google's small template) styled to sit among
/// quote cards: same surface, border and corner radius, themed text.
///
/// Collapses to nothing until consent allows ads and one has loaded, and
/// during a rewarded ad-free break. Reloads when the theme brightness
/// changes, since template colours are fixed at load time.
class NativeAdCard extends ConsumerStatefulWidget {
  const NativeAdCard({super.key});

  @override
  ConsumerState<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends ConsumerState<NativeAdCard> {
  // Google's recommended width bounds for the small template; the height
  // sits inside its 90–200 range.
  static const _minWidth = 320.0;
  static const _maxWidth = 400.0;
  static const _height = 120.0;
  static const _radius = 20.0;

  NativeAd? _ad;
  bool _isLoaded = false;
  Brightness? _loadedBrightness;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (brightness != _loadedBrightness) _load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  void _load() {
    _discard();
    if (!ref.read(adsControllerProvider).showAds) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    _loadedBrightness = Theme.of(context).brightness;
    final textColor = isDark
        ? AppColors.kcTextPrimaryDark
        : AppColors.kcTextPrimaryLight;
    final mutedColor = isDark
        ? AppColors.kcTextSecondaryDark
        : AppColors.kcTextSecondaryLight;

    _ad = NativeAd(
      adUnitId: AppAdUnits.native,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: isDark
            ? AppColors.kcSurfaceDark
            : AppColors.kcQuoteCard,
        cornerRadius: _radius,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: AppColors.kcPrimary,
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: textColor,
          style: NativeTemplateFontStyle.bold,
          size: 15,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: mutedColor,
          size: 13,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: mutedColor,
          size: 13,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _ad = null;
            _loadedBrightness = null;
          });
        },
      ),
    )..load();
  }

  /// Drops the current ad; its AdWidget unmounts on the next frame, so the
  /// dispose is deferred until then.
  void _discard() {
    final ad = _ad;
    _ad = null;
    _isLoaded = false;
    _loadedBrightness = null;
    if (ad != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ad.dispose());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(adsControllerProvider.select((ads) => ads.showAds), (
      previous,
      showAds,
    ) {
      setState(showAds ? _load : _discard);
    });

    final ad = _isLoaded ? _ad : null;
    if (ad == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = min(constraints.maxWidth, _maxWidth);
          return Center(
            child: Container(
              height: _height,
              constraints: BoxConstraints(
                minWidth: min(_minWidth, maxWidth),
                maxWidth: maxWidth,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                border: Border.all(
                  color: isDark
                      ? AppColors.kcBorderDark
                      : AppColors.kcBorderLight,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: AdWidget(ad: ad),
            ),
          );
        },
      ),
    );
  }
}
