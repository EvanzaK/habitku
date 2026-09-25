import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../../habits/domain/models/habit_log_entity.dart';

/// Kartu Tabel Rekap Riwayat Harian & Dataset Kebiasaan (Organic Serenity)
class DailyHistoryTableCard extends StatefulWidget {
  final List<HabitLogEntity> logs;

  const DailyHistoryTableCard({
    super.key,
    required this.logs,
  });

  @override
  State<DailyHistoryTableCard> createState() => _DailyHistoryTableCardState();
}

class _DailyHistoryTableCardState extends State<DailyHistoryTableCard> {
  String _selectedFilter = 'Semua'; // 'Semua', 'Hari Ini', '7 Hari', '30 Hari'
  String _searchQuery = '';

  List<HabitLogEntity> get _filteredLogs {
    final now = DateTime.now();
    final todayStr =
        "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    return widget.logs.where((log) {
      // Filter Tanggal
      if (_selectedFilter == 'Hari Ini') {
        if (log.dateString != todayStr) return false;
      } else if (_selectedFilter == '7 Hari') {
        final logDate = DateTime.tryParse(log.dateString);
        if (logDate != null && now.difference(logDate).inDays > 7) return false;
      } else if (_selectedFilter == '30 Hari') {
        final logDate = DateTime.tryParse(log.dateString);
        if (logDate != null && now.difference(logDate).inDays > 30) return false;
      }

      // Filter Pencarian
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchTitle = log.habitTitle.toLowerCase().contains(q);
        final matchCat = log.categoryName.toLowerCase().contains(q);
        final matchSub = log.completedSubItems.any((s) => s.toLowerCase().contains(q));
        if (!matchTitle && !matchCat && !matchSub) return false;
      }

