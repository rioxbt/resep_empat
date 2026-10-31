import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Wordmark "ResepEmpat." dengan titik amber — elemen identitas aplikasi.
class DkLogo extends StatelessWidget {
  const DkLogo({super.key, this.fontSize = 22, this.stacked = false});

  final double fontSize;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      height: 1.05,
      color: AppColors.ink,
    );
    if (!stacked) {
      return Text.rich(
        TextSpan(
          text: 'ResepEmpat',
          style: style,
          children: const [TextSpan(text: '.', style: TextStyle(color: AppColors.amber))],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Resep', style: style),
        Text.rich(
          TextSpan(
            text: 'Empat',
            style: style,
            children: const [
              TextSpan(text: '.', style: TextStyle(color: AppColors.amber)),
            ],
          ),
        ),
      ],
    );
  }
}