import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/colors.dart';
import '../../routes/app_routes.dart';
import '../../services/app_session.dart';
import '../../services/instructor_api_service.dart';
import '../../widgets/app_alert_dialog.dart';
import '../../widgets/nexa_keyboard.dart';

/// Daftar pilihan dropdown Bidang (semua kategori pembelajaran + Umum).
const List<String> kBidangDropdownOptions = [
  'Akademik',
  'Pengembangan Pribadi',
  'Pengembangan',
  'Komputer & Jaringan',
  'Produktivitas Kantor',
  'Industri Kreatif',
  'Gaya Hidup',
  'Bisnis',
  'Umum',
];

/// Daftar pilihan dropdown Kategori (jenjang pendidikan).
const List<String> kKategoriDropdownOptions = [
  'SMA',
  'SMK',
  'UMUM',
];

/// Halaman "Buat Profil Pengajar" sesuai desain terbaru.
/// Semua field wajib diisi; jika ada yang kosong tampil dialog
/// "Harap Isi Keterangan Terlebih Dahulu!".
class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  static const Color _pageBg = Color(0xFFF7F5F5);
  static const Color _avatarBg = Color(0xFFFBEFEF);
  static const Color _textDark = Color(0xFF1F1F1F);
  static const Color _hintGrey = Color(0xFF888888);
  static const Color _borderGrey = Color(0xFFE0E0E0);

  final _name = TextEditingController();
  final _about = TextEditingController();
  final _education = TextEditingController();
  final _experience = TextEditingController();

  String _field = '';
  String _category = '';
  String? _avatarPath;
  String? _avatarUrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = AppSession.instance.user;
    if (u != null) {
      _name.text = u.name;
      _about.text = u.about;
      _education.text = u.education;
      _experience.text = u.experience;
      _avatarPath = u.avatarPath;
      _avatarUrl = u.avatarUrl;

      if (kBidangDropdownOptions.contains(u.field)) {
        _field = u.field;
      }
      if (kKategoriDropdownOptions.contains(u.category)) {
        _category = u.category;
      } else if (u.category.contains(' - ')) {
        final parts = u.category.split(' - ');
        if (parts.length == 2) {
          if (kBidangDropdownOptions.contains(parts[0].trim())) {
            _field = parts[0].trim();
          }
          if (kKategoriDropdownOptions.contains(parts[1].trim())) {
            _category = parts[1].trim();
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    _education.dispose();
    _experience.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    FocusScope.of(context).unfocus();
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _avatarPath = picked.path);
      }
    } catch (_) {
      // Abaikan jika user membatalkan atau izin galeri ditolak
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final empty = [_name, _about, _education, _experience]
            .any((c) => c.text.trim().isEmpty) ||
        _field.isEmpty ||
        _category.isEmpty;
    if (empty) {
      showFillWarningDialog(
        context,
        text: 'Harap Isi Keterangan Terlebih Dahulu!',
      );
      return;
    }

    setState(() => _saving = true);
    AppSession.instance.saveProfile(
      name: _name.text,
      about: _about.text,
      education: _education.text,
      experience: _experience.text,
      field: _field,
      category: _category,
      avatarPath: _avatarPath,
    );

    await InstructorApiService.updateProfile(
      name: _name.text.trim(),
      bio: _about.text.trim(),
      expertise: '$_field - $_category',
      avatarPath: _avatarPath,
    );

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pushReplacementNamed(AppRoutes.profileConfirmed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      body: Column(
        children: [
          _Header(onBack: () => Navigator.of(context).maybePop()),
          Expanded(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  MediaQuery.of(context).padding.bottom + 28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AvatarUploader(
                      avatarPath: _avatarPath,
                      avatarUrl: _avatarUrl,
                      bgColor: _avatarBg,
                      onTap: _pickAvatar,
                    ),
                    const SizedBox(height: 22),
                    _FormCard(
                      title: 'Data diri',
                      children: [
                        const _FieldLabel('Nama lengkap'),
                        _InputBox(
                          controller: _name,
                          hintText: 'Contoh: Budi Santoso',
                        ),
                        const SizedBox(height: 16),
                        const _FieldLabel('Tentang saya'),
                        _InputBox(
                          controller: _about,
                          hintText: 'Ceritakan keahlian dan gaya mengajarmu',
                          minLines: 4,
                          maxLines: 5,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _FormCard(
                      title: 'Latar belakang',
                      children: [
                        const _FieldLabel('Pendidikan terakhir'),
                        _InputBox(
                          controller: _education,
                          hintText: 'Contoh: S1 Informatika',
                        ),
                        const SizedBox(height: 16),
                        const _FieldLabel('Pengalaman bekerja'),
                        _InputBox(
                          controller: _experience,
                          hintText: 'Contoh: 3 tahun sebagai programmer',
                        ),
                        const SizedBox(height: 16),
                        const _FieldLabel('Bidang'),
                        _DropdownBox(
                          value: kBidangDropdownOptions.contains(_field)
                              ? _field
                              : null,
                          hint: 'Pilih bidang',
                          options: kBidangDropdownOptions,
                          onChanged: (v) {
                            if (v != null) setState(() => _field = v);
                          },
                        ),
                        const SizedBox(height: 16),
                        const _FieldLabel('Kategori'),
                        _DropdownBox(
                          value: kKategoriDropdownOptions.contains(_category)
                              ? _category
                              : null,
                          hint: 'Pilih kategori',
                          options: kKategoriDropdownOptions,
                          onChanged: (v) {
                            if (v != null) setState(() => _category = v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor:
                              AppColors.primary.withValues(alpha: 0.65),
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Text(
                                'Simpan dan Lanjutkan',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                      ),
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

class _Header extends StatelessWidget {
  final VoidCallback onBack;
  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 16,
        20,
        18,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.arrow_back, color: AppColors.white, size: 22),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'Buat Profil Pengajar',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarUploader extends StatelessWidget {
  final String? avatarPath;
  final String? avatarUrl;
  final Color bgColor;
  final VoidCallback onTap;

  const _AvatarUploader({
    required this.avatarPath,
    required this.avatarUrl,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = avatarPath != null && avatarPath!.isNotEmpty;
    final hasUrl = avatarUrl != null && avatarUrl!.isNotEmpty;

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            CustomPaint(
              painter: _DashedCirclePainter(
                color: AppColors.primary,
                strokeWidth: 2,
              ),
              child: Container(
                width: 88,
                height: 88,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: hasFile
                      ? Image.file(File(avatarPath!), fit: BoxFit.cover)
                      : hasUrl
                          ? Image.network(
                              avatarUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(
                                  Icons.add,
                                  size: 28,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.add,
                                size: 28,
                                color: AppColors.primary,
                              ),
                            ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Unggah foto profil',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final circumference = 2 * math.pi * radius;
    const dashLength = 4.5;
    const gapLength = 4.5;
    final count = (circumference / (dashLength + gapLength)).floor();
    final step = (2 * math.pi) / count;
    final sweep = step * (dashLength / (dashLength + gapLength));

    for (var i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * step,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

class _FormCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _FormCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: _CreateProfileScreenState._textDark,
        ),
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final int minLines;
  final int maxLines;

  const _InputBox({
    required this.controller,
    required this.hintText,
    this.minLines = 1,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );

    return NexaKeyboardField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: _CreateProfileScreenState._textDark,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: _CreateProfileScreenState._hintGrey,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        enabledBorder: border(_CreateProfileScreenState._borderGrey, 1),
        border: border(_CreateProfileScreenState._borderGrey, 1),
        focusedBorder: border(AppColors.primary, 1.4),
      ),
    );
  }
}

class _DropdownBox extends StatelessWidget {
  final String? value;
  final String hint;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _DropdownBox({
    required this.value,
    required this.hint,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _CreateProfileScreenState._borderGrey,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 22,
            color: _CreateProfileScreenState._textDark,
          ),
          hint: Text(
            hint,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: _CreateProfileScreenState._textDark,
            ),
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: _CreateProfileScreenState._textDark,
          ),
          items: options
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: _CreateProfileScreenState._textDark,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
