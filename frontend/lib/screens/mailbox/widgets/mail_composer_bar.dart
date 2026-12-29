/// Bilah penulisan pesan dan lampiran file pada ruang percakapan Mail.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/mail/mail_message.dart';
import '../../../services/mailbox_service.dart';

class MailComposerBar extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final List<MailAttachment> attachments;
  final VoidCallback onAddAttachment;
  final ValueChanged<int> onRemoveAttachment;
  final VoidCallback onSend;
  final bool isSending;
  final int maxMessageLength;
  final int maxAttachments;

  const MailComposerBar({
    super.key,
    required this.controller,
    this.hintText,
    required this.attachments,
    required this.onAddAttachment,
    required this.onRemoveAttachment,
    required this.onSend,
    this.isSending = false,
    this.maxMessageLength = MailboxService.maxMessageLength,
    this.maxAttachments = MailboxService.maxAttachmentsPerMessage,
  });

  @override
  State<MailComposerBar> createState() => _MailComposerBarState();
}

class _MailComposerBarState extends State<MailComposerBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant MailComposerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  Widget _buildDraftThumbnail(MailAttachment file) {
    if (file.localBytes != null) {
      return Image.memory(file.localBytes!, fit: BoxFit.cover);
    }
    if (file.assetPath.isNotEmpty) {
      return Image.asset(
        file.assetPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(
          Icons.insert_drive_file_outlined,
          color: AppColors.forestGreen,
          size: 26,
        ),
      );
    }
    return const Icon(
      Icons.insert_drive_file_outlined,
      color: AppColors.forestGreen,
      size: 26,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentLength = widget.controller.text.length;
    final hasContent =
        widget.controller.text.trim().isNotEmpty ||
        widget.attachments.isNotEmpty;
    final canAttachMore = widget.attachments.length < widget.maxAttachments;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.attachments.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 4, 10),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: List.generate(widget.attachments.length, (i) {
                      final file = widget.attachments[i];
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 74,
                            decoration: BoxDecoration(
                              color: AppColors.warmIvory,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.forestGreen.withValues(
                                  alpha: 0.22,
                                ),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                SizedBox(
                                  width: 74,
                                  height: 54,
                                  child: _buildDraftThumbnail(file),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 3,
                                  ),
                                  child: Text(
                                    file.formattedSize.isNotEmpty
                                        ? file.formattedSize
                                        : file.fileName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.forestGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: -6,
                            right: -6,
                            child: GestureDetector(
                              onTap: widget.isSending
                                  ? null
                                  : () => widget.onRemoveAttachment(i),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.errorRed,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 13,
                                  color: AppColors.pureWhite,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ],

              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: canAttachMore
                        ? context.tr('mail_lampirkan_tooltip')
                        : context.tr(
                            'mail_lampiran_penuh_tooltip',
                            params: {'max': widget.maxAttachments},
                          ),
                    onPressed: (widget.isSending || !canAttachMore)
                        ? null
                        : widget.onAddAttachment,
                    icon: Icon(
                      Icons.attach_file_rounded,
                      color: canAttachMore
                          ? AppColors.forestGreen
                          : AppColors.mutedText.withValues(alpha: 0.45),
                      size: 23,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmIvory,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.forestGreen.withValues(alpha: 0.25),
                        ),
                      ),
                      child: TextField(
                        controller: widget.controller,
                        maxLines: 4,
                        minLines: 1,
                        maxLength: widget.maxMessageLength,
                        buildCounter: (
                          _, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) => const SizedBox.shrink(),
                        textCapitalization: TextCapitalization.sentences,
                        style: textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText:
                              widget.hintText ?? context.tr('mail_hint_pesan'),
                          hintStyle: textTheme.bodyMedium?.copyWith(
                            color: AppColors.mutedText,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 9,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      tooltip: context.tr('mail_kirim_tooltip'),
                      onPressed: (!hasContent || widget.isSending)
                          ? null
                          : widget.onSend,
                      style: IconButton.styleFrom(
                        backgroundColor: hasContent
                            ? AppColors.forestGreen
                            : const Color(0xFFD9D9D9),
                        foregroundColor: hasContent
                            ? AppColors.pureWhite
                            : AppColors.mutedText,
                        shape: const CircleBorder(),
                      ),
                      icon: widget.isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.pureWhite,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 19),
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr(
                        'mail_info_lampiran',
                        params: {
                          'max': widget.maxAttachments,
                          'count': widget.attachments.length,
                        },
                      ),
                      style: textTheme.labelSmall?.copyWith(fontSize: 11),
                    ),
                    Text(
                      '$currentLength/${widget.maxMessageLength}',
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: currentLength >= widget.maxMessageLength
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: currentLength >= widget.maxMessageLength
                            ? AppColors.errorRed
                            : AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
