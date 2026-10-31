import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'dk_buttons.dart';

/// Dialog konfirmasi bergaya ResepEmpat.
/// Kembalikan true bila pengguna menyetujui aksi.
Future<bool> showDkConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya, lanjutkan',
  String cancelLabel = 'Batal',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            cancelLabel,
            style: const TextStyle(
              color: AppColors.inkSoft,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            confirmLabel,
            style: TextStyle(
              color: destructive ? AppColors.error : AppColors.terracotta,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Dialog informasi sederhana (tombol tunggu "Mengerti").
Future<void> showDkInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Mengerti',
            style: TextStyle(
              color: AppColors.terracotta,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Snackbar bergaya aplikasi (hitam, teks putih).
void showDkMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_outline,
              color: error ? AppColors.amber : AppColors.successSoft,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        duration: Duration(milliseconds: error ? 3500 : 2500),
      ),
    );
}

/// Row tombol outline + primary bottom-bar (dipakai beberapa halaman).
class DkBottomActions extends StatelessWidget {
  const DkBottomActions({
    super.key,
    required this.secondary,
    required this.primary,
    this.onSecondary,
    this.onPrimary,
  });

  final String secondary;
  final String primary;
  final VoidCallback? onSecondary;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: DkOutlineButton(
            label: secondary,
            onPressed: onSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: DkPrimaryButton(label: primary, onPressed: onPrimary),
        ),
      ],
    );
  }
}