import 'package:flutter/material.dart';
import 'pencarian.dart';
import 'pengaturan_siswa.dart';
import 'pelajaran.dart';
import 'kehadiran.dart';
import 'tugasaktif.dart';
import 'notifikasi.dart';
import 'materi_baru.dart';
import 'services/sesi_siswa.dart';
import 'services/api_service_siswa.dart';

class DashboardSiswa extends StatefulWidget {
  const DashboardSiswa({super.key});

  @override
  State<DashboardSiswa> createState() => _DashboardSiswaState();
}

class _DashboardSiswaState extends State<DashboardSiswa> {
  int _currentIndex = 0;

  final List<Widget> _tabs =  [
    const _TabBeranda(),
    const _TabMataPelajaran(),
    const KehadiranScreen(),
    const _TabNilai(),
    const PengaturanSiswaTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: _tabs[_currentIndex],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 12, left: 12, right: 12, bottom: 10),
      decoration: const ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 1, color: Color(0xFFE7E9EF)),
        ),
      ),
      child: Row(
        children: [
          _navItem(0, 'Beranda'),
          _navItem(1, 'Pelajaran'),
          _navItem(2, 'Kehadiran'),
          _navItem(3, 'Nilai'),
          _navItem(4, 'Akun'),
        ],
      ),
    );
  }

  Widget _navItem(int index, String label) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 30,
              decoration: ShapeDecoration(
                color: isSelected ? const Color(0xFFE9F0FE) : Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Icon(
                _getNavIcon(index),
                size: 20,
                color: isSelected
                    ? const Color(0xFF2660F6)
                    : const Color(0xFF777D90),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF2660F6)
                    : const Color(0xFF777D90),
                fontSize: 10,
                fontFamily: 'Nunito Sans',
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNavIcon(int index) {
    switch (index) {
      case 0:
        return Icons.home_rounded;
      case 1:
        return Icons.menu_book_rounded;
      case 2:
        return Icons.event_available_rounded;
      case 3:
        return Icons.stars_rounded;
      case 4:
        return Icons.person_rounded;
      default:
        return Icons.circle;
    }
  }
}

// -------------------------------------------------------------
// TAB 0: BERANDA
// -------------------------------------------------------------
class _TabBeranda extends StatefulWidget {
  const _TabBeranda();

  static String _inisialNama(String nama) {
    final parts = nama.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  State<_TabBeranda> createState() => _TabBerandaState();
}

class _TabBerandaState extends State<_TabBeranda> {
  static const List<String> _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static const int _kkm = 75;

  bool _memuat = true;
  List<Map<String, dynamic>> _tugas = [];
  int _hadir = 0;
  int _totalAbsensi = 0;
  int _tuntas = 0;
  int _totalNilai = 0;
  double? _rataNilai;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final idSiswa = SesiSiswa.idSiswa;
    final kelas = SesiSiswa.kelas ?? '';
    try {
      final hasil = await Future.wait<List<dynamic>>([
        ApiServiceSiswa.ambilTugas(kelas),
        if (idSiswa != null)
          ApiServiceSiswa.ambilAbsensi(idSiswa)
        else
          Future<List<dynamic>>.value(const []),
        if (idSiswa != null)
          ApiServiceSiswa.ambilNilai(idSiswa)
        else
          Future<List<dynamic>>.value(const []),
      ]);
      final tugas = hasil[0].map<Map<String, dynamic>>((t) {
        final row = Map<String, dynamic>.from(t as Map);
        return {
          'judul': '${row['judul'] ?? '-'}',
          'kelas': '${row['kelas'] ?? ''}',
          'deadline': _parseTanggal(row['deadline']),
        };
      }).toList();

      final absensi = hasil[1];
      final hadir = absensi
          .where((a) => '${(a as Map)['status']}'.toLowerCase() == 'hadir')
          .length;

      final nilai = hasil[2]
          .map<double>((n) =>
              double.tryParse('${(n as Map)['nilai']}') ?? 0)
          .toList();
      final rata = nilai.isEmpty
          ? null
          : nilai.reduce((a, b) => a + b) / nilai.length;

      if (!mounted) return;
      setState(() {
        _tugas = tugas;
        _hadir = hadir;
        _totalAbsensi = absensi.length;
        _totalNilai = nilai.length;
        _tuntas = nilai.where((n) => n >= _kkm).length;
        _rataNilai = rata;
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _memuat = false);
    }
  }

