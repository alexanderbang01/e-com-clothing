import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final Color? filledColor;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 14,
    this.filledColor,
  });

  @override
  Widget build(BuildContext context) {
    final filled = filledColor ?? const Color(0xFFD4A418);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final value = rating - i;
        IconData icon;
        if (value >= 1) {
          icon = Icons.star_rounded;
        } else if (value > 0) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: size, color: value > 0 ? filled : const Color(0xFFDDDDDD));
      }),
    );
  }
}
