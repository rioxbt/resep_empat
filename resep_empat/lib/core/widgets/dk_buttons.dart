import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tombol utama (merah bata) sesuai desain: "Masuk", "Mulai Memasak", dst.
class DkPrimaryButton extends StatelessWidget {
  const DkPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.minWidth,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: enabled ? AppColors.terracotta : AppColors.terracottaPressed,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: enabled ? onPressed : null,
          child: Container(
            constraints: BoxConstraints(minWidth: minWidth ?? 0),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
            // Align (bukan `Container.alignment`) dipakai agar lebar tetap
            // memenuhi ruang yang tersedia, tetapi tinggi tombol hanya
            // sepanjang isinya. Dengan `alignment` pada Container, Align
            // bawaan memuai memenuhi batas tinggi dari induk: di bar bawah
            // (Row dengan Expanded) tombol menjadi setinggi layar sehingga
            // isi halaman tersisa 0 tinggi dan SnackBar tidak punya ruang.
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol outline hitam sesuai desain: "Masuk dengan Google", "Simpan draf".
class DkOutlineButton extends StatelessWidget {
  const DkOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line, width: 1.4),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Tombol pill kecil: "Kembali", "Keluar", "Batal".
class DkPillButton extends StatelessWidget {
  const DkPillButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.line, width: 1.4),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol ikon bulat dengan outline: bookmark di halaman detail.
class DkIconCircle extends StatelessWidget {
  const DkIconCircle({
    super.key,
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.95),
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.line, width: 1.4),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(
            icon,
            size: 24,
            color: active ? AppColors.terracotta : AppColors.ink,
            fill: active ? 1.0 : 0.0,
          ),
        ),
      ),
    );
  }
}