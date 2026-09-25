import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/user_profile_entity.dart';

/// Preset avatar mindful & estetis
class AvatarPreset {
  final String id;
  final String label;
  final String url;

  const AvatarPreset({
    required this.id,
    required this.label,
    required this.url,
  });
}

const List<AvatarPreset> kAvatarPresets = [
  AvatarPreset(
    id: 'default',
    label: 'Inisial',
    url: '',
  ),
  AvatarPreset(
    id: 'rayhan',
    label: 'Rayhan',
    url: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=160&auto=format&fit=crop&q=80',
  ),
  AvatarPreset(
    id: 'alya',
    label: 'Alya',
    url: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=160&auto=format&fit=crop&q=80',
  ),
  AvatarPreset(
    id: 'dimas',
    label: 'Dimas',
    url: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=160&auto=format&fit=crop&q=80',
  ),
  AvatarPreset(
    id: 'nadia',
    label: 'Nadia',
    url: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=160&auto=format&fit=crop&q=80',
  ),
  AvatarPreset(
    id: 'elena',
    label: 'Elena',
    url: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=160&auto=format&fit=crop&q=80',
  ),
];

/// Modal Bottom Sheet untuk Mengkustomisasi / Mengubah Profil Pengguna
class EditProfileModal extends StatefulWidget {
  final UserProfileEntity currentProfile;
  final Function({
    required String name,
    required String fullName,
    required String bio,
    required String avatarUrl,
  }) onSave;

  const EditProfileModal({
    super.key,
    required this.currentProfile,
    required this.onSave,
  });

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {
  late TextEditingController _nameController;
  late TextEditingController _fullNameController;
  late TextEditingController _bioController;
  late TextEditingController _customUrlController;

  late String _selectedAvatarUrl;
  bool _useCustomUrl = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentProfile.name);
    _fullNameController = TextEditingController(text: widget.currentProfile.fullName);
    _bioController = TextEditingController(text: widget.currentProfile.bio);

    _selectedAvatarUrl = widget.currentProfile.avatarUrl ?? '';

    final isPreset = kAvatarPresets.any((p) => p.url == _selectedAvatarUrl);
    _useCustomUrl = !isPreset && _selectedAvatarUrl.isNotEmpty;
    _customUrlController = TextEditingController(text: _useCustomUrl ? _selectedAvatarUrl : '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fullNameController.dispose();
    _bioController.dispose();
    _customUrlController.dispose();
    super.dispose();
  }

  Widget _buildInitialAvatar({double fontSize = 28}) {
    final initial = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()[0].toUpperCase()
        : 'K';
    return Container(
      color: const Color(0xFFD1F2E6),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: HabitKuColors.emeraldDark,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }

  void _submit() {
    final name = _nameController.text.trim();
    final fullName = _fullNameController.text.trim();
    final bio = _bioController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama panggilan wajib diisi')),
      );
      return;
    }

    String finalAvatarUrl = _selectedAvatarUrl;
    if (_useCustomUrl && _customUrlController.text.trim().isNotEmpty) {
      finalAvatarUrl = _customUrlController.text.trim();
    }

    widget.onSave(
      name: name,
      fullName: fullName.isEmpty ? name : fullName,
      bio: bio.isEmpty ? 'Membangun kebiasaan dengan tenang' : bio,
      avatarUrl: finalAvatarUrl,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: HabitKuColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Modal Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kustomisasi Profil 👤',
                  style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 17),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20, color: HabitKuColors.textSecondary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Live Preview Avatar
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: HabitKuColors.emeraldDark,
                        width: 2.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x15144D42),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: (_useCustomUrl && _customUrlController.text.trim().isNotEmpty)
                          ? Image.network(
                              _customUrlController.text.trim(),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _buildInitialAvatar(),
                            )
                          : (_selectedAvatarUrl.isNotEmpty)
                              ? Image.network(
                                  _selectedAvatarUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _buildInitialAvatar(),
                                )
                              : _buildInitialAvatar(),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: HabitKuColors.emeraldDark,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 14, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pilihan Avatar Presets
            Text(
              'PILIH AVATAR',
              style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...kAvatarPresets.map((preset) {
                    final isSelected = !_useCustomUrl && _selectedAvatarUrl == preset.url;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _useCustomUrl = false;
                            _selectedAvatarUrl = preset.url;
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
                                  width: isSelected ? 2.5 : 1.0,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: preset.url.isEmpty
                                    ? Container(
                                        color: const Color(0xFFD1F2E6),
                                        child: const Center(
                                          child: Icon(
                                            Icons.person_rounded,
                                            color: HabitKuColors.emeraldDark,
                                            size: 22,
                                          ),
                                        ),
                                      )
                                    : Image.network(
                                        preset.url,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              preset.label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? HabitKuColors.emeraldDark : HabitKuColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  // Option for custom URL
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _useCustomUrl = true;
                      });
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _useCustomUrl ? HabitKuColors.emeraldDark : HabitKuColors.canvasBg,
                            border: Border.all(
                              color: _useCustomUrl ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
                              width: 1.0,
                            ),
                          ),
                          child: Icon(
                            Icons.link_rounded,
                            size: 20,
                            color: _useCustomUrl ? Colors.white : HabitKuColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kustom',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: _useCustomUrl ? FontWeight.w700 : FontWeight.w500,
                            color: _useCustomUrl ? HabitKuColors.emeraldDark : HabitKuColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (_useCustomUrl) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _customUrlController,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  labelText: 'URL Gambar Kustom (HTTPS)',
                  hintText: 'https://images.unsplash.com/...',
                  filled: true,
                  fillColor: HabitKuColors.canvasBg,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => setState(() {}),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],

            const SizedBox(height: 16),

            // Form Fields
            TextField(
              controller: _nameController,
              style: HabitKuTextStyles.habitTitle,
              decoration: InputDecoration(
                labelText: 'Nama Panggilan',
                hintText: 'Misal: Budi, Maya, Rayhan',
                helperText: 'Ditampilkan pada sapaan: "Selamat Pagi, [Nama] ☀️"',
                filled: true,
                fillColor: HabitKuColors.canvasBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.emeraldDark, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _fullNameController,
              style: HabitKuTextStyles.habitTitle,
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                hintText: 'Misal: Budi Pratama',
                filled: true,
                fillColor: HabitKuColors.canvasBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.emeraldDark, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _bioController,
              maxLines: 2,
              style: HabitKuTextStyles.body.copyWith(fontSize: 12),
              decoration: InputDecoration(
                labelText: 'Bio / Moto Hidup',
                hintText: 'Misal: Membangun kebiasaan dengan tenang',
                filled: true,
                fillColor: HabitKuColors.canvasBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.emeraldDark, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: HabitKuColors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HabitKuColors.emeraldDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Simpan Profil',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
