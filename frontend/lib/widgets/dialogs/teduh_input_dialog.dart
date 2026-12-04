/// Dialog input teks yang dapat digunakan ulang dengan tata letak tombol sejajar.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../inputs/teduh_text_field.dart';

/// Dialog modal dengan satu kolom input teks, judul, subjudul opsional,
/// serta tombol Batal dan Simpan yang sejajar dalam satu baris.
class TeduhInputDialog extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final String initialValue;
  final String hintText;
  final String confirmLabel;
  final String cancelLabel;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool allowEmpty;
  final String emptyErrorText;

  const TeduhInputDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.initialValue = '',
    required this.hintText,
    this.confirmLabel = 'Simpan',
    this.cancelLabel = 'Batal',
    this.maxLines = 1,
    this.keyboardType,
    this.allowEmpty = false,
    this.emptyErrorText = 'Isian tidak boleh kosong.',
  });

  /// Menampilkan [TeduhInputDialog] dan mengembalikan teks yang disimpan,
  /// atau `null` jika pengguna membatalkan dialog.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    IconData? icon,
    String initialValue = '',
    required String hintText,
    String confirmLabel = 'Simpan',
    String cancelLabel = 'Batal',
    int maxLines = 1,
    TextInputType? keyboardType,
    bool allowEmpty = false,
    String emptyErrorText = 'Isian tidak boleh kosong.',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => TeduhInputDialog(
        title: title,
        subtitle: subtitle,
        icon: icon,
        initialValue: initialValue,
        hintText: hintText,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        maxLines: maxLines,
        keyboardType: keyboardType,
        allowEmpty: allowEmpty,
        emptyErrorText: emptyErrorText,
      ),
    );
  }

  @override
  State<TeduhInputDialog> createState() => _TeduhInputDialogState();
}

class _TeduhInputDialogState extends State<TeduhInputDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    final value = _controller.text.trim();
    if (!widget.allowEmpty && value.isEmpty) {
      setState(() => _errorText = widget.emptyErrorText);
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: AppColors.warmIvory,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (widget.icon != null) ...[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.softMint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      size: 20,
                      color: AppColors.forestGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    widget.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestGreen,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.subtitle != null &&
                widget.subtitle!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.subtitle!,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
            ],
            const SizedBox(height: 16),
            TeduhTextField(
              controller: _controller,
              hintText: widget.hintText,
              maxLines: widget.maxLines,
              keyboardType:
                  widget.keyboardType ??
                  (widget.maxLines > 1
                      ? TextInputType.multiline
                      : TextInputType.text),
              fillColor: AppColors.pureWhite,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              onFieldSubmitted: widget.maxLines == 1
                  ? (_) => _handleConfirm()
                  : null,
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 6),
              Text(
                _errorText!,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.errorRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.forestGreen,
                      backgroundColor: AppColors.pureWhite,
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      side: BorderSide(
                        color: AppColors.forestGreen.withValues(alpha: 0.45),
                        width: 1.3,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(23),
                      ),
                    ),
                    child: Text(widget.cancelLabel),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleConfirm,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(23),
                      ),
                    ),
                    child: Text(widget.confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
