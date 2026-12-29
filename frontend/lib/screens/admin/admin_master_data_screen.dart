/// Sub-halaman Master Data POV Admin:
/// - Aspek Diary (CRUD + Icon Picker)
/// - Dimensi Mood (CRUD + Upload Crop 1:1 272x272)
/// - Voucher Konseling (Toggle aktif/nonaktif distribusi saja)
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/diary_icon_registry.dart';
import '../../models/admin/admin_models.dart';
import '../../models/counseling/counselor_detail.dart';
import '../../services/admin_service.dart';
import '../../widgets/cards/default_card.dart';
import '../../widgets/dialogs/square_image_crop_dialog.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/display/master_asset_image.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import 'widgets/admin_shared_widgets.dart';

enum AdminMasterSection { diaryAspects, moodDimensions, vouchers }

class AdminMasterDataScreen extends StatefulWidget {
  final AdminMasterSection section;
  final AdminService? adminService;

  const AdminMasterDataScreen({
    super.key,
    required this.section,
    this.adminService,
  });

  @override
  State<AdminMasterDataScreen> createState() => _AdminMasterDataScreenState();
}

class _AdminMasterDataScreenState extends State<AdminMasterDataScreen> {
  late final AdminService _adminService;

  List<AdminDiaryAspect> _aspects = [];
  List<AdminMoodDimension> _dimensions = [];
  List<AdminVoucher> _vouchers = [];

  bool _isLoading = true;
  bool _isBusy = false;
  String? _error;

