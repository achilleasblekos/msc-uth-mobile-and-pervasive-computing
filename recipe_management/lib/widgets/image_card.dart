import 'dart:convert';
import 'package:flutter/material.dart';

class ImageCard extends StatelessWidget {
  final String? base64;
  final double width;
  final double height;
  final double borderRadius;

  const ImageCard({
    super.key,
    required this.base64,
    this.width = 120,
    this.height = 120,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    if (base64 != null && base64!.isNotEmpty) {
      return Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: const Offset(2, 2),
            ),
          ],
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Image.memory(
            base64Decode(base64!),
            fit: BoxFit.cover,
            width: width,
            height: height,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.broken_image, size: 50);
            },
          ),
        ),
      );
    } else {
      return const Icon(Icons.image_not_supported, size: 50);
    }
  }
}
