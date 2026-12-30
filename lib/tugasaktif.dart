import 'package:flutter/material.dart';
import 'services/api_service_siswa.dart';
import 'services/sesi_siswa.dart';

class TugasAktifScreen extends StatefulWidget {
  // Kelas opsional; bila kosong memakai kelas siswa yang sedang login.
  final String? kelas;

  const TugasAktifScreen({super.key, this.kelas});

  @override
  State<TugasAktifScreen> createState() => _TugasAktifScreenState();
}

class _TugasAktifScreenState extends State<TugasAktifScreen> {
  int _selectedFilter = 0; // 0: Semua, 1: Belum selesai, 2: Selesai

  bool _memuat = true;
  String? _error;
  List<Map<String, dynamic>> _daftarTugas = [];

  @override
  void initState() {
    super.initState();
    _muatTugas();
  }

  Future<void> _muatTugas() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    final kelas = widget.kelas ?? SesiSiswa.kelas ?? '';
    try {
      final data = await ApiServiceSiswa.ambilTugas(kelas);
      final now = DateTime.now();

      final dipetakan = data.map<Map<String, dynamic>>((t) {
        final String deadlineStr = '${t['deadline'] ?? ''}';
        DateTime? deadline;
        if (deadlineStr.isNotEmpty) {
          deadline = DateTime.tryParse(deadlineStr);
        }

        String tag = 'Tanpa tenggat';
        Color tagBg = const Color(0xFFF0F2F5);
        Color tagColor = const Color(0xFF777D90);

        if (deadline != null) {
          final selisih = deadline.difference(now).inDays;
          if (selisih < 0) {
            tag = 'Lewat tenggat';
            tagBg = const Color(0xFFFCEEF0);
            tagColor = const Color(0xFFBE4D59);
          } else if (selisih == 0) {
            tag = 'Hari ini';
            tagBg = const Color(0xFFFFF3DC);
            tagColor = const Color(0xFF99651E);
          } else {
            tag = '$selisih hari lagi';
            tagBg = const Color(0xFFE9F0FE);
            tagColor = const Color(0xFF2660F6);
          }
        }

        final String deadlineLabel = deadline != null
            ? '${deadline.day}/${deadline.month}/${deadline.year}'
            : 'Belum ada tenggat';

        return {
          'mapel': '${t['kelas'] ?? ''}'.toUpperCase(),
          'judul': '${t['judul']}',
          'guru': '${t['deskripsi'] ?? 'Kerjakan dengan baik'}',
          'deadline': deadlineLabel,
          'tag': tag,
          'tagBg': tagBg,
          'tagColor': tagColor,
          'isDone': false,
        };
      }).toList();

      if (!mounted) return;
      setState(() {
        _daftarTugas = dipetakan;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat tugas: $e';
        _memuat = false;
      });
    }
  }

  List<Map<String, dynamic>> get _tugasTerfilter {
    if (_selectedFilter == 1) {
      return _daftarTugas.where((tugas) => tugas['isDone'] == false).toList();
    } else if (_selectedFilter == 2) {
      return _daftarTugas.where((tugas) => tugas['isDone'] == true).toList();
    }
    return _daftarTugas;
  }

  @override
  Widget build(BuildContext context) {
    final int jumlahSemua = _daftarTugas.length;
    final int jumlahBelumSelesai =
        _daftarTugas.where((t) => t['isDone'] == false).length;
    final int jumlahSelesai =
        _daftarTugas.where((t) => t['isDone'] == true).length;
    final tugasDitampilkan = _tugasTerfilter;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF20243C), size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tugas Aktif',
          style: TextStyle(
            color: Color(0xFF20243C),
            fontSize: 18,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Info Ringkas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF2660F6),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PENGINGAT BELAJAR',
                    style: TextStyle(
                      color: Color(0xFFBEEEDB),
                      fontSize: 11,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ada $jumlahBelumSelesai tugas aktif yang perlu kamu selesaikan.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kumpulkan tepat waktu untuk menjaga konsistensi nilaimu!',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontFamily: 'Nunito Sans',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Filter Status
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _filterButton('Semua ($jumlahSemua)', 0),
                  _filterButton('Belum ($jumlahBelumSelesai)', 1),
                  _filterButton('Selesai ($jumlahSelesai)', 2),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // State Loading / Error / Daftar
            if (_memuat)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: CircularProgressIndicator(color: Color(0xFF2660F6)),
                ),
              )
            else if (_error != null)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                child: Column(
                  children: [
                    const Icon(Icons.wifi_off_rounded,
                        size: 44, color: Color(0xFF94A3B8)),
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 13,
                        fontFamily: 'Nunito Sans',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _muatTugas,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Coba lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2660F6),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            else if (tugasDitampilkan.isEmpty)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Icon(
                      _selectedFilter == 2
                          ? Icons.task_alt_rounded
                          : Icons.inbox_outlined,
                      size: 48,
                      color: const Color(0xFF94A3B8),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _selectedFilter == 2
                          ? 'Belum ada tugas yang diselesaikan'
                          : 'Tidak ada tugas pada kategori ini',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...tugasDitampilkan.map((tugas) => _buildTugasCard(tugas)),
          ],
        ),
      ),
    );
  }

  Widget _filterButton(String label, int index) {
    final bool isSelected = _selectedFilter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = index),
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF2660F6)
                  : const Color(0xFF777D90),
              fontSize: 12,
              fontFamily: 'Nunito Sans',
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTugasCard(dynamic item) {
    final bool isDone = item['isDone'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7E9EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item['mapel'] as String,
                style: const TextStyle(
                  color: Color(0xFF2660F6),
                  fontSize: 11,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item['tagBg'] as Color,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  item['tag'] as String,
                  style: TextStyle(
                    color: item['tagColor'] as Color,
                    fontSize: 11,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item['judul'] as String,
            style: const TextStyle(
              color: Color(0xFF20243C),
              fontSize: 16,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item['guru'] as String,
            style: const TextStyle(
              color: Color(0xFF777D90),
              fontSize: 12,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
            ),
          ),
          const Divider(color: Color(0xFFE7E9EF), height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 15, color: Color(0xFF777D90)),
                  const SizedBox(width: 6),
                  Text(
                    item['deadline'] as String,
                    style: const TextStyle(
                      color: Color(0xFF777D90),
                      fontSize: 11,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isDone
                            ? 'Melihat nilai ${item['mapel']}'
                            : 'Membuka lembar tugas ${item['mapel']}',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isDone ? const Color(0xFF10B981) : const Color(0xFF2660F6),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  isDone ? 'Selesai' : 'Kerjakan',
                  style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}