  DateTime? _parseTanggal(dynamic value) {
    final teks = '${value ?? ''}'.trim();
    if (teks.isEmpty) return null;
    final t = DateTime.tryParse(teks);
    return t == null ? null : DateTime(t.year, t.month, t.day);
  }

  String _formatTanggal(DateTime? tanggal) {
    if (tanggal == null) return 'Tanpa tenggat';
    return '${tanggal.day} ${_namaBulan[tanggal.month - 1]} ${tanggal.year}';
  }

  String _predikat(double v) {
    if (v >= 90) return 'A';
    if (v >= 80) return 'B';
    if (v >= 70) return 'C';
    if (v >= 60) return 'D';
    return 'E';
  }

  Map<String, dynamic>? _tugasTerdekat() {
    if (_tugas.isEmpty) return null;
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final mendatang = _tugas
        .where((t) =>
            t['deadline'] != null &&
            !(t['deadline'] as DateTime).isBefore(hariIni))
        .toList()
      ..sort((a, b) =>
          (a['deadline'] as DateTime).compareTo(b['deadline'] as DateTime));
    if (mendatang.isNotEmpty) return mendatang.first;
    final denganTenggat =
        _tugas.where((t) => t['deadline'] != null).toList()
          ..sort((a, b) =>
              (b['deadline'] as DateTime).compareTo(a['deadline'] as DateTime));
    if (denganTenggat.isNotEmpty) return denganTenggat.first;
    return _tugas.first;
  }

  int? get _persenKehadiran => _totalAbsensi == 0
      ? null
      : (_hadir / _totalAbsensi * 100).round();

