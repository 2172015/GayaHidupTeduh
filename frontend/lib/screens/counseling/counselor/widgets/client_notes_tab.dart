/// Tab daftar catatan tindak lanjut konselor untuk klien.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counselor_note.dart';
import '../../../../widgets/cards/default_card.dart';

class ClientNotesTab extends StatelessWidget {
  final List<CounselorNote> notes;
  final VoidCallback onAddNote;

  const ClientNotesTab({
    super.key,
    required this.notes,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      children: [
        OutlinedButton.icon(
          onPressed: onAddNote,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.forestGreen,
            backgroundColor: AppColors.pureWhite,
            side: const BorderSide(color: AppColors.forestGreen, width: 1.3),
            minimumSize: const Size(double.infinity, 46),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(23),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(
            context.tr('konselor_catatan_tombol_tambah'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 14),
        if (notes.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(
                context.tr('konselor_catatan_kosong'),
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
            ),
          )
        else
          ...notes.map((note) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DefaultCard(
                backgroundColor: AppColors.pureWhite,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppDateFormatter.formatShortDate(note.date),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(note.content, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
