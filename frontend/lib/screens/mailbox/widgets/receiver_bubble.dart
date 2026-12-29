/// Gelembung pesan masuk (penerima) pada ruang percakapan Mail.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/mail/mail_message.dart';

class ReceiverBubble extends StatelessWidget {
  final MailMessage message;
  final ValueChanged<MailAttachment>? onAttachmentTap;

  const ReceiverBubble({
    super.key,
    required this.message,
    this.onAttachmentTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Container(
          padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
          decoration: BoxDecoration(
            color: AppColors.pureWhite,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
            border: Border.all(
              color: AppColors.forestGreen.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.body.isNotEmpty)
                Text(message.body, style: textTheme.bodyMedium),

              if (message.attachments.isNotEmpty) ...[
                if (message.body.isNotEmpty) const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: message.attachments
                      .map((file) => _buildAttachmentTile(textTheme, file))
                      .toList(),
                ),
              ],

              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  message.formattedTimestamp,
                  style: textTheme.labelSmall?.copyWith(fontSize: 11),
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
          color: AppColors.warmIvory,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.forestGreen.withValues(alpha: 0.18),
          ),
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
                      color: AppColors.forestGreen,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        file.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.forestGreen,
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
            color: AppColors.forestGreen,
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
          color: AppColors.forestGreen,
          size: 26,
        ),
      ),
    );
  }
}
