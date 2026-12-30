import 'package:flutter/material.dart';
import 'services/api_service_siswa.dart';
import 'services/sesi_siswa.dart';

class KehadiranScreen extends StatefulWidget {
  const KehadiranScreen({super.key});

  @override
  State<KehadiranScreen> createState() => _KehadiranScreenState();
}

class _KehadiranScreenState extends State<KehadiranScreen> {
  final int _tahun = DateTime.now().year;

  final List<String> _months = const [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  int _currentMonthIndex = DateTime.now().month - 1;

  bool _memuat = true;
  String? _error;

  // Map<bulan(1-12), Map<tanggal, status>>
  Map<int, Map<int, String>> _catatanStatusBulanan = {};

  // Daftar riwayat lengkap (sudah urut tanggal desc).
  List<Map<String, dynamic>> _riwayat = [];

  @override
  void initState() {
    super.initState();
    _muatAbsensi();
  }

  Future<void> _muatAbsensi() async {
    final idSiswa = SesiSiswa.idSiswa;
    if (idSiswa == null) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _error = 'Sesi siswa tidak ditemukan. Silakan login ulang.';
      });
      return;
    }

    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final data = await ApiServiceSiswa.ambilAbsensi(idSiswa);
      final baris = <Map<String, dynamic>>[];
      final mapBulan = <int, Map<int, String>>{};

      for (final a in data) {
        final String tglStr = '${a['tanggal'] ?? ''}';
        final DateTime? dt = DateTime.tryParse(tglStr);
        if (dt == null) continue;

        baris.add({
          'tanggal': dt,
          'status': '${a['status']}',
        });

        mapBulan.putIfAbsent(dt.month, () => {})[dt.day] = '${a['status']}';
      }

      baris.sort((x, y) => (y['tanggal'] as DateTime)
          .compareTo(x['tanggal'] as DateTime));

      // Pilih bulan terbaru yang punya data sebagai tampilan awal.
      int bulanAwal = DateTime.now().month;
      if (mapBulan.isNotEmpty) {
        final bulanTerbaru = baris.first['tanggal'] as DateTime;
        bulanAwal = bulanTerbaru.month;
      }

      if (!mounted) return;
      setState(() {
        _catatanStatusBulanan = mapBulan;
        _riwayat = baris;
        _currentMonthIndex = bulanAwal - 1;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat kehadiran: $e';
        _memuat = false;
      });
    }
  }

  int _hitung(String status, int bulanAngka) {
    final bulan = _catatanStatusBulanan[bulanAngka] ?? {};
    return bulan.values.where((s) => s == status).length;
  }

  void _tampilkanModalDetail({
    required String tanggal,
    required String status,
    required String info,
    required Color badgeBg,
    required Color badgeColor,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$tanggal ${_months[_currentMonthIndex]} $_tahun',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Nunito Sans',
                      color: Color(0xFF20243C),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Nunito Sans',
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: Color(0xFFE7E9EF), height: 28),
              const SizedBox(height: 4),
              const Text(
                'Keterangan',
                style: TextStyle(
                  color: Color(0xFF20243C),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Nunito Sans',
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE7E9EF)),
                ),
                child: Text(
                  info,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontFamily: 'Nunito Sans',
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int bulanAngka = _currentMonthIndex + 1;
    final int totalHariDalamBulan = DateTime(_tahun, bulanAngka + 1, 0).day;
    final int hariPertama = DateTime(_tahun, bulanAngka, 1).weekday;
    final int slotKosongAwal = hariPertama - 1;
    final int totalSlot = slotKosongAwal + totalHariDalamBulan;
    final int totalBaris = (totalSlot / 7).ceil();

    final statusBulanIni = _catatanStatusBulanan[bulanAngka] ?? {};

    final int jmlHadir = _hitung('Hadir', bulanAngka);
    final int jmlIzin = _hitung('Izin', bulanAngka);
    final int jmlSakit = _hitung('Sakit', bulanAngka);
    final int jmlAlpa = _hitung('Alpa', bulanAngka);

    final riwayatBulanIni = _riwayat
        .where((r) => (r['tanggal'] as DateTime).month == bulanAngka)
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kehadiran',
            style: TextStyle(
              color: Color(0xFF20243C),
              fontSize: 26,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Rekap harian • ${SesiSiswa.kelas ?? '-'}',
            style: const TextStyle(
              color: Color(0xFF777D90),
              fontSize: 11,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),

          // Pengganti Bulan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Color(0xFFE7E9EF)),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF20243C)),
                  onPressed: () {
                    if (_currentMonthIndex > 0) {
                      setState(() => _currentMonthIndex--);
                    }
                  },
                ),
                Text(
                  '${_months[_currentMonthIndex]} $_tahun',
                  style: const TextStyle(
                    color: Color(0xFF20243C),
                    fontSize: 14,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded, color: Color(0xFF20243C)),
                  onPressed: () {
                    if (_currentMonthIndex < _months.length - 1) {
                      setState(() => _currentMonthIndex++);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_memuat)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: CircularProgressIndicator(color: Color(0xFF2660F6)),
              ),
            )
          else if (_error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              child: Column(
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 44, color: Color(0xFF94A3B8)),
                  const SizedBox(height: 12),
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                          fontFamily: 'Nunito Sans')),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _muatAbsensi,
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
          else ...[
            // 4 Kartu Status Ringkasan
            Row(
              children: [
                _buildKartuStatus(
                  '$jmlHadir', 'Hadir',
                  const Color(0xFFEAF8F1), const Color(0xFF247C60),
                  'Total kehadiran $jmlHadir hari bulan ini.',
                ),
                const SizedBox(width: 8),
                _buildKartuStatus(
                  '$jmlIzin', 'Izin',
                  const Color(0xFFE9F0FE), const Color(0xFF2660F6),
                  'Total izin $jmlIzin hari bulan ini.',
                ),
                const SizedBox(width: 8),
                _buildKartuStatus(
                  '$jmlSakit', 'Sakit',
                  const Color(0xFFFFF3DC), const Color(0xFF99651E),
                  'Total sakit $jmlSakit hari bulan ini.',
                ),
                const SizedBox(width: 8),
                _buildKartuStatus(
                  '$jmlAlpa', 'Alpa',
                  const Color(0xFFFCEEF0), const Color(0xFFBE4D59),
                  'Total tanpa keterangan $jmlAlpa hari bulan ini.',
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Kalender
            Container(
              padding: const EdgeInsets.all(18),
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('Sen', style: TextStyle(color: Color(0xFF777D90), fontSize: 10, fontWeight: FontWeight.w600)),
                      Text('Sel', style: TextStyle(color: Color(0xFF777D90), fontSize: 10, fontWeight: FontWeight.w600)),
                      Text('Rab', style: TextStyle(color: Color(0xFF777D90), fontSize: 10, fontWeight: FontWeight.w600)),
                      Text('Kam', style: TextStyle(color: Color(0xFF777D90), fontSize: 10, fontWeight: FontWeight.w600)),
                      Text('Jum', style: TextStyle(color: Color(0xFF777D90), fontSize: 10, fontWeight: FontWeight.w600)),
                      Text('Sab', style: TextStyle(color: Color(0xFF777D90), fontSize: 10, fontWeight: FontWeight.w600)),
                      Text('Min', style: TextStyle(color: Color(0xFF777D90), fontSize: 10, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(totalBaris, (barisKe) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(7, (kolomKe) {
                          final int nomorSlot = (barisKe * 7) + kolomKe;
                          final int tanggal = nomorSlot - slotKosongAwal + 1;
                          if (tanggal < 1 || tanggal > totalHariDalamBulan) {
                            return _kotakKosong();
                          }
                          final int hariKe = DateTime(_tahun, bulanAngka, tanggal).weekday;
                          final bool akhirPekan = hariKe == 6 || hariKe == 7;
                          String status = statusBulanIni[tanggal] ??
                              (akhirPekan ? 'Netral' : 'Belum ada data');
                          return _kotakTanggal('$tanggal', status);
                        }),
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  const Text(
                    'Hanya tanggal yang punya catatan absensi yang berwarna.',
                    style: TextStyle(
                      color: Color(0xFF777D90),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Riwayat
            const Text(
              'Riwayat kehadiran',
              style: TextStyle(
                color: Color(0xFF20243C),
                fontSize: 18,
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (riwayatBulanIni.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: const Text(
                  'Belum ada catatan kehadiran pada bulan ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontFamily: 'Nunito Sans'),
                ),
              )
            else
              ...riwayatBulanIni.map((r) {
                final DateTime dt = r['tanggal'] as DateTime;
                final String status = r['status'] as String;
                final warna = _warnaStatus(status);
                return _itemRiwayat(
                  tgl: '${dt.day} ${_months[dt.month - 1]}',
                  ket: 'Dicatat sistem',
                  status: status,
                  bg: warna.$1,
                  textC: warna.$2,
                  onTap: () => _tampilkanModalDetail(
                    tanggal: '${dt.day}',
                    status: status,
                    info: 'Status kehadiran: $status.',
                    badgeBg: warna.$1,
                    badgeColor: warna.$2,
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }

  (Color, Color) _warnaStatus(String status) {
    switch (status) {
      case 'Hadir':
        return (const Color(0xFFEAF8F1), const Color(0xFF247C60));
      case 'Izin':
        return (const Color(0xFFE9F0FE), const Color(0xFF2660F6));
      case 'Sakit':
        return (const Color(0xFFFFF3DC), const Color(0xFF99651E));
      case 'Alpa':
        return (const Color(0xFFFCEEF0), const Color(0xFFBE4D59));
      default:
        return (const Color(0xFFF8F9F5), const Color(0xFF777D90));
    }
  }

  Widget _kotakKosong() => const SizedBox(width: 36, height: 36);

  Widget _kotakTanggal(String tgl, String status) {
    final (Color bg, Color tc) = _warnaStatus(status);
    final bool adaData = status != 'Netral' && status != 'Belum ada data';
    final FontWeight fw = adaData ? FontWeight.w800 : FontWeight.w600;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: adaData
          ? () {
              final (Color b, Color c) = _warnaStatus(status);
              _tampilkanModalDetail(
                tanggal: tgl,
                status: status,
                info: 'Status kehadiran: $status.',
                badgeBg: b,
                badgeColor: c,
              );
            }
          : null,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: adaData ? bg : const Color(0xFFF8F9F5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        child: Text(
          tgl,
          style: TextStyle(
            color: adaData ? tc : const Color(0xFF94A3B8),
            fontSize: 12,
            fontWeight: fw,
            fontFamily: 'Nunito Sans',
          ),
        ),
      ),
    );
  }

  Widget _buildKartuStatus(
    String count,
    String label,
    Color bg,
    Color textColor,
    String deskripsi,
  ) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _tampilkanModalDetail(
            tanggal: 'Rekap',
            status: label,
            info: deskripsi,
            badgeBg: bg,
            badgeColor: textColor,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                count,
                style: TextStyle(
                  color: textColor,
                  fontSize: 24,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 11,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemRiwayat({
    required String tgl,
    required String ket,
    required String status,
    required Color bg,
    required Color textC,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tgl,
                      style: const TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 13,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      ket,
                      style: const TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 11,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: textC,
                      fontSize: 11,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}