/// Gelembung pesan masuk (penerima) pada ruang percakapan Mail.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/mail/mail_message.dart';
import '../../../widgets/display/profile_avatar.dart';

/// Menampilkan gelembung pesan rata kiri untuk pesan yang diterima dari
/// lawan bicara (berlaku baik dari POV klien maupun konselor).
class ReceiverBubble extends StatelessWidget {
  /// Data pesan yang diterima.
  final MailMessage message;

  /// Menampilkan nama dan avatar pengirim di bagian atas gelembung.
  final bool showSenderHeader;

  const ReceiverBubble({
    super.key,
    required this.message,
    this.showSenderHeader = true,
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
              if (showSenderHeader) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ProfileAvatar(
                      avatarAsset: message.senderAvatarAsset,
                      size: 24,
                      borderWidth: 1,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        message.senderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],

              if (message.body.isNotEmpty)
                Text(message.body, style: textTheme.bodyMedium),

              if (message.attachments.isNotEmpty) ...[
                if (message.body.isNotEmpty) const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: message.attachments.map((file) {
                    return Container(
                      width: 82,
                      decoration: BoxDecoration(
                        color: AppColors.warmIvory,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.forestGreen.withValues(alpha: 0.18),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 82,
                            height: 62,
                            child: Image.asset(
                              file.assetPath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(
                                  Icons.insert_drive_file_outlined,
                                  color: AppColors.forestGreen,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              file.formattedSize,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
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
}