      return true;
    }).toList();
  }

  void _exportCsv(BuildContext context) {
    if (widget.logs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada data log untuk diekspor.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('Tanggal,Waktu,Kebiasaan,Kategori,Pencapaian,Target,Satuan,Status,Sesi_Terlaksana');

    for (final l in widget.logs) {
      final timeStr = "${l.timestamp.hour.toString().padLeft(2, '0')}:${l.timestamp.minute.toString().padLeft(2, '0')}";
      final statusStr = l.isCompleted ? 'Selesai' : (l.recordedValue > 0 ? 'Sebagian' : 'Belum');
      final subItemsStr = '"${l.completedSubItems.join('; ')}"';
      buffer.writeln('${l.dateString},$timeStr,"${l.habitTitle}","${l.categoryName}",${l.recordedValue},${l.targetValue},"${l.unit}",$statusStr,$subItemsStr');
    }

    final csvText = buffer.toString();
    Clipboard.setData(ClipboardData(text: csvText));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Text('📋 ', style: TextStyle(fontSize: 22)),
            Text('Dataset CSV Berhasil Disalin!', style: HabitKuTextStyles.habitTitle),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Format CSV telah disalin ke clipboard. Kamu dapat langsung menempelkannya (paste) ke Microsoft Excel, Google Sheets, atau aplikasi spreadsheet lainnya.',
              style: HabitKuTextStyles.body.copyWith(fontSize: 12),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HabitKuColors.canvasBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HabitKuColors.borderLight),
              ),
              child: Text(
                csvText.length > 250 ? '${csvText.substring(0, 250)}...' : csvText,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: HabitKuColors.textSecondary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: HabitKuColors.emeraldDark, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredLogs;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: HabitKuColors.borderLight, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: HabitKuColors.emeraldDark.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kartu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'REKAP RIWAYAT HARIAN',
                    style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tabel Log & Dataset Aktivitas',
                    style: HabitKuTextStyles.habitTitle,
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: HabitKuColors.pillInactive,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${filtered.length} Entri Log',
                  style: HabitKuTextStyles.meta.copyWith(
                    color: HabitKuColors.emeraldDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Catatan detail riwayat pelaksanaan kebiasaan setiap hari beserta sesi & jumlahnya.',
            style: HabitKuTextStyles.body.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 14),

          // Filter Periode Pills & Tombol Ekspor CSV
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildFilterChip('Semua'),
                      const SizedBox(width: 6),
                      _buildFilterChip('Hari Ini'),
                      const SizedBox(width: 6),
                      _buildFilterChip('7 Hari'),
                      const SizedBox(width: 6),
                      _buildFilterChip('30 Hari'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _exportCsv(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: HabitKuColors.emeraldDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.download_rounded, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'CSV',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Search Field
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: HabitKuColors.canvasBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: HabitKuColors.borderLight),
            ),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'Cari kebiasaan atau sesi (e.g. Salat, Sarapan)...',
                hintStyle: TextStyle(fontSize: 11.5, color: HabitKuColors.textSecondary),
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: HabitKuColors.textSecondary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Tampilan Konten Tabel atau Empty State
          if (filtered.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: HabitKuColors.canvasBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HabitKuColors.borderLight),
              ),
              child: Column(
                children: [
                  const Text('📋', style: TextStyle(fontSize: 28)),
                  const SizedBox(height: 8),
                  Text(
                    'Belum Ada Riwayat Log',
                    style: HabitKuTextStyles.habitTitle.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lakukan kebiasaan di Beranda (centang salat, tambah stepper makan, dll.) untuk mencatat riwayat hari ini ke dalam tabel ini.',
                    textAlign: TextAlign.center,
                    style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                  ),
                ],
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: HabitKuColors.borderLight,
                ),
                child: DataTable(
                  horizontalMargin: 12,
                  columnSpacing: 16,
                  headingRowHeight: 38,
                  dataRowMinHeight: 46,
                  dataRowMaxHeight: 64,
                  headingRowColor: WidgetStateProperty.all(HabitKuColors.canvasBg),
                  columns: const [
                    DataColumn(
                      label: Text('TANGGAL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: HabitKuColors.emeraldDark)),
                    ),
                    DataColumn(
                      label: Text('KEBIASAAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: HabitKuColors.emeraldDark)),
                    ),
                    DataColumn(
                      label: Text('RINCIAN SESI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: HabitKuColors.emeraldDark)),
                    ),
                    DataColumn(
                      label: Text('PENCAPAIAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: HabitKuColors.emeraldDark)),
                    ),
                    DataColumn(
                      label: Text('STATUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: HabitKuColors.emeraldDark)),
                    ),
                  ],
                  rows: filtered.map((log) {
                    final isOver = log.recordedValue > log.targetValue;
                    final timeStr = "${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}";

                    return DataRow(
                      cells: [
                        // 1. Tanggal
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                log.dateString,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: HabitKuColors.textPrimary),
                              ),
                              Text(
                                '$timeStr WIB',
                                style: const TextStyle(fontSize: 9.5, color: HabitKuColors.textSecondary),
                              ),
                            ],
                          ),
                        ),

                        // 2. Kebiasaan
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                log.habitTitle,
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                              if (log.categoryName.isNotEmpty)
                                Text(
                                  log.categoryName,
                                  style: const TextStyle(fontSize: 9, color: HabitKuColors.textSecondary, fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                        ),

                        // 3. Rincian Sesi
                        DataCell(
                          log.completedSubItems.isEmpty
                              ? const Text('-', style: TextStyle(fontSize: 11, color: HabitKuColors.textSecondary))
                              : Wrap(
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: log.completedSubItems.map((sub) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: HabitKuColors.emeraldDark.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: HabitKuColors.emeraldDark.withOpacity(0.3)),
                                      ),
                                      child: Text(
                                        '✓ $sub',
                                        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: HabitKuColors.emeraldDark),
                                      ),
                                    );
                                  }).toList(),
                                ),
                        ),

                        // 4. Pencapaian / Target
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${log.recordedValue.toInt()} / ${log.targetValue.toInt()} ${log.unit}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: log.isCompleted ? HabitKuColors.checkGreen : HabitKuColors.textPrimary,
                                ),
                              ),
                              if (isOver) ...[
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: HabitKuColors.emeraldDark,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '+${(log.recordedValue - log.targetValue).toInt()}',
                                    style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // 5. Status Badge
                        DataCell(
                          _buildStatusBadge(log),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = label),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? HabitKuColors.emeraldDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : HabitKuColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(HabitLogEntity log) {
    if (log.isCompleted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: HabitKuColors.checkGreen.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HabitKuColors.checkGreen),
        ),
        child: const Text(
          '✓ Selesai',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: HabitKuColors.checkGreen,
          ),
        ),
      );
    } else if (log.recordedValue > 0 || log.completedSubItems.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF59E0B)),
        ),
        child: const Text(
          '⚡ Sebagian',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Color(0xFFB45309),
          ),
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: HabitKuColors.canvasBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HabitKuColors.borderLight),
        ),
        child: const Text(
          '○ Belum',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: HabitKuColors.textSecondary,
          ),
        ),
      );
    }
  }
}
