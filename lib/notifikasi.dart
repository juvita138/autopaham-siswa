import 'package:flutter/material.dart';
import 'services/api_service_siswa.dart';
import 'services/sesi_siswa.dart';

class NotifikasiSiswaScreen extends StatefulWidget {
  const NotifikasiSiswaScreen({super.key});

  @override
  State<NotifikasiSiswaScreen> createState() => _NotifikasiSiswaScreenState();
}

class _NotifikasiSiswaScreenState extends State<NotifikasiSiswaScreen> {
  static const List<String> _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  int _selectedFilter = 0; // 0: Semua, 1: Akademik, 2: Sekolah
  bool _memuat = true;
  String? _error;
  List<Map<String, dynamic>> _daftarNotifikasi = [];

  @override
  void initState() {
    super.initState();
    _muatNotifikasi();
  }

  String _formatTanggal(dynamic value) {
    final teks = '${value ?? ''}'.trim();
    if (teks.isEmpty) return 'Tanpa tenggat';
    final t = DateTime.tryParse(teks);
    if (t == null) return teks;
    return '${t.day} ${_namaBulan[t.month - 1]} ${t.year}';
  }

  Future<void> _muatNotifikasi() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    final kelas = SesiSiswa.kelas ?? '';
    try {
      final data = await ApiServiceSiswa.ambilTugas(kelas);
      final daftar = data.map<Map<String, dynamic>>((t) {
        final row = Map<String, dynamic>.from(t as Map);
        final kelasTugas = '${row['kelas'] ?? kelas}';
        return {
          'id': row['id_tugas'] ?? 0,
          'kategori': 'Akademik',
          'hari': 'Hari ini',
          'judul': 'Tugas: ${row['judul'] ?? '-'}',
          'deskripsi':
              'Kelas $kelasTugas • Deadline: ${_formatTanggal(row['deadline'])}'
              '${'${row['deskripsi'] ?? ''}'.trim().isEmpty ? '' : '\n${row['deskripsi']}'}',
          'sub': 'SMA Dirgantara',
          'isRead': false,
          'icon': Icons.assignment_outlined,
          'iconBg': const Color(0xFFFFF3DC),
          'iconColor': const Color(0xFFB57929),
        };
      }).toList();

      if (!mounted) return;
      setState(() {
        _daftarNotifikasi = daftar;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat notifikasi: $e';
        _memuat = false;
      });
    }
  }

  List<Map<String, dynamic>> get _notifikasiTerfilter {
    if (_selectedFilter == 1) {
      return _daftarNotifikasi
          .where((item) => item['kategori'] == 'Akademik')
          .toList();
    } else if (_selectedFilter == 2) {
      return _daftarNotifikasi
          .where((item) => item['kategori'] == 'Sekolah')
          .toList();
    }
    return _daftarNotifikasi;
  }

  void _markAllAsRead() {
    setState(() {
      for (final item in _daftarNotifikasi) {
        item['isRead'] = true;
      }
    });
  }

  void _markSingleAsRead(Map<String, dynamic> notif) {
    setState(() {
      notif['isRead'] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int unreadCount =
        _daftarNotifikasi.where((item) => item['isRead'] == false).length;
    final List<Map<String, dynamic>> notifHariIni =
        _notifikasiTerfilter.where((n) => n['hari'] == 'Hari ini').toList();
    final List<Map<String, dynamic>> notifKemarin =
        _notifikasiTerfilter.where((n) => n['hari'] == 'Kemarin').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                  top: 18, left: 24, right: 24, bottom: 8),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE7E9EF)),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: Color(0xFF20243C),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Notifikasi',
                    style: TextStyle(
                      color: Color(0xFF20243C),
                      fontSize: 19,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F0FE),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            _memuat ? 'Memuat...' : '$unreadCount belum dibaca',
                            style: const TextStyle(
                              color: Color(0xFF2660F6),
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: unreadCount > 0 ? _markAllAsRead : null,
                          child: Text(
                            'Tandai semua dibaca',
                            style: TextStyle(
                              color: unreadCount > 0
                                  ? const Color(0xFF2660F6)
                                  : const Color(0xFF94A3B8),
                              fontSize: 12,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F2F5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          _buildTabItem('Semua', 0),
                          _buildTabItem('Akademik', 1),
                          _buildTabItem('Sekolah', 2),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_memuat)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF2660F6)),
                        ),
                      )
                    else if (_error != null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Column(
                            children: [
                              const Icon(Icons.wifi_off_rounded,
                                  size: 40, color: Color(0xFF94A3B8)),
                              const SizedBox(height: 10),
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
                                onPressed: _muatNotifikasi,
                                icon: const Icon(Icons.refresh_rounded,
                                    size: 18),
                                label: const Text('Coba lagi'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2660F6),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      if (notifHariIni.isNotEmpty) ...[
                        const Text(
                          'Hari ini',
                          style: TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 18,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...notifHariIni
                            .map((item) => _buildNotificationCard(item)),
                        const SizedBox(height: 16),
                      ],
                      if (notifKemarin.isNotEmpty) ...[
                        const Text(
                          'Kemarin',
                          style: TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 18,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...notifKemarin
                            .map((item) => _buildNotificationCard(item)),
                      ],
                      if (notifHariIni.isEmpty && notifKemarin.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Text(
                              'Belum ada notifikasi untuk kelasmu',
                              style: TextStyle(
                                color: Color(0xFF777D90),
                                fontSize: 13,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    final bool isSelected = _selectedFilter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = index),
        child: Container(
          height: 35,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF2660F6)
                  : const Color(0xFF777D90),
              fontSize: 12,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final bool isRead = item['isRead'] as bool;

    return GestureDetector(
      onTap: () => _markSingleAsRead(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead ? const Color(0xFFF8F9F5) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE7E9EF)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: item['iconBg'] as Color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                item['icon'] as IconData,
                color: item['iconColor'] as Color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['judul'] as String,
                    style: const TextStyle(
                      color: Color(0xFF20243C),
                      fontSize: 14,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item['deskripsi'] as String,
                    style: const TextStyle(
                      color: Color(0xFF777D90),
                      fontSize: 12,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item['sub'] as String,
                    style: const TextStyle(
                      color: Color(0xFF777D90),
                      fontSize: 10,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead)
              Container(
                margin: const EdgeInsets.only(top: 4, left: 6),
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF2660F6),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
