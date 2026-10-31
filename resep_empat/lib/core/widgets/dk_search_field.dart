import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Kolom pencarian sesuai desain: kotak putih, radius besar.
/// Mendukung mode hanya-baca (ditekan -> pindah ke halaman pencarian)
/// dan mode aktif dengan tombol bersihkan.
class DkSearchField extends StatelessWidget {
  const DkSearchField({
    super.key,
    this.controller,
    this.hint = 'Cari resep...',
    this.onChanged,
    this.onTap,
    this.showClear = false,
    this.onClear,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool showClear;
  final VoidCallback? onClear;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onTap: onTap,
      autofocus: autofocus,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 24,
          color: AppColors.inkSoft,
        ),
        suffixIcon: showClear
            ? IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: onClear,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 22,
                  color: AppColors.inkSoft,
                ),
              )
            : null,
      ),
    );
  }
}