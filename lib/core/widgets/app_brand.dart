import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class AppBrand extends StatelessWidget {
  const AppBrand({super.key, this.compact = false});

  static const logoAsset = 'assets/branding/surgam_logo.png';
  static const markAsset = 'assets/branding/surgam_mark.png';

  /// Width / height of [logoAsset].
  static const _logoAspectRatio = 822 / 248;

  final bool compact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = compact ? 36.0 : 56.0;
      final showFullLogo = constraints.maxWidth >= height * _logoAspectRatio;
      final image = Image.asset(
        showFullLogo ? logoAsset : markAsset,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      );
      // The navy logo needs a light plate on dark backgrounds.
      final onDark = AppColors.palette.brightness == Brightness.dark;
      return Semantics(
        label: 'Surgam Capital',
        image: true,
        child: ExcludeSemantics(
          child: onDark
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: image,
                  ),
                )
              : image,
        ),
      );
    },
  );
}
