/// Halaman percakapan Mail 1-on-1 antara klien dan konselor.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/counseling/counseling_booking.dart';
import '../../models/mail/mail_message.dart';
import '../../services/mailbox_service.dart';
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
    this.currentUserId = '278392',
    this.currentUserName = 'Dave Andrew',
    this.currentUserAvatarAsset = 'assets/images/profilepicture/pp1.png',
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
  final List<MailAttachment> _attachments = [];

  List<MailMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  static const List<MailAttachment> _sampleAttachments = [
    MailAttachment(
      id: 'sample-1',
      fileName: 'catatan_sesi_1.png',
      assetPath: 'assets/images/homepage/Streak1-png.png',
      sizeInBytes: 640 * 1024,
    ),
    MailAttachment(
      id: 'sample-2',
      fileName: 'jurnal_emosi.png',
      assetPath: 'assets/images/moodtracker/Tenang.png',
      sizeInBytes: 1180 * 1024,
    ),
    MailAttachment(
      id: 'sample-3',
      fileName: 'lembar_latihan.png',
      assetPath: 'assets/images/homepage/Streak2-png.png',
      sizeInBytes: 1750 * 1024,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _mailboxService = widget.mailboxService ?? MockMailboxService();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    final items = await _mailboxService.getMessagesForSession(widget.booking);
    if (!mounted) return;
    setState(() {
      _messages = items;
      _isLoading = false;
    });
    _scrollToBottom(jump: true);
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

  void _handleAddAttachment() {
    if (widget.booking.isMailReadOnly) return;
    if (_attachments.length >= MailboxService.maxAttachmentsPerMessage) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maksimal 3 file lampiran dalam sekali pengiriman.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final candidate =
        _sampleAttachments[_attachments.length % _sampleAttachments.length];

    if (!candidate.isWithinSizeLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ukuran file melebihi batas maksimal 2 MB.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() {
      _attachments.add(
        MailAttachment(
          id: 'att-${DateTime.now().millisecondsSinceEpoch}-${_attachments.length}',
          fileName: candidate.fileName,
          assetPath: candidate.assetPath,
          sizeInBytes: candidate.sizeInBytes,
        ),
      );
    });
  }

  Future<void> _handleSendMessage() async {
    if (widget.booking.isMailReadOnly) return;
    final text = _messageController.text.trim();
    if (text.isEmpty && _attachments.isEmpty) return;

    setState(() => _isSending = true);
    try {
      final sent = await _mailboxService.sendMessage(
        booking: widget.booking,
        senderId: widget.currentUserId,
        senderName: widget.currentUserName,
        senderAvatarAsset: widget.currentUserAvatarAsset,
        body: text,
        attachments: _attachments,
      );

      if (!mounted) return;
      setState(() {
        _messages.add(sent);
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
                                      isReadOnly
                                          ? 'Tidak ada riwayat pesan'
                                          : 'Mulai percakapan',
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isReadOnly
                                          ? 'Masa pengiriman pesan untuk sesi ini telah berakhir.'
                                          : 'Kirim pesan atau lampiran pendukung untuk berdiskusi sebelum maupun sesudah sesi.',
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              controller: _scrollController,
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                18,
                                20,
                                18,
                              ),
                              itemCount: _messages.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final msg = _messages[index];
                                final isSender = msg.isSentBy(
                                  widget.currentUserId,
                                );

                                if (isSender) {
                                  return SenderBubble(message: msg);
                                }

                                final prevMsg = index > 0
                                    ? _messages[index - 1]
                                    : null;
                                final showHeader =
                                    prevMsg == null ||
                                    prevMsg.senderId != msg.senderId;

                                return ReceiverBubble(
                                  message: msg,
                                  showSenderHeader: showHeader,
                                );
                              },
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
                                    'Sesi telah berakhir lebih dari 48 jam. Riwayat pesan tetap dapat dibaca, namun pengiriman pesan baru telah ditutup.',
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
