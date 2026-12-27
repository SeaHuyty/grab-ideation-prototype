import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// A picture that fills its space, from an image URL or an asset path.
class EventImage extends StatelessWidget {
  const EventImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final String source;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (!source.startsWith('https://')) {
      return Image.asset(
        source,
        width: width,
        height: height,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
      );
    }
    return Image.network(
      source,
      width: width,
      height: height,
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (context, _, _) => Semantics(
        label: semanticLabel,
        image: true,
        child: Container(
          width: width,
          height: height,
          color: AppColors.border,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.mutedSmall,
          ),
        ),
      ),
    );
  }
}
