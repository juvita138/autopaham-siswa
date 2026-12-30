import 'package:flutter/material.dart';
import 'pelajaran.dart';

class DetailMataPelajaranScreen extends StatefulWidget {
  const DetailMataPelajaranScreen({super.key});

  @override
  State<DetailMataPelajaranScreen> createState() =>
      _DetailMataPelajaranScreenState();
}

class _DetailMataPelajaranScreenState extends State<DetailMataPelajaranScreen> {
  int _selectedFilter = 0; // 0: Semua, 1: Ada tugas, 2: Materi baru
  final TextEditingController _searchController = TextEditingController();

  final _daftarMapel = const [
    {
      'title': 'Bahasa Indonesia',
      'teacher': 'Bapak Dimas Saputra',
      'info': '1 materi baru • XI IPA 1',
      'hasTugas': false,
      'hasMateriBaru': true,
    },
    {
      'title': 'Matematika',
      'teacher': 'Ibu Ratna Pratiwi',
      'info': '2 tugas • XI IPA 1',
      'hasTugas': true,
      'hasMateriBaru': false,
    },
    {
      'title': 'Bahasa Inggris',
      'teacher': 'Ibu Maya Lestari',
      'info': '12 materi • XI IPA 1',
      'hasTugas': false,
      'hasMateriBaru': false,
    },
    {
      'title': 'Agama',
      'teacher': 'Bapak Arif Hidayat',
      'info': '10 materi • XI IPA 1',
      'hasTugas': false,
      'hasMateriBaru': false,
    },
    {
      'title': 'Sejarah',
      'teacher': 'Bapak Budi Santoso',
      'info': '8 materi • XI IPA 1',
      'hasTugas': false,
      'hasMateriBaru': false,
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigasiKeDetail(BuildContext context, String namaMapel) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (context) => DetailPelajaranRouter(namaPelajaran: namaMapel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _daftarMapel.where((mapel) {
      final title = mapel['title'].toString().toLowerCase();
      final query = _searchController.text.toLowerCase();
      final matchesSearch = title.contains(query);

      if (!matchesSearch) return false;

      if (_selectedFilter == 1) return mapel['hasTugas'] == true;
      if (_selectedFilter == 2) return mapel['hasMateriBaru'] == true;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Judul
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 36, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mata pelajaran',
                    style: TextStyle(
                      color: Color(0xFF1B2038),
                      fontSize: 28,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'XI IPA 1 • 5 mata pelajaran',
                    style: TextStyle(
                      color: Color(0xFF777D90),
                      fontSize: 13,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Box
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE7E9EF)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF777D90),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Cari mata pelajaran',
                              hintStyle: TextStyle(
                                color: Color(0xFF9AA0B2),
                                fontSize: 13,
                                fontFamily: 'Nunito Sans',
                              ),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Filter Bar
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F2F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        _buildFilterTab('Semua', 0),
                        _buildFilterTab('Ada tugas', 1),
                        _buildFilterTab('Materi baru', 2),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // List Kartu Pelajaran
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: filteredList.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = filteredList[index];
                  return _buildMapelCard(
                    context: context,
                    title: item['title'].toString(),
                    teacher: item['teacher'].toString(),
                    info: item['info'].toString(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab(String label, int index) {
    final bool isSelected = _selectedFilter == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _selectedFilter = index;
          });
        },
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF2660F6) : const Color(0xFF777D90),
              fontSize: 12,
              fontFamily: 'Nunito Sans',
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMapelCard({
    required BuildContext context,
    required String title,
    required String teacher,
    required String info,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE7E9EF)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _navigasiKeDetail(context, title),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon Buku
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F0FE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Color(0xFF2660F6),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                // Informasi Teks
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF1B2038),
                          fontSize: 16,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        teacher,
                        style: const TextStyle(
                          color: Color(0xFF777D90),
                          fontSize: 12,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        info,
                        style: const TextStyle(
                          color: Color(0xFF2660F6),
                          fontSize: 11,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                // Tombol Siku / Arrow
                IconButton(
                  icon: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: Color(0xFF777D90),
                  ),
                  onPressed: () => _navigasiKeDetail(context, title),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}