  bool get _canCreateOrEdit => widget.section != AdminMasterSection.vouchers;

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? SupabaseAdminService();
    _loadData();
  }

  String _title(BuildContext context) => switch (widget.section) {
    AdminMasterSection.diaryAspects => context.tr('admin_master_aspek'),
    AdminMasterSection.moodDimensions => context.tr('admin_master_dimensi'),
    AdminMasterSection.vouchers => context.tr('admin_master_voucher'),
  };

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      switch (widget.section) {
        case AdminMasterSection.diaryAspects:
          _aspects = await _adminService.getDiaryAspects();
        case AdminMasterSection.moodDimensions:
          _dimensions = await _adminService.getMoodDimensions();
        case AdminMasterSection.vouchers:
          _vouchers = await _adminService.getVouchers();
      }
      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('AdminMasterDataScreen loadData error: $e');
      if (!mounted) return;
      setState(() {
        _error = context.tr('admin_galat_muat');
        _isLoading = false;
      });
    }
  }

  Future<void> _openForm({Object? existing}) async {
    if (!_canCreateOrEdit) return;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => switch (widget.section) {
        AdminMasterSection.diaryAspects => _DiaryAspectFormSheet(
          adminService: _adminService,
          existing: existing as AdminDiaryAspect?,
        ),
        AdminMasterSection.moodDimensions => _MoodDimensionFormSheet(
          adminService: _adminService,
          existing: existing as AdminMoodDimension?,
        ),
        AdminMasterSection.vouchers => const SizedBox.shrink(),
      },
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('admin_master_simpan_sukses')),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      _loadData();
    }
  }

  Future<void> _toggleActive(String id, bool nextValue) async {
    setState(() => _isBusy = true);
    try {
      switch (widget.section) {
        case AdminMasterSection.diaryAspects:
          await _adminService.toggleDiaryAspectActive(id, nextValue);
        case AdminMasterSection.moodDimensions:
          await _adminService.toggleMoodDimensionActive(id, nextValue);
        case AdminMasterSection.vouchers:
          await _adminService.toggleVoucherActive(id, nextValue);
      }
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TeduhLoadingOverlay(
      isLoading: _isBusy,
      message: context.tr('admin_memproses'),
      child: Scaffold(
        backgroundColor: AppColors.warmIvory,
        floatingActionButton: _canCreateOrEdit
            ? FloatingActionButton.extended(
                onPressed: () => _openForm(),
                backgroundColor: AppColors.forestGreen,
                foregroundColor: AppColors.pureWhite,
                icon: const Icon(Icons.add_rounded),
                label: Text(context.tr('admin_master_tambah')),
              )
            : null,
        body: Column(
          children: [
            TeduhScrollHeader(
              title: _title(context),
              scrollProgress: 1.0,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.forestGreen,
                      ),
                    )
                  : _error != null
                  ? AdminEmptyOrErrorBox(
                      icon: Icons.error_outline_rounded,
                      message: _error!,
                      onRetry: _loadData,
                    )
                  : RefreshIndicator(
                      color: AppColors.forestGreen,
                      onRefresh: _loadData,
                      child: _buildList(context, textTheme),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, TextTheme textTheme) {
    switch (widget.section) {
      case AdminMasterSection.diaryAspects:
        if (_aspects.isEmpty) {
          return AdminEmptyOrErrorBox(
            icon: Icons.menu_book_outlined,
            message: context.tr('admin_master_kosong'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          itemCount: _aspects.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, idx) {
            final item = _aspects[idx];
            return _masterCard(
              context,
              textTheme: textTheme,
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.softMint.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  DiaryIconRegistry.resolve(item.iconName),
                  size: 22,
                  color: AppColors.forestGreen,
                ),
              ),
              code: item.id,
              title: item.aspectCategory,
              subtitle: item.question,
              isActive: item.isActive,
              onToggle: (v) => _toggleActive(item.id, v),
              onTap: () => _openForm(existing: item),
            );
          },
        );

      case AdminMasterSection.moodDimensions:
        if (_dimensions.isEmpty) {
          return AdminEmptyOrErrorBox(
            icon: Icons.mood_outlined,
            message: context.tr('admin_master_kosong'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          itemCount: _dimensions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, idx) {
            final item = _dimensions[idx];
            return _masterCard(
              context,
              textTheme: textTheme,
              leading: MasterAssetImage(
                source: item.imageUrl,
                size: 44,
                borderRadius: 12,
                fallbackIcon: Icons.mood_outlined,
              ),
              code: item.id,
              title: item.dimension,
              subtitle: item.question,
              extraChip: AdminStatusChip(
                label: context.tr(
                  item.isNegative
                      ? 'admin_dimensi_negatif'
                      : 'admin_dimensi_positif',
                ),
                backgroundColor: item.isNegative
                    ? AppColors.errorRed.withValues(alpha: 0.12)
                    : AppColors.softMint.withValues(alpha: 0.8),
                textColor: item.isNegative
                    ? AppColors.errorRed
                    : AppColors.forestGreen,
              ),
              isActive: item.isActive,
              onToggle: (v) => _toggleActive(item.id, v),
              onTap: () => _openForm(existing: item),
            );
          },
        );

      case AdminMasterSection.vouchers:
        if (_vouchers.isEmpty) {
          return AdminEmptyOrErrorBox(
            icon: Icons.confirmation_number_outlined,
            message: context.tr('admin_master_kosong'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          itemCount: _vouchers.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, idx) {
            if (idx == 0) {
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.softMint.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.forestGreen.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.forestGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('admin_voucher_toggle_info'),
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.forestGreen,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final item = _vouchers[idx - 1];
            final valueText = switch (item.discountType) {
              'percentage' =>
                '${item.discountValue}%'
                    '${item.maxDiscountAmount != null ? ' (maks ${CounselorDetail.formatRupiah(item.maxDiscountAmount!)})' : ''}',
              'free_session' => context.tr('admin_voucher_tipe_gratis'),
              _ => CounselorDetail.formatRupiah(item.discountValue),
            };
            final validText = item.validityDays != null
                ? context.tr(
                    'admin_voucher_masa_label',
                    params: {'days': item.validityDays!},
                  )
                : context.tr('admin_voucher_tanpa_batas');
            final detailLines = [
              '$valueText • $validText',
              if (item.description.trim().isNotEmpty) item.description.trim(),
            ].join('\n');

            return _masterCard(
              context,
              textTheme: textTheme,
              code: '${item.id} • ${item.code}',
              title: item.title,
              subtitle: detailLines,
              extraChip: AdminStatusChip(
                label: context.tr(
                  item.isActive
                      ? 'admin_master_status_aktif'
                      : 'admin_master_status_nonaktif',
                ),
                backgroundColor: item.isActive
                    ? AppColors.softMint.withValues(alpha: 0.8)
                    : AppColors.mutedText.withValues(alpha: 0.14),
                textColor: item.isActive
                    ? AppColors.forestGreen
                    : AppColors.mutedText,
              ),
              isActive: item.isActive,
              onToggle: (v) => _toggleActive(item.id, v),
              onTap: null,
            );
          },
        );
    }
  }

  Widget _masterCard(
    BuildContext context, {
    required TextTheme textTheme,
    Widget? leading,
    required String code,
    required String title,
    required String subtitle,
    Widget? extraChip,
    bool? isActive,
    ValueChanged<bool>? onToggle,
    VoidCallback? onTap,
  }) {
    final card = DefaultCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  code,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.forestGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.bodyText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle.trim(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText,
                      height: 1.35,
                    ),
                  ),
                ],
                if (extraChip != null) ...[
                  const SizedBox(height: 8),
                  extraChip,
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isActive != null && onToggle != null)
            _buildThemedSwitch(value: isActive, onChanged: onToggle)
          else if (onTap != null)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.mutedText,
              ),
            ),
        ],
      ),
    );

    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}

