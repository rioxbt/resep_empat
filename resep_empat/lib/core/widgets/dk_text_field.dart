import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Label kecil berhuruf kapital sesuai desain (EMAIL, BAHAN, LANGKAH 1...).
class DkFieldLabel extends StatelessWidget {
  const DkFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// Kolom input dengan label kapital, dukungan mode sandi (lihat/sembunyikan),
/// dan validasi. Tampilan mengikuti desain: kotak putih tulang, border hitam.
class DkTextField extends StatefulWidget {
  const DkTextField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.obscureText = false,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.maxLength,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;
  final int? maxLength;

  @override
  State<DkTextField> createState() => _DkTextFieldState();
}

class _DkTextFieldState extends State<DkTextField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: widget.controller,
      obscureText: widget.obscureText && !_visible,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      maxLength: widget.maxLength,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        isDense: true,
        counterText: '',
        suffixIcon: widget.obscureText
            ? IconButton(
                tooltip: _visible
                    ? 'Sembunyikan kata sandi'
                    : 'Tampilkan kata sandi',
                onPressed: () => setState(() => _visible = !_visible),
                icon: Icon(
                  _visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 22,
                  color: AppColors.inkSoft,
                ),
              )
            : null,
      ),
    );
    if (widget.label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DkFieldLabel(widget.label!),
        field,
      ],
    );
  }
}