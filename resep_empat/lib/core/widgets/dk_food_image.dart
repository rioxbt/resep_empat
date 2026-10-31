import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'dk_image_provider.dart';

/// Penampil foto makanan dengan:
/// - loading indicator halus,
/// - fallback gradien hangat + ikon jika gagal dimuat (tanpa kotak "FOTO").
/// Mendukung URL http(s), path file lokal, dan data-/blob-URL (web).
class DkFoodImage extends StatefulWidget {
  const DkFoodImage({
    super.key,
    required this.image,
    this.borderRadius = 24,
    this.iconSize = 40,
  });

  /// URL (http/https), path file, atau data-/blob-URL.
  final String image;
  final double borderRadius;
  final double iconSize;

  @override
  State<DkFoodImage> createState() => _DkFoodImageState();
}

class _DkFoodImageState extends State<DkFoodImage> {
  ImageProvider? _provider;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant DkFoodImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) _resolve();
  }

  Future<void> _resolve() async {
    final provider = await resolveImageProvider(widget.image);
    if (!mounted) return;
    setState(() => _provider = provider);
  }


  Widget _fallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.photoFallback,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant_rounded,
        size: widget.iconSize,
        color: AppColors.terracotta.withValues(alpha: 0.65),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: provider == null
            ? KeyedSubtree(key: const ValueKey('fallback'), child: _fallback())
            : Image(
                key: const ValueKey('image'),
                image: provider,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                frameBuilder: (context, child, frame, wasSync) {
                  if (wasSync) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 220),
                    child: child,
                  );
                },
                errorBuilder: (context, error, stack) =>
                    KeyedSubtree(
                      key: const ValueKey('fallback'),
                      child: _fallback(),
                    ),
              ),
      ),
    );
  }
}