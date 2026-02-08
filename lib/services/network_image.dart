import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class PNetworkImage extends StatelessWidget {
  final String image;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const PNetworkImage(
    this.image, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: image,
        fit: fit,
        width: width ?? double.infinity,
        height: height ?? double.infinity,

        // Placeholder while loading
        placeholder: (context, url) => Container(
          color: Colors.grey.shade300,
          child: const Center(
            child: Icon(Icons.image, color: Colors.grey),
          ),
        ),

        // When image fails (no internet, 404, etc.)
        errorWidget: (context, url, error) => Container(
          color: Colors.grey.shade200,
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off, color: Colors.grey),
                SizedBox(height: 4),
                Text(
                  'Image unavailable',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
