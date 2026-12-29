/// Halaman percakapan Mail 1-on-1 antara klien dan konselor.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config/supabase_config.dart';
import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../models/counseling/counseling_booking.dart';
import '../../models/mail/mail_message.dart';
import '../../services/mailbox_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/display/profile_avatar.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import 'widgets/mail_composer_bar.dart';
import 'widgets/receiver_bubble.dart';
import 'widgets/sender_bubble.dart';

class MailScreen extends StatefulWidget {
  final CounselingBooking booking;
  final String currentUserId;
  final String currentUserName;
  final String currentUserAvatarAsset;
  final String? peerName;
  final String? peerSubtitle;
  final String? peerAvatarAsset;
  final MailboxService? mailboxService;

  const MailScreen({
    super.key,
    required this.booking,
    this.currentUserId = '',
    this.currentUserName = '',
    this.currentUserAvatarAsset = '',
    this.peerName,
    this.peerSubtitle,
    this.peerAvatarAsset,
    this.mailboxService,
  });

  @override
  State<MailScreen> createState() => _MailScreenState();
}

class _MailScreenState extends State<MailScreen> {
  late final MailboxService _mailboxService;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  final List<MailAttachment> _attachments = [];
  final NotificationService _notificationService =
      SupabaseNotificationService();
  final Set<String> _fetchingMessageIds = {};

  VoidCallback? _unsubscribeRealtime;

  List<MailMessage> _messages = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _isSending = false;

  String get _effectiveCurrentUserId {
    final authId = SupabaseConfig.client.auth.currentUser?.id;
    if (authId != null && authId.isNotEmpty) return authId;
    return widget.currentUserId;
  }

  @override
  void initState() {
    super.initState();
    _mailboxService = widget.mailboxService ?? SupabaseMailboxService();
    _loadMessages(showLoader: true, jumpToBottom: true);
    _unsubscribeRealtime = _mailboxService.subscribeToSession(
      sessionId: widget.booking.sessionId,
      onNewMessageId: _handleIncomingMessageId,
    );
  }

