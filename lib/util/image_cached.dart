import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CachedImage extends StatelessWidget {
  final String? imageURL;
  const CachedImage(this.imageURL, {super.key});

  @override
  Widget build(BuildContext context) {
    // Handle null or empty image URL
    if (imageURL == null || imageURL!.isEmpty) {
      return Container(
        color: Colors.grey.shade300,
        child: Icon(
          Icons.person,
          color: Colors.grey.shade600,
          size: 40,
        ),
      );
    }

    return CachedNetworkImage(
      fit: BoxFit.cover,
      imageUrl: imageURL!,
      progressIndicatorBuilder: (context, url, progress) {
        return Container(
          color: Colors.grey.shade200,
          child: Center(
            child: CircularProgressIndicator(
              value: progress.progress,
              color: Colors.black,
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorWidget: (context, url, error) => Container(
        color: Colors.grey.shade300,
        child: Icon(
          Icons.error_outline,
          color: Colors.grey.shade600,
          size: 40,
        ),
      ),
    );
  }
}
