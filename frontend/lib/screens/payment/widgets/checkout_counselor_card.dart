/// Kartu ringkasan jadwal sesi dan input pesan langsung untuk konselor pada layar Checkout.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/booking_slot_item.dart';
import '../../../models/counselor.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/common/profile_avatar.dart';
import '../../../widgets/inputs/teduh_text_field.dart';

/// Menampilkan kartu rincian sesi yang dipesan bersama satu [Counselor],
/// daftar slot jam terpilih, serta kolom input pesan singkat langsung di dalam kartu.
class CheckoutCounselorCard extends StatefulWidget {
  /// Konselor yang dipilih.
  final Counselor counselor;

  /// Daftar slot jadwal yang masuk keranjang untuk [counselor].
  final List<BookingSlotItem> slots;

  /// Nilai awal pesan opsional dari pengguna untuk [counselor].
  final String initialMessage;

  /// Batas maksimal karakter pesan (default `100`).
  final int maxMessageLength;

  /// Jarak luar kartu.
  final EdgeInsetsGeometry? margin;

  /// Callback saat tombol `Edit` diketuk untuk mengubah pilihan slot.
  final VoidCallback onEditTapped;

  /// Callback saat ikon hapus pada salah satu slot diketuk.
  final ValueChanged<BookingSlotItem> onDeleteSlot;

  /// Callback setiap kali isi pesan diubah oleh pengguna.
  final ValueChanged<String> onMessageChanged;

  const CheckoutCounselorCard({
    super.key,
    required this.counselor,
    required this.slots,
    this.initialMessage = '',
    this.maxMessageLength = 100,
    this.margin,
    required this.onEditTapped,
    required this.onDeleteSlot,
    required this.onMessageChanged,
  });

  @override
  State<CheckoutCounselorCard> createState() => _CheckoutCounselorCardState();
}

class _CheckoutCounselorCardState extends State<CheckoutCounselorCard> {
  late final TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMessage.length > widget.maxMessageLength
        ? widget.initialMessage.substring(0, widget.maxMessageLength)
        : widget.initialMessage;
    _messageController = TextEditingController(text: initial);
    _messageController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _messageController.removeListener(_onTextChanged);
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentLength = _messageController.text.length;
    final isAtLimit = currentLength >= widget.maxMessageLength;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      margin: widget.margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Baris Profil Konselor + Tombol Edit
          Row(
            children: [
              ProfileAvatar(
                avatarAsset: widget.counselor.avatarAsset,
                size: 54,
                borderWidth: 1.5,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.counselor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(fontSize: 16.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.counselor.role} • ${widget.counselor.specialty}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: widget.onEditTapped,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forestGreen,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: const Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Daftar Slot Terpilih
          ...widget.slots.map((slot) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmIvory,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.forestGreen.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  slot.formattedDateOnly,
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 13,
                                      color: AppColors.forestGreen.withValues(
                                        alpha: 0.75,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      slot.timeSlot,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.bodyText,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Counselor.formatRupiah(slot.fee),
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Hapus slot',
                    onPressed: () => widget.onDeleteSlot(slot),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 34,
                    ),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.errorRed,
                      size: 20,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),

          // Input Pesan Langsung untuk Konselor
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Message (Opsional)',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.forestGreen,
                ),
              ),
              Text(
                '$currentLength/${widget.maxMessageLength}',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: isAtLimit ? FontWeight.w700 : FontWeight.w400,
                  color: isAtLimit ? AppColors.errorRed : AppColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TeduhTextField(
            controller: _messageController,
            hintText: 'Tulis topik atau keluhan singkat untuk konselor...',
            maxLines: 2,
            maxLength: widget.maxMessageLength,
            fillColor: AppColors.warmIvory,
            borderRadius: 14,
            textCapitalization: TextCapitalization.sentences,
            onChanged: widget.onMessageChanged,
          ),
        ],
      ),
    );
  }
}
