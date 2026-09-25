import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Kartu Manajemen Data & Cadangan Offline JSON
class OfflineBackupCard extends StatelessWidget {
  final VoidCallback onExport;
  final VoidCallback onImport;

  const OfflineBackupCard({
    super.key,
    required this.onExport,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: HabitKuColors.borderLight, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08144D42),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🔒', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                'DATA & CADANGAN LOKAL (OFFLINE)',
                style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Semua datamu 100% tersimpan di HP tanpa akun online. Buat cadangan file JSON untuk disimpan di tempat aman atau dipindahkan ke HP baru.',
            style: HabitKuTextStyles.body.copyWith(
              fontSize: 11,
              color: HabitKuColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),

          // Two Action Buttons: Ekspor & Impor
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onExport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HabitKuColors.emeraldDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 1,
                  ),
                  child: const Text(
                    'Ekspor Data JSON',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onImport,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: HabitKuColors.textPrimary,
                    side: const BorderSide(color: HabitKuColors.borderLight),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Impor Cadangan',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
