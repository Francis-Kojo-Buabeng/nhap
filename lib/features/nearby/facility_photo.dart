import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// A hospital's photo, bundled or from the web. Without one, shows an icon, so
/// the layout never jumps or breaks. The name beside it says what it is, so
/// screen readers skip it.
class FacilityPhoto extends StatelessWidget {
  const FacilityPhoto(
    this.photoUrl, {
    required this.width,
    required this.height,
    super.key,
  });

  final String photoUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final empty = Container(
      width: width,
      height: height,
      color: AppColors.primaryTint,
      alignment: Alignment.center,
      child: const Icon(
        Icons.local_hospital_outlined,
        size: 28,
        color: AppColors.primary,
      ),
    );
    if (photoUrl.isEmpty) return empty;
    return Image(
      image: photoUrl.startsWith('assets/')
          ? AssetImage(photoUrl)
          : NetworkImage(photoUrl),
      width: width,
      height: height,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stack) => empty,
    );
  }
}
