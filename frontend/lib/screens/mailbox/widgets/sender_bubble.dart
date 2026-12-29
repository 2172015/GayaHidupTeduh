/// Gelembung pesan keluar (pengirim aktif) pada ruang percakapan Mail.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/mail/mail_message.dart';

class SenderBubble extends StatelessWidget {
  final MailMessage message;
  final ValueChanged<MailAttachment>? onAttachmentTap;

  const SenderBubble({super.key, required this.message, this.onAttachmentTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;

    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Container(
          padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
          decoration: BoxDecoration(
            color: AppColors.forestGreen,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.body.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    message.body,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),

              if (message.attachments.isNotEmpty) ...[
                if (message.body.isNotEmpty) const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: message.attachments
                        .map((file) => _buildAttachmentTile(textTheme, file))
                        .toList(),
                  ),
                ),
              ],

              const SizedBox(height: 6),
              Text(
                message.formattedTimestamp,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  color: AppColors.softMint.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentTile(TextTheme textTheme, MailAttachment file) {
    return GestureDetector(
      onTap: onAttachmentTap != null ? () => onAttachmentTap!(file) : null,
      child: Container(
        width: file.isImage ? 92 : 168,
        decoration: BoxDecoration(
          color: AppColors.pureWhite.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: file.isImage
            ? SizedBox(width: 92, height: 82, child: _buildImagePreview(file))
            : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    Icon(
                      file.isPdf
                          ? Icons.picture_as_pdf_rounded
                          : Icons.insert_drive_file_outlined,
                      color: AppColors.softMint,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        file.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.pureWhite,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildImagePreview(MailAttachment file) {
    if (file.localBytes != null) {
      return Image.memory(file.localBytes!, fit: BoxFit.cover);
    }
    if (file.hasSignedUrl) {
      return Image.network(
        file.signedUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.softMint,
            size: 26,
          ),
        ),
      );
    }
    return Image.asset(
      file.assetPath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(
          Icons.insert_drive_file_outlined,
          color: AppColors.softMint,
          size: 26,
        ),
      ),
    );
  }
}