  @override
  void dispose() {
    _unsubscribeRealtime?.call();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleIncomingMessageId(String messageId) async {
    final trimmed = messageId.trim();
    if (trimmed.isEmpty) return;

    // Abaikan jika pesan sudah ada (termasuk pesan yang baru dikirim sendiri)
    if (_messages.any((m) => m.id == trimmed) ||
        _fetchingMessageIds.contains(trimmed)) {
      return;
    }

    _fetchingMessageIds.add(trimmed);
    try {
      final incoming = await _mailboxService.getMessageById(trimmed);
      if (!mounted || incoming == null) return;
      if (_messages.any((m) => m.id == incoming.id)) return;

      final wasNearBottom = _isNearBottom();
      setState(() {
        _messages.add(incoming);
        if (_messages.length > 1 &&
            incoming.sentAt.isBefore(_messages[_messages.length - 2].sentAt)) {
          _messages.sort((a, b) {
            final cmp = a.sentAt.compareTo(b.sentAt);
            return cmp != 0 ? cmp : a.id.compareTo(b.id);
          });
        }
      });

      final isOwn = incoming.isSentBy(_effectiveCurrentUserId);
      if (!isOwn) {
        unawaited(_markSingleIncomingAsRead(incoming.id));
      }

      if (wasNearBottom || isOwn) {
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('MailScreen incremental append error: $e');
    } finally {
      _fetchingMessageIds.remove(trimmed);
    }
  }

  bool _isNearBottom() {
    if (!_scrollController.hasClients) return true;
    final maxExtent = _scrollController.position.maxScrollExtent;
    return (maxExtent - _scrollController.offset) <= 180;
  }

  Future<void> _markSingleIncomingAsRead(String messageId) async {
    try {
      await Future.wait([
        _mailboxService.markMessageAsRead(messageId),
        _notificationService.markAsReadByType(
          userId: _effectiveCurrentUserId,
          types: const ['mail_message'],
          referenceId: widget.booking.sessionId,
        ),
      ]);
    } catch (e) {
      debugPrint('MailScreen markSingleIncomingAsRead error: $e');
    }
  }

  Future<void> _markMessagesAsRead() async {
    try {
      await Future.wait([
        _mailboxService.markSessionMessagesAsRead(widget.booking.sessionId),
        _notificationService.markAsReadByType(
          userId: _effectiveCurrentUserId,
          types: const ['mail_message'],
          referenceId: widget.booking.sessionId,
        ),
      ]);
    } catch (e) {
      debugPrint('MailScreen markAsRead error: $e');
    }
  }

  Future<void> _loadMessages({
    bool showLoader = false,
    bool jumpToBottom = false,
  }) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final items = await _mailboxService.getMessagesForSession(widget.booking);
      if (!mounted) return;
      final hadMore = items.length > _messages.length;
      setState(() {
        _messages = items;
        _isLoading = false;
        _hasError = false;
      });

      final activeUserId = _effectiveCurrentUserId;
      if (items.any((m) => !m.isSentBy(activeUserId))) {
        unawaited(_markMessagesAsRead());
      }

      if (jumpToBottom || hadMore) {
        _scrollToBottom(jump: jumpToBottom);
      }
    } catch (e) {
      debugPrint('MailScreen load error: $e');
      if (!mounted) return;
      if (showLoader) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  String _guessMimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _pickImageAttachment(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      if (bytes.length > MailAttachment.maxFileSizeBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('mail_galat_ukuran')),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }

      setState(() {
        _attachments.add(
          MailAttachment(
            id: 'local-${DateTime.now().millisecondsSinceEpoch}-${_attachments.length}',
            fileName: picked.name,
            fileType: _guessMimeType(picked.name),
            sizeInBytes: bytes.length,
            localBytes: bytes,
          ),
        );
      });
    } catch (e) {
      debugPrint('MailScreen pick attachment error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('mail_galat_ambil_file')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _handleAddAttachment() async {
    if (widget.booking.isMailReadOnly) return;
    if (_attachments.length >= MailboxService.maxAttachmentsPerMessage) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'mail_galat_maks_file',
              params: {'max': MailboxService.maxAttachmentsPerMessage},
            ),
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final textTheme = Theme.of(context).textTheme;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final bottomInset = MediaQuery.paddingOf(sheetCtx).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(0, 16, 0, 16 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 6,
                ),
                child: Text(
                  sheetCtx.tr('mail_pilih_lampiran_judul'),
                  style: textTheme.titleMedium,
                ),
              ),
              Divider(
                height: 1,
                color: AppColors.forestGreen.withValues(alpha: 0.12),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(
                  Icons.photo_camera_outlined,
                  color: AppColors.forestGreen,
                ),
                title: Text(
                  sheetCtx.tr('mail_lampiran_kamera'),
                  style: textTheme.bodyMedium,
                ),
                onTap: () => Navigator.pop(sheetCtx, ImageSource.camera),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.forestGreen,
                ),
                title: Text(
                  sheetCtx.tr('mail_lampiran_galeri'),
                  style: textTheme.bodyMedium,
                ),
                onTap: () => Navigator.pop(sheetCtx, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) return;
    await _pickImageAttachment(source);
  }

