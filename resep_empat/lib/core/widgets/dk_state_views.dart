import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tampilan loading ala ResepEmpat.
class DkLoadingView extends StatelessWidget {
  const DkLoadingView({super.key, this.message = 'Memuat resep...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.terracotta),
          ),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}

/// Tampilan kosong dengan ilustrasi ikon dan aksi opsional.
class DkEmptyView extends StatelessWidget {
  const DkEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line, width: 1.2),
              ),
              child: Icon(icon, size: 40, color: AppColors.amber),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.5,
                color: AppColors.inkSoft,
                height: 1.5,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tampilan kesalahan dengan tombol coba lagi.
class DkErrorView extends StatelessWidget {
  const DkErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return DkEmptyView(
      icon: Icons.wifi_off_rounded,
      title: 'Ada yang belum beres',
      message: message,
      actionLabel: onRetry == null ? null : 'Coba lagi',
      onAction: onRetry,
    );
  }
}