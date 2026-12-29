/// Seksi unggah dokumen pendukung verifikasi konselor (opsional, Kamera/Galeri/PDF)
/// yang hanya muncul saat profesi atau spesialisasi diubah.
library;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/verification_doc.dart';

enum _DocSource { camera, gallery, file }

class VerificationDocsPickerSection extends StatelessWidget {
  static const int maxFiles = 5;
  static const int maxBytesPerFile = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  final bool isCurrentlyVerified;
  final DateTime graceEndDate;
  final List<VerificationDoc> existingDocs;
  final List<PendingVerificationDoc> pendingDocs;
  final bool isBusy;
  final ValueChanged<List<PendingVerificationDoc>> onAddPendingDocs;
  final ValueChanged<int> onRemovePendingDoc;
  final ValueChanged<VerificationDoc> onDeleteExistingDoc;

  const VerificationDocsPickerSection({
    super.key,
    required this.isCurrentlyVerified,
    required this.graceEndDate,
    required this.existingDocs,
    required this.pendingDocs,
    required this.isBusy,
    required this.onAddPendingDocs,
    required this.onRemovePendingDoc,
    required this.onDeleteExistingDoc,
  });

  int get _totalCount => existingDocs.length + pendingDocs.length;

  String _mimeForExt(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  Future<void> _showSourcePicker(BuildContext context) async {
    final remaining = maxFiles - _totalCount;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('verif_dokumen_galat_maks', params: {'max': maxFiles}),
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<_DocSource>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final textTheme = Theme.of(sheetCtx).textTheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.forestGreen.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  sheetCtx.tr('verif_dokumen_pilih_sumber'),
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.forestGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.forestGreen,
                  ),
                  title: Text(sheetCtx.tr('verif_dokumen_sumber_kamera')),
                  onTap: () => Navigator.pop(sheetCtx, _DocSource.camera),
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.forestGreen,
                  ),
                  title: Text(sheetCtx.tr('verif_dokumen_sumber_galeri')),
                  onTap: () => Navigator.pop(sheetCtx, _DocSource.gallery),
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  leading: const Icon(
                    Icons.folder_open_outlined,
                    color: AppColors.forestGreen,
                  ),
                  title: Text(sheetCtx.tr('verif_dokumen_sumber_file')),
                  onTap: () => Navigator.pop(sheetCtx, _DocSource.file),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !context.mounted) return;

    switch (selected) {
      case _DocSource.camera:
        await _pickFromImagePicker(context, ImageSource.camera);
      case _DocSource.gallery:
        await _pickFromImagePicker(context, ImageSource.gallery);
      case _DocSource.file:
        await _pickFiles(context, remaining);
    }
  }

  Future<void> _pickFromImagePicker(
    BuildContext context,
    ImageSource source,
  ) async {
    try {
      final picker = ImagePicker();
      final xFile = await picker.pickImage(source: source, imageQuality: 85);
      if (xFile == null || !context.mounted) return;

      final bytes = await xFile.readAsBytes();
      if (bytes.lengthInBytes > maxBytesPerFile) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'verif_dokumen_galat_ukuran',
                params: {'name': xFile.name},
              ),
            ),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }

      final ext = xFile.name.contains('.')
          ? xFile.name.split('.').last.toLowerCase()
          : 'jpg';
      final normalizedExt = switch (ext) {
        'png' => 'png',
        'webp' => 'webp',
        _ => 'jpg',
      };

      onAddPendingDocs([
        PendingVerificationDoc(
          fileName: xFile.name.isNotEmpty
              ? xFile.name
              : 'dokumen_${DateTime.now().millisecondsSinceEpoch}.$normalizedExt',
          fileExt: normalizedExt,
          mimeType: _mimeForExt(normalizedExt),
          bytes: bytes,
        ),
      ]);
    } catch (e) {
      debugPrint('VerificationDocsPickerSection pickImage error: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('verif_dokumen_galat_ambil')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _pickFiles(BuildContext context, int remaining) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );
      if (files.isEmpty || !context.mounted) return;

      final picked = <PendingVerificationDoc>[];
      for (final file in files) {
        if (picked.length >= remaining) break;

        final fileSize = file.lengthSync() ?? await file.length();
        if (fileSize != null && fileSize > maxBytesPerFile) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'verif_dokumen_galat_ukuran',
                  params: {'name': file.name},
                ),
              ),
              backgroundColor: AppColors.errorRed,
            ),
          );
          continue;
        }

        final bytes = await file.readAsBytes();
        if (bytes.lengthInBytes > maxBytesPerFile) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  'verif_dokumen_galat_ukuran',
                  params: {'name': file.name},
                ),
              ),
              backgroundColor: AppColors.errorRed,
            ),
          );
          continue;
        }

        final ext = file.name.contains('.')
            ? file.name.split('.').last.toLowerCase()
            : 'pdf';

        picked.add(
          PendingVerificationDoc(
            fileName: file.name,
            fileExt: ext,
            mimeType: _mimeForExt(ext),
            bytes: bytes,
          ),
        );
      }

      if (picked.isNotEmpty) {
        onAddPendingDocs(picked);
      }
    } catch (e) {
      debugPrint('VerificationDocsPickerSection pickFiles error: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('verif_dokumen_galat_ambil')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final formattedGrace = AppDateFormatter.formatShortDate(
      graceEndDate,
      context: context,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.forestGreen.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: AppColors.forestGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('verif_dokumen_judul'),
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.forestGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.softMint.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isCurrentlyVerified
                  ? context.tr(
                      'verif_dokumen_info_grace',
                      params: {'date': formattedGrace},
                    )
                  : context.tr('verif_dokumen_info_baru'),
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.forestGreen,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 12),

          if (existingDocs.isNotEmpty) ...[
            ...existingDocs.map(
              (doc) => _buildDocTile(
                context,
                textTheme: textTheme,
                fileName: doc.fileName,
                isPdf: doc.isPdf,
                badgeLabel: context.tr('verif_dokumen_tersimpan'),
                isNew: false,
                onRemove: isBusy ? null : () => onDeleteExistingDoc(doc),
              ),
            ),
          ],

          if (pendingDocs.isNotEmpty) ...[
            ...pendingDocs.asMap().entries.map(
              (entry) => _buildDocTile(
                context,
                textTheme: textTheme,
                fileName: entry.value.fileName,
                isPdf: entry.value.isPdf,
                badgeLabel: context.tr('verif_dokumen_baru'),
                isNew: true,
                onRemove: isBusy ? null : () => onRemovePendingDoc(entry.key),
              ),
            ),
          ],

          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: (isBusy || _totalCount >= maxFiles)
                  ? null
                  : () => _showSourcePicker(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.forestGreen,
                side: const BorderSide(color: AppColors.forestGreen),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.upload_file_outlined, size: 18),
              label: Text(context.tr('verif_dokumen_tombol_tambah')),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(
              'verif_dokumen_batas_info',
              params: {'count': _totalCount, 'max': maxFiles},
            ),
            style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }

  Widget _buildDocTile(
    BuildContext context, {
    required TextTheme textTheme,
    required String fileName,
    required bool isPdf,
    required String badgeLabel,
    required bool isNew,
    required VoidCallback? onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.warmIvory,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.forestGreen.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
            size: 20,
            color: AppColors.forestGreen,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.bodyText,
                  ),
                ),
                Text(
                  badgeLabel,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    color: isNew ? AppColors.forestGreen : AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: onRemove,
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.errorRed,
            ),
          ),
        ],
      ),
    );
  }
}
