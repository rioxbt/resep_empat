import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Chip pilihan (filter wilayah, kesulitan, dsb.) sesuai desain:
/// aktif = hitam pekat, nonaktif = outline.
class DkChip extends StatelessWidget {
  const DkChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: Material(
        color: selected ? AppColors.ink : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.ink : AppColors.line,
            width: 1.3,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.ink,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill daerah asal kuning (mis. "Sumatera Barat", "Khas Jawa Timur").
class DkRegionBadge extends StatelessWidget {
  const DkRegionBadge(this.text, {super.key, this.prefix});

  final String text;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.amber,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        prefix == null ? text : '$prefix $text',
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
      ),
    );
  }
}