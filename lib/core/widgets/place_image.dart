import 'package:flutter/material.dart';
import '../../domain/photo_rules.dart';
import '../theme/app_theme.dart';

/// A photo from Cloudinary, with a loading box and a fallback if it fails.
class PlaceImage extends StatelessWidget {
  const PlaceImage(this.url,
      {super.key, this.width = 900, this.fit = BoxFit.cover, this.label});

  final String url;
  final int width;
  final BoxFit fit;
  final String? label;

  @override
  Widget build(BuildContext context) => Image.network(
        PhotoRules.optimize(url, width: width),
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: label,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(
                color: const Color(0xFFE8EBF1),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
        errorBuilder: (_, _, _) => Container(
          color: const Color(0xFFE8EBF1),
          child: const Center(
            child: Icon(Icons.image_not_supported_outlined,
                color: AppColors.muted),
          ),
        ),
      );
}