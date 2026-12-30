import 'package:flutter/material.dart';
import 'pelajaran.dart';

class MateriBaruScreen extends StatefulWidget {
  const MateriBaruScreen({super.key});

  @override
  State<MateriBaruScreen> createState() => _MateriBaruScreenState();
}

class _MateriBaruScreenState extends State<MateriBaruScreen> {
  int _selectedTab = 0; // 0: Semua, 1: PDF, 2: Video
  final TextEditingController _searchController = TextEditingController();

  final List _daftarMateri = [
    {
      'hari': 'Hari ini',
      'mapelLabel': 'BAHASA INDONESIA',
      'namaMapelRouter': 'Bahasa Indonesia',
      'judul': 'Struktur teks eksplanasi',
      'tipe': 'PDF',
      'infoFile': 'PDF • 6 halaman',
      'guru': 'Bapak Dimas',
      'waktu': 'Ditambahkan pukul 08.15',
      'status': 'Belum dibaca',
    },
    {
      'hari': 'Kemarin',
      'mapelLabel': 'MATEMATIKA • BAB 3',
      'namaMapelRouter': 'Matematika',
      'judul': 'Memahami fungsi kuadrat',
      'tipe': 'PDF',
      'infoFile': 'PDF • 8 halaman',
      'guru': 'Ibu Ratna Pratiwi, S.Pd.',
      'waktu': 'Ditambahkan 5 Oktober 2026',
      'status': 'Belum dibaca',
    },
    {
      'hari': 'Kemarin',
      'mapelLabel': 'MATEMATIKA • BAB 3',
      'namaMapelRouter': 'Matematika',
      'judul': 'Grafik dan titik puncak',
      'tipe': 'Video',
      'infoFile': 'Video • 12 menit',
      'guru': 'Ibu Ratna Pratiwi, S.Pd.',
      'waktu': 'Ditambahkan 5 Oktober 2026',
      'status': 'Belum ditonton',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filteredMateri = _daftarMateri.where((item) {
      final cocokCari = item['judul'].toString().toLowerCase().contains(query) ||
          item['mapelLabel'].toString().toLowerCase().contains(query);
      if (!cocokCari) return false;
      if (_selectedTab == 1) return item['tipe'] == 'PDF';
      if (_selectedTab == 2) return item['tipe'] == 'Video';
      return true;
    }).toList();

    final materiHariIni =
        filteredMateri.where((m) => m['hari'] == 'Hari ini').toList();
    final materiKemarin =
        filteredMateri.where((m) => m['hari'] == 'Kemarin').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF20243C),
                size: 16,
              ),
            ),
          ),
        ),
        title: const Text(
          'Materi baru',
          style: TextStyle(
            color: Color(0xFF20243C),
            fontSize: 19,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F0FE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2660F6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '3 materi baru untukmu',
                            style: TextStyle(
                              color: Color(0xFF20243C),
                              fontSize: 19,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Tambahan terbaru dari guru pelajaranmu.',
                            style: TextStyle(
                              color: Color(0xFF777D90),
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE7E9EF)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded,
                        color: Color(0xFF777D90), size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                            fontSize: 12, fontFamily: 'Nunito Sans'),
                        decoration: const InputDecoration(
                          hintText: 'Cari materi atau pelajaran',
                          hintStyle: TextStyle(
                            color: Color(0xFF777D90),
                            fontSize: 12,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    _buildTab('Semua (3)', 0),
                    _buildTab('PDF (2)', 1),
                    _buildTab('Video (1)', 2),
                  ],
                ),
              ),

              if (materiHariIni.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hari ini',
                      style: TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 18,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '6 Oktober 2026',
                      style: TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 11,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...materiHariIni.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildMateriCard(context, m),
                    )),
              ],

              if (materiKemarin.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kemarin',
                      style: TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 18,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '5 Oktober 2026',
                      style: TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 11,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...materiKemarin.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildMateriCard(context, m),
                    )),
              ],

              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Semua materi baru sudah ditampilkan • XI IPA A',
                  style: TextStyle(
                    color: Color(0xFF777D90),
                    fontSize: 11,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: Material(
        color: isSelected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () => setState(() => _selectedTab = index),
          child: Container(
            height: 35,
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

  Widget _buildMateriCard(BuildContext context, dynamic materi) {
    final bool isVideo = materi['tipe'] == 'Video';
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPelajaranRouter(
              namaPelajaran: materi['namaMapelRouter'].toString(),
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE7E9EF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              materi['mapelLabel'].toString(),
              style: const TextStyle(
                color: Color(0xFF2660F6),
                fontSize: 10,
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isVideo
                        ? const Color(0xFFEAF8F1)
                        : const Color(0xFFE9F0FE),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    isVideo
                        ? Icons.play_circle_outline_rounded
                        : Icons.description_outlined,
                    color: isVideo
                        ? const Color(0xFF247C60)
                        : const Color(0xFF2660F6),
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        materi['judul'].toString(),
                        style: const TextStyle(
                          color: Color(0xFF20243C),
                          fontSize: 14,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        materi['infoFile'].toString(),
                        style: const TextStyle(
                          color: Color(0xFF777D90),
                          fontSize: 11,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: Color(0xFF777D90)),
              ],
            ),
            const Divider(color: Color(0xFFE7E9EF), height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      materi['guru'].toString(),
                      style: const TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 11,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      materi['waktu'].toString(),
                      style: const TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 10,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F0FE),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    materi['status'].toString(),
                    style: const TextStyle(
                      color: Color(0xFF2660F6),
                      fontSize: 10,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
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