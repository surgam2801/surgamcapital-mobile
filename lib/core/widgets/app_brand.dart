import 'package:flutter/material.dart';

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
      final showFullLogo =
          constraints.maxWidth >= height * _logoAspectRatio;
      return Semantics(
        label: 'Surgam Capital',
        image: true,
        child: ExcludeSemantics(
          child: Image.asset(
            showFullLogo ? logoAsset : markAsset,
            height: height,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
      );
    },
  );
}