// =============================================================================
// SHARED FORM HELPERS (SWITCH, INPUT DECORATION, IMAGE PICKER + 272x272 CROP)
// =============================================================================

Widget _buildThemedSwitch({
  required bool value,
  required ValueChanged<bool> onChanged,
  Color activeTrackColor = AppColors.forestGreen,
}) {
  return Switch(
    value: value,
    activeThumbColor: AppColors.pureWhite,
    activeTrackColor: activeTrackColor,
    inactiveThumbColor: AppColors.forestGreen.withValues(alpha: 0.72),
    inactiveTrackColor: AppColors.warmIvory,
    trackOutlineColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return Colors.transparent;
      return AppColors.forestGreen.withValues(alpha: 0.3);
    }),
    onChanged: onChanged,
  );
}

InputDecoration _sheetInputDecoration(String hint) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: AppColors.pureWhite,
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: AppColors.forestGreen.withValues(alpha: 0.2)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: AppColors.forestGreen.withValues(alpha: 0.2)),
  ),
);

Future<Uint8List?> _pickAndCropSquare272(BuildContext context) async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(source: ImageSource.gallery);
  if (picked == null || !context.mounted) return null;

  final rawBytes = await picked.readAsBytes();
  if (!context.mounted) return null;

  return SquareImageCropDialog.show(
    context,
    imageBytes: rawBytes,
    targetSize: 272,
  );
}