  void _openAttachmentPreview(MailAttachment file) {
    final textTheme = Theme.of(context).textTheme;

    if (file.isImage && (file.hasSignedUrl || file.localBytes != null)) {
      showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: AppColors.black,
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                color: AppColors.forestGreen,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        file.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.pureWhite,
                      ),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.68,
                ),
                child: InteractiveViewer(
                  child: file.localBytes != null
                      ? Image.memory(file.localBytes!, fit: BoxFit.contain)
                      : Image.network(
                          file.signedUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Padding(
                            padding: EdgeInsets.all(40),
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.softMint,
                              size: 48,
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.warmIvory,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    file.isPdf
                        ? Icons.picture_as_pdf_rounded
                        : Icons.insert_drive_file_outlined,
                    color: AppColors.forestGreen,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(file.fileName, style: textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                file.hasSignedUrl
                    ? file.signedUrl!
                    : ctx.tr('mail_lampiran_belum_tersedia'),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(ctx.tr('mail_lampiran_tutup')),
                  ),
                  if (file.hasSignedUrl) ...[
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: file.signedUrl!));
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr('mail_lampiran_link_disalin'),
                            ),
                            backgroundColor: AppColors.forestGreen,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: Text(ctx.tr('mail_lampiran_salin_link')),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSendMessage() async {
    if (widget.booking.isMailReadOnly) return;
    final text = _messageController.text.trim();
    if (text.isEmpty && _attachments.isEmpty) return;

    setState(() => _isSending = true);
    try {
      final sent = await _mailboxService.sendMessage(
        booking: widget.booking,
        senderId: _effectiveCurrentUserId,
        senderName: widget.currentUserName,
        senderAvatarAsset: widget.currentUserAvatarAsset,
        body: text,
        attachments: List<MailAttachment>.from(_attachments),
      );

      if (!mounted) return;
      setState(() {
        if (!_messages.any((m) => m.id == sent.id)) {
          _messages.add(sent);
        }
        _messageController.clear();
        _attachments.clear();
        _isSending = false;
      });
      _scrollToBottom();
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.errorRed),
      );
    } catch (e) {
      debugPrint('MailScreen send error: $e');
      if (!mounted) return;
      setState(() => _isSending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('mail_galat_kirim')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final counselor = widget.booking.primaryItem.counselor;
    final headerName = widget.peerName ?? counselor.fullName;
    final headerSubtitle =
        widget.peerSubtitle ??
        counselor.counselorDetail?.professionTitle ??
        counselor.role.displayName;
    final headerAvatar = widget.peerAvatarAsset ?? counselor.avatarAsset;
    final isReadOnly = widget.booking.isMailReadOnly;
    final activeUserId = _effectiveCurrentUserId;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          TeduhScrollHeader(
            title: headerName,
            scrollProgress: 1.0,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
            titleWidget: Row(
              children: [
                ProfileAvatar(
                  avatarAsset: headerAvatar,
                  size: 38,
                  borderColor: AppColors.sageGreen,
                  borderWidth: 1.5,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.pureWhite,
                        ),
                      ),
                      Text(
                        headerSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.softMint,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: ColoredBox(
                color: AppColors.warmIvory,
                child: Column(
                  children: [
                    Expanded(
                      child: _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.forestGreen,
                              ),
                            )
                          : _hasError
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.cloud_off_rounded,
                                      size: 38,
                                      color: AppColors.forestGreen,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      context.tr('mail_galat_muat'),
                                      textAlign: TextAlign.center,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 12),
                                    OutlinedButton.icon(
                                      onPressed: () => _loadMessages(
                                        showLoader: true,
                                        jumpToBottom: true,
                                      ),
                                      icon: const Icon(
                                        Icons.refresh_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        context.tr('umum_muat_ulang'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : _messages.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: const BoxDecoration(
                                        color: AppColors.softMint,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.mail_outline_rounded,
                                        size: 28,
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      context.tr(
                                        isReadOnly
                                            ? 'mail_kosong_readonly_judul'
                                            : 'mail_kosong_aktif_judul',
                                      ),
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      context.tr(
                                        isReadOnly
                                            ? 'mail_kosong_readonly_desc'
                                            : 'mail_kosong_aktif_desc',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              color: AppColors.forestGreen,
                              backgroundColor: AppColors.warmIvory,
                              onRefresh: () => _loadMessages(showLoader: false),
                              child: ListView.separated(
                                controller: _scrollController,
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  18,
                                  20,
                                  18,
                                ),
                                itemCount: _messages.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final msg = _messages[index];
                                  final isSender = msg.isSentBy(activeUserId);

                                  if (isSender) {
                                    return SenderBubble(
                                      message: msg,
                                      onAttachmentTap: _openAttachmentPreview,
                                    );
                                  }

                                  return ReceiverBubble(
                                    message: msg,
                                    onAttachmentTap: _openAttachmentPreview,
                                  );
                                },
                              ),
                            ),
                    ),

                    if (isReadOnly)
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite,
                          border: Border(
                            top: BorderSide(
                              color: AppColors.forestGreen.withValues(
                                alpha: 0.14,
                              ),
                            ),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lock_clock_outlined,
                                  size: 20,
                                  color: AppColors.mutedText,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    context.tr('mail_readonly_banner'),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.mutedText,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      MailComposerBar(
                        controller: _messageController,
                        hintText: context.tr('mail_hint_pesan'),
                        attachments: _attachments,
                        onAddAttachment: _handleAddAttachment,
                        onRemoveAttachment: (idx) =>
                            setState(() => _attachments.removeAt(idx)),
                        onSend: _handleSendMessage,
                        isSending: _isSending,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
