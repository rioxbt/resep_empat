import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'dk_image_provider.dart';

/// Avatar akun lintas-platform: foto (path lokal / data-/blob-URL / URL)
/// atau inisial nama di lingkaran amber bila foto tidak tersedia.
class DkAvatar extends StatefulWidget {
  const DkAvatar({
    super.key,
    required this.imagePath,
    required this.initial,
    this.size = 72,
    this.fontSize = 28,
  });

  final String imagePath;
  final String initial;
  final double size;
  final double fontSize;

  @override
  State<DkAvatar> createState() => _DkAvatarState();
}

class _DkAvatarState extends State<DkAvatar> {
  ImageProvider? _provider;
  bool _resolved = false;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant DkAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) _resolve();
  }

  Future<void> _resolve() async {
    if (widget.imagePath.isEmpty) {
      if (mounted) setState(() => _resolved = true);
      return;
    }
    final provider = await resolveImageProvider(widget.imagePath);
    if (!mounted) return;
    setState(() {
      _provider = provider;
      _resolved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final showPhoto = _provider != null || (!_resolved && widget.imagePath.isNotEmpty);
    return Container(
      width: widget.size,
      height: widget.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.amber,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line, width: 1.2),
        image: _provider != null
            ? DecorationImage(image: _provider!, fit: BoxFit.cover)
            : null,
      ),
      child: showPhoto
          ? null
          : Text(
              widget.initial,
              style: TextStyle(
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}