Widget _buildImageUploadRow(
  BuildContext context, {
  required String label,
  required String? existingUrl,
  required Uint8List? pendingBytes,
  required IconData fallbackIcon,
  required bool isBusy,
  required VoidCallback onPick,
}) {
  final textTheme = Theme.of(context).textTheme;
  final hasImage =
      pendingBytes != null || (existingUrl != null && existingUrl.isNotEmpty);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.forestGreen,
        ),
      ),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.forestGreen.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            if (pendingBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  pendingBytes,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              )
            else
              MasterAssetImage(
                source: existingUrl,
                size: 56,
                borderRadius: 12,
                fallbackIcon: fallbackIcon,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isBusy ? null : onPick,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.forestGreen,
                  side: const BorderSide(color: AppColors.forestGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.crop_rounded, size: 18),
                label: Text(
                  context.tr(
                    hasImage ? 'admin_ganti_gambar' : 'admin_unggah_gambar',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

// =============================================================================
// 1. FORM SHEET: DIARY ASPECT (ICON PICKER)
// =============================================================================

class _DiaryAspectFormSheet extends StatefulWidget {
  final AdminService adminService;
  final AdminDiaryAspect? existing;

  const _DiaryAspectFormSheet({required this.adminService, this.existing});

  @override
  State<_DiaryAspectFormSheet> createState() => _DiaryAspectFormSheetState();
}

class _DiaryAspectFormSheetState extends State<_DiaryAspectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _catCtrl;
  late final TextEditingController _qCtrl;
  late final TextEditingController _descCtrl;
  late String _selectedIconName;
  late bool _isActive;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _catCtrl = TextEditingController(
      text: widget.existing?.aspectCategory ?? '',
    );
    _qCtrl = TextEditingController(text: widget.existing?.question ?? '');
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    _selectedIconName = widget.existing?.iconName ?? 'edit_note';
    _isActive = widget.existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _catCtrl.dispose();
    _qCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.adminService.saveDiaryAspect(
        id: widget.existing?.id,
        aspectCategory: _catCtrl.text,
        question: _qCtrl.text,
        description: _descCtrl.text,
        iconName: _selectedIconName,
        isActive: _isActive,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(
                  widget.existing == null
                      ? 'admin_master_tambah'
                      : 'admin_master_edit',
                ),
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _catCtrl,
                maxLength: 50,
                decoration: _sheetInputDecoration(
                  context.tr('admin_aspek_kategori'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? context.tr('val_wajib_diisi')
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _qCtrl,
                maxLength: 255,
                maxLines: 2,
                decoration: _sheetInputDecoration(
                  context.tr('admin_aspek_pertanyaan'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? context.tr('val_wajib_diisi')
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                maxLength: 1000,
                maxLines: 4,
                decoration: _sheetInputDecoration(
                  context.tr('admin_aspek_deskripsi'),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('admin_aspek_ikon'),
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestGreen,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: DiaryIconRegistry.options.map((opt) {
                  final selected = _selectedIconName == opt.key;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedIconName = opt.key),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.forestGreen
                            : AppColors.pureWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppColors.forestGreen
                              : AppColors.forestGreen.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        opt.icon,
                        size: 22,
                        color: selected
                            ? AppColors.pureWhite
                            : AppColors.forestGreen,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('admin_master_status_aktif'),
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.bodyText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _buildThemedSwitch(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.forestGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(context.tr('admin_simpan')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 2. FORM SHEET: MOOD DIMENSION (UPLOAD GAMBAR 272x272)
// =============================================================================

class _MoodDimensionFormSheet extends StatefulWidget {
  final AdminService adminService;
  final AdminMoodDimension? existing;

  const _MoodDimensionFormSheet({required this.adminService, this.existing});

  @override
  State<_MoodDimensionFormSheet> createState() =>
      _MoodDimensionFormSheetState();
}

class _MoodDimensionFormSheetState extends State<_MoodDimensionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qCtrl;
  late String _imageUrl;
  Uint8List? _pendingImageBytes;
  late bool _isNegative;
  late bool _isActive;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.dimension ?? '');
    _qCtrl = TextEditingController(text: widget.existing?.question ?? '');
    _imageUrl = widget.existing?.imageUrl ?? '';
    _isNegative = widget.existing?.isNegative ?? false;
    _isActive = widget.existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final cropped = await _pickAndCropSquare272(context);
    if (cropped != null && mounted) {
      setState(() => _pendingImageBytes = cropped);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      String finalImageUrl = _imageUrl;
      if (_pendingImageBytes != null) {
        finalImageUrl = await widget.adminService.uploadMasterAssetImage(
          folder: 'mood-dimensions',
          bytes: _pendingImageBytes!,
        );
      }

      await widget.adminService.saveMoodDimension(
        id: widget.existing?.id,
        dimension: _nameCtrl.text,
        question: _qCtrl.text,
        imageUrl: finalImageUrl,
        isNegative: _isNegative,
        isActive: _isActive,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(
                  widget.existing == null
                      ? 'admin_master_tambah'
                      : 'admin_master_edit',
                ),
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                maxLength: 50,
                decoration: _sheetInputDecoration(
                  context.tr('admin_dimensi_nama'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? context.tr('val_wajib_diisi')
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _qCtrl,
                maxLength: 255,
                maxLines: 2,
                decoration: _sheetInputDecoration(
                  context.tr('admin_dimensi_pertanyaan'),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? context.tr('val_wajib_diisi')
                    : null,
              ),
              const SizedBox(height: 8),
              _buildImageUploadRow(
                context,
                label: context.tr('admin_dimensi_gambar'),
                existingUrl: _imageUrl,
                pendingBytes: _pendingImageBytes,
                fallbackIcon: Icons.mood_outlined,
                isBusy: _saving,
                onPick: _pickImage,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('admin_dimensi_negatif'),
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.bodyText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _buildThemedSwitch(
                    value: _isNegative,
                    activeTrackColor: AppColors.errorRed,
                    onChanged: (v) => setState(() => _isNegative = v),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('admin_master_status_aktif'),
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.bodyText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _buildThemedSwitch(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.forestGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(context.tr('admin_simpan')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