  @override
  Widget build(BuildContext context) {
    final tugasTerdekat = _tugasTerdekat();
    final String jumlahTugas = _memuat ? '...' : '${_tugas.length}';
    final String persenHadir = _memuat
        ? '...'
        : (_persenKehadiran == null ? '-' : '$_persenKehadiran%');
    final String rataTeks = _memuat
        ? '...'
        : (_rataNilai == null
            ? '-'
            : _rataNilai!.toStringAsFixed(1).replaceAll('.', ','));

    String tag = 'Tanpa tenggat';
    Color tagBg = const Color(0xFFF0F2F5);
    Color tagColor = const Color(0xFF777D90);
    if (tugasTerdekat != null && tugasTerdekat['deadline'] != null) {
      final deadline = tugasTerdekat['deadline'] as DateTime;
      final now = DateTime.now();
      final selisih =
          deadline.difference(DateTime(now.year, now.month, now.day)).inDays;
      if (selisih < 0) {
        tag = 'Lewat tenggat';
        tagBg = const Color(0xFFFCEEF0);
        tagColor = const Color(0xFFBE4D59);
      } else if (selisih == 0) {
        tag = 'Hari ini';
        tagBg = const Color(0xFFFFF3DC);
        tagColor = const Color(0xFF99651E);
      } else if (selisih == 1) {
        tag = 'Besok';
        tagBg = const Color(0xFFFFF3DC);
        tagColor = const Color(0xFF99651E);
      } else {
        tag = '$selisih hari lagi';
        tagBg = const Color(0xFFE9F0FE);
        tagColor = const Color(0xFF2660F6);
      }
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF2660F6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9.45)),
                    ),
                    child: const Icon(Icons.school_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text('AUTO PAHAM',
                      style: TextStyle(
                          color: Color(0xFF20243C),
                          fontSize: 19,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800)),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const NotifikasiSiswaScreen()),
                  );
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: ShapeDecoration(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side:
                          const BorderSide(color: Color(0xFFE7E9EF), width: 1),
                    ),
                  ),
                  child: const Icon(Icons.notifications_none_rounded,
                      color: Color(0xFF20243C)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: ShapeDecoration(
                    color: const Color(0xFFBEEEDB),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24))),
                alignment: Alignment.center,
                child: Text(
                    _TabBeranda._inisialNama(SesiSiswa.nama ?? 'S'),
                    style: const TextStyle(
                        color: Color(0xFF247C60),
                        fontSize: 14.40,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Halo, ${SesiSiswa.nama ?? 'Siswa'}! 👋',
                      style: const TextStyle(
                          color: Color(0xFF20243C),
                          fontSize: 24,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800)),
                  Text('${SesiSiswa.kelas ?? '-'} • Siswa Aktif',
                      style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // BANNER CAROUSEL (Bisa digeser ke kanan dan kiri)
          _BannerCarousel(jumlahTugas: _memuat ? null : _tugas.length),
          const SizedBox(height: 20),

          Row(
            children: [
              _statBox(
                jumlahTugas,
                'Tugas aktif',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => TugasAktifScreen(kelas: SesiSiswa.kelas)),
                  );
                },
              ),
              const SizedBox(width: 10),
              _statBox(
                persenHadir,
                'Kehadiran',
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _persenKehadiran == null
                                ? 'Kehadiran: -'
                                : 'Kehadiran: $_persenKehadiran%',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Nunito Sans',
                              color: Color(0xFF20243C),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _totalAbsensi == 0
                                ? 'Belum ada data kehadiran yang tercatat.'
                                : 'Kamu hadir $_hadir dari total $_totalAbsensi hari tercatat.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF777D90),
                              fontFamily: 'Nunito Sans',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              _statBox(
                rataTeks,
                'Rata-rata nilai',
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (ctx) => Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _rataNilai == null
                                ? 'Rata-rata Nilai: -'
                                : 'Rata-rata Nilai: $rataTeks (Predikat ${_predikat(_rataNilai!)})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Nunito Sans',
                              color: Color(0xFF20243C),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _totalNilai == 0
                                ? 'Belum ada nilai yang tercatat.'
                                : '$_tuntas dari $_totalNilai nilai memenuhi KKM.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF777D90),
                              fontFamily: 'Nunito Sans',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tugas terdekat',
                style: TextStyle(
                  color: Color(0xFF20243C),
                  fontSize: 18,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => TugasAktifScreen(kelas: SesiSiswa.kelas)),
                  );
                },
                child: const Text(
                  'Lihat semua',
                  style: TextStyle(
                    color: Color(0xFF2660F6),
                    fontSize: 12,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_memuat)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Memuat tugas...',
                style: TextStyle(
                    color: Color(0xFF777D90),
                    fontSize: 12,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w500),
              ),
            )
          else if (tugasTerdekat == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Belum ada tugas untuk kelas ${SesiSiswa.kelas ?? '-'}.',
                style: const TextStyle(
                    color: Color(0xFF777D90),
                    fontSize: 12,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w500),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        ('${tugasTerdekat['kelas']}'.trim().isEmpty
                                ? (SesiSiswa.kelas ?? '')
                                : '${tugasTerdekat['kelas']}')
                            .toUpperCase(),
                        style: const TextStyle(
                            color: Color(0xFF2660F6),
                            fontSize: 11,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: ShapeDecoration(
                          color: tagBg,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99))),
                      child: Text(tag,
                          style: TextStyle(
                              color: tagColor,
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${tugasTerdekat['judul']}',
                    style: const TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 17,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded,
                        size: 15, color: Color(0xFF777D90)),
                    const SizedBox(width: 6),
                    Text(
                        _formatTanggal(
                            tugasTerdekat['deadline'] as DateTime?),
                        style: const TextStyle(
                            color: Color(0xFF777D90),
                            fontSize: 11,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _statBox(String val, String label, {VoidCallback? onTap}) {
    return Expanded(
      child: Container(
        decoration: ShapeDecoration(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)),
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(17),
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.analytics_outlined,
                      color: Color(0xFF2660F6), size: 20),
                  const SizedBox(height: 6),
                  Text(
                    val,
                    style: const TextStyle(
                      color: Color(0xFF20243C),
                      fontSize: 23,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 10,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// WIDGET CAROUSEL BANNER BERANDA
// -------------------------------------------------------------
class _BannerCarousel extends StatefulWidget {
  final int? jumlahTugas;

  const _BannerCarousel({this.jumlahTugas});

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.93);
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 168,
          child: PageView(
            controller: _pageController,
            padEnds: false,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            children: [
              // SLIDE 1: Kartu Biru + Ikon Buku di Kanan
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: ShapeDecoration(
                    color: const Color(0xFF2660F6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'LANGKAH KECIL HARI INI',
                              style: TextStyle(
                                color: Color(0xFFBEEEDB),
                                fontSize: 10,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Masa depan dimulai\ndari rasa ingin tahu.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.jumlahTugas == null
                                  ? 'Semangat belajar hari ini. Yuk, mulai!'
                                  : widget.jumlahTugas == 0
                                      ? 'Belum ada tugas baru. Tetap semangat belajar!'
                                      : 'Ada ${widget.jumlahTugas} tugas menantimu. Yuk, mulai!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // SLIDE 2: Kartu Gambar Ilustrasi
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFE4E7EC),
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Image.asset(
                  'assets/images/banner_belajar.jpeg',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Text(
                        'Gambar belum ditemukan di\nassets/images/banner_belajar.jpeg',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Indikator Titik di Bawah Banner
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(2, (index) {
            final isActive = _currentPage == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF2660F6)
                    : const Color(0xFFD0D5DD),
                borderRadius: BorderRadius.circular(99),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------
// TAB 1: MATA PELAJARAN
// -------------------------------------------------------------
class _TabMataPelajaran extends StatelessWidget {
  const _TabMataPelajaran();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mata pelajaran',
            style: TextStyle(
              color: Color(0xFF20243C),
              fontSize: 26,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'XI IPA 1 • 5 mata pelajaran',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 11,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),

          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PencarianPelajaranKosong(),
                  ),
                );
              },
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(width: 1, color: const Color(0xFFE7E9EF)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded,
                        size: 20, color: Color(0xFF777D90)),
                    SizedBox(width: 9),
                    Text(
                      'Cari mata pelajaran',
                      style: TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 13,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                _ChipItem(
                  label: 'Semua',
                  isSelected: true,
                  onTap: () {},
                ),
                _ChipItem(
                  label: 'Ada tugas',
                  isSelected: false,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TugasAktifScreen(kelas: SesiSiswa.kelas),
                      ),
                    );
                  },
                ),
                _ChipItem(
                  label: 'Materi baru',
                  isSelected: false,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MateriBaruScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const _SubjectCard(
            title: 'Bahasa Indonesia',
            teacher: 'Bapak Dimas Saputra',
            desc: '1 materi baru • XI IPA 1',
            iconBg: Color(0xFFEAF8F1),
          ),
          const _SubjectCard(
            title: 'Matematika',
            teacher: 'Ibu Ratna Pratiwi',
            desc: '2 tugas • XI IPA 1',
            iconBg: Color(0xFFE9F0FE),
          ),
          const _SubjectCard(
            title: 'Bahasa Inggris',
            teacher: 'Ibu Maya Lestari',
            desc: '12 materi • XI IPA 1',
            iconBg: Color(0xFFE9F0FE),
          ),
          const _SubjectCard(
            title: 'Agama',
            teacher: 'Bapak Arif Hidayat',
            desc: '10 materi • XI IPA 1',
            iconBg: Color(0xFFE9F0FE),
          ),
          const _SubjectCard(
            title: 'Sejarah',
            teacher: 'Bapak Budi Santoso',
            desc: '8 materi • XI IPA 1',
            iconBg: Color(0xFFE9F0FE),
          ),
        ],
      ),
    );
  }
}

class _ChipItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChipItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: isSelected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: Container(
            height: 36,
            alignment: Alignment.center,
            child: Text(
              label,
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
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final String title;
  final String teacher;
  final String desc;
  final Color iconBg;

  const _SubjectCard(
      {required this.title,
      required this.teacher,
      required this.desc,
      required this.iconBg});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)),
            borderRadius: BorderRadius.circular(20)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    DetailPelajaranRouter(namaPelajaran: title),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: ShapeDecoration(
                      color: iconBg,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13))),
                  child: const Icon(Icons.menu_book_rounded,
                      color: Color(0xFF2660F6), size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: Color(0xFF20243C),
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800)),
                      Text(teacher,
                          style: const TextStyle(
                              color: Color(0xFF777D90),
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(desc,
                          style: const TextStyle(
                              color: Color(0xFF2660F6),
                              fontSize: 10,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 16, color: Color(0xFF777D90)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// TAB 3: PENILAIAN
// -------------------------------------------------------------
class _TabNilai extends StatefulWidget {
  const _TabNilai();

  @override
  State<_TabNilai> createState() => _TabNilaiState();
}

class _TabNilaiState extends State<_TabNilai> {
  bool _memuat = true;
  String? _error;
  List<Map<String, dynamic>> _nilai = [];

  static const int kkm = 75;

  @override
  void initState() {
    super.initState();
    _muatNilai();
  }

  Future<void> _muatNilai() async {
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
      final data = await ApiServiceSiswa.ambilNilai(idSiswa);
      final dipetakan = data.map<Map<String, dynamic>>((n) {
        final double nilai = double.tryParse('${n['nilai']}') ?? 0;
        return {
          'mapel': '${n['mapel']}',
          'nilai': nilai,
          'tanggal': '${n['tanggal'] ?? ''}',
        };
      }).toList();

      if (!mounted) return;
      setState(() {
        _nilai = dipetakan;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat nilai: $e';
        _memuat = false;
      });
    }
  }

  String _predikat(double v) {
    if (v >= 90) return 'A';
    if (v >= 80) return 'B';
    if (v >= 70) return 'C';
    if (v >= 60) return 'D';
    return 'E';
  }

  String _labelRata(double v) {
    if (v >= 90) return 'Baik sekali';
    if (v >= 80) return 'Baik';
    if (v >= 70) return 'Cukup';
    return 'Perlu improves';
  }

  @override
  Widget build(BuildContext context) {
    final double rata = _nilai.isEmpty
        ? 0
        : _nilai.fold<double>(0, (s, e) => s + (e['nilai'] as double)) /
            _nilai.length;
    final int tuntas =
        _nilai.where((n) => (n['nilai'] as double) >= kkm).length;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Penilaian',
              style: TextStyle(
                  color: Color(0xFF20243C),
                  fontSize: 26,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800)),
          const Text('Hasil dari setiap usahamu',
              style: TextStyle(
                  color: Color(0xFF777D90),
                  fontSize: 11,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: ShapeDecoration(
              color: const Color(0xFF2660F6),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rata-rata nilai sementara',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                        _memuat ? '...' : rata.toStringAsFixed(1).replaceAll('.', ','),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 46,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: ShapeDecoration(
                          color: const Color(0xFFEAF8F1),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99))),
                      child: Text(
                          _memuat ? 'Memuat...' : _labelRata(rata),
                          style: const TextStyle(
                              color: Color(0xFF247C60),
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                    _memuat
                        ? 'Mengambil data nilai...'
                        : '$tuntas dari ${_nilai.length} mata pelajaran memenuhi KKM',
                    style: const TextStyle(
                        color: Color(0xFFBEEEDB),
                        fontSize: 12,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text('Nilai per pelajaran',
              style: TextStyle(
                  color: Color(0xFF20243C),
                  fontSize: 18,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),

          if (_memuat)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: CircularProgressIndicator(color: Color(0xFF2660F6)),
              ),
            )
          else if (_error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Column(
                children: [
                  const Icon(Icons.wifi_off_rounded,
                      size: 40, color: Color(0xFF94A3B8)),
                  const SizedBox(height: 10),
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                          fontFamily: 'Nunito Sans')),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _muatNilai,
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
          else if (_nilai.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              child: const Column(
                children: [
                  Icon(Icons.inbox_outlined, size: 44, color: Color(0xFF94A3B8)),
                  SizedBox(height: 10),
                  Text('Belum ada nilai yang tercatat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                          fontFamily: 'Nunito Sans')),
                ],
              ),
            )
          else
            ..._nilai.map((n) {
              final double v = n['nilai'] as double;
              final bool tuntasNilai = v >= kkm;
              return _gradeCard(
                n['mapel'] as String,
                v.toStringAsFixed(0),
                _predikat(v),
                tuntas: tuntasNilai,
              );
            }),
        ],
      ),
    );
  }

  Widget _gradeCard(String subject, String score, String grade,
      {bool tuntas = true}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)),
            borderRadius: BorderRadius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subject,
                  style: const TextStyle(
                      color: Color(0xFF20243C),
                      fontSize: 14,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800)),
              Text(tuntas ? 'Tuntas • KKM $kkm' : 'Belum tuntas • KKM $kkm',
                  style: TextStyle(
                      color: tuntas
                          ? const Color(0xFF247C60)
                          : const Color(0xFFBE4D59),
                      fontSize: 10,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w500)),
            ],
          ),
          Row(
            children: [
              Container(
                width: 42,
                height: 38,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                    color: const Color(0xFFE9F0FE),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11))),
                child: Text(score,
                    style: const TextStyle(
                        color: Color(0xFF2660F6),
                        fontSize: 19,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Text(grade,
                  style: const TextStyle(
                      color: Color(0xFF777D90),
                      fontSize: 12,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}
