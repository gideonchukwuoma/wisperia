import 'package:flutter/material.dart';
import 'package:wisperia/app/constants/app_svgs.dart';
import 'package:wisperia/core/utils/extensions.dart';
import 'package:wisperia/core/widgets/bounce_scale.dart';
import 'package:wisperia/core/widgets/image_view.dart';
import 'package:wisperia/core/widgets/wisperia_loading_indicator.dart';

class WisperiaPageLoader extends StatelessWidget {
  const WisperiaPageLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        BounceScale(
          min: 0.9,
          max: 1.1,
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          animate: true,
          child: ImageView.svg(
            AppSvgs.appIcon,
            color: context.colorScheme.primary,
            width: 120,
            height: 120,
            fit: BoxFit.contain,
            placeholderWidget: (p0, p1) => WisperiaLoadingIndicator(),
          ),
        ),
        Center(child: WisperiaLoadingIndicator()),
      ],
    );
  }
}
