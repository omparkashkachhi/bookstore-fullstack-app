import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Read-only stars (supports half stars) or tappable when [onChanged] is set.
class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final ValueChanged<int>? onChanged;
  const RatingStars({super.key, required this.rating, this.size = 16, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final v = i + 1;
        final icon = rating >= v
            ? Icons.star_rounded
            : (rating >= v - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded);
        final star = Icon(icon, size: size, color: AppColors.accent);
        return onChanged == null
            ? star
            : GestureDetector(onTap: () => onChanged!(v), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: star));
      }),
    );
  }
}
