/// Gelembung pesan keluar (pengirim aktif) pada ruang percakapan Mail.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/mail/mail_message.dart';

/// Menampilkan gelembung pesan rata kanan untuk pesan yang dikirim oleh
/// pengguna aktif (berlaku baik dari POV klien maupun konselor).
class SenderBubble extends StatelessWidget {
  /// Data pesan yang dikirim.
  final MailMessage message;

  const SenderBubble({super.key, required this.message});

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
                    children: message.attachments.map((file) {
                      return Container(
                        width: 82,
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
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
                                    color: AppColors.softMint,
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
                                  color: AppColors.softMint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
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
}
