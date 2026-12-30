import 'package:flutter/material.dart';
import 'pelajaran.dart';

class PencarianPelajaranKosong extends StatefulWidget {
  const PencarianPelajaranKosong({super.key});

  @override
  State<PencarianPelajaranKosong> createState() =>
      _PencarianPelajaranKosongState();
}

class _PencarianPelajaranKosongState extends State<PencarianPelajaranKosong> {
  final TextEditingController _controller =
      TextEditingController(text: 'Astronomi');

  final List _semuaMapel = [
    {'title': 'Bahasa Indonesia', 'sub': 'Bapak Dimas Saputra • 1 materi baru'},
    {'title': 'Matematika', 'sub': 'Ibu Ratna Pratiwi • 2 tugas aktif'},
    {'title': 'Bahasa Inggris', 'sub': 'Ibu Maya Lestari • 12 materi'},
    {'title': 'Agama', 'sub': 'Bapak Arif Hidayat • 10 materi'},
    {'title': 'Sejarah', 'sub': 'Bapak Budi Santoso • 8 materi'},
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim().toLowerCase();
    final hasil = query.isEmpty
        ? _semuaMapel
        : _semuaMapel
            .where((m) => m['title'].toString().toLowerCase().contains(query))
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: ShapeDecoration(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 16, color: Color(0xFF20243C)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mata pelajaran',
                          style: TextStyle(
                              color: Color(0xFF20243C),
                              fontSize: 26,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800)),
                      Text('XI IPA 1 • Semester ganjil',
                          style: TextStyle(
                              color: Color(0xFF777D90),
                              fontSize: 11,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: ShapeDecoration(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(width: 1, color: Color(0xFF2660F6)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded,
                        size: 20, color: Color(0xFF2660F6)),
                    const SizedBox(width: 9),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 13,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500),
                        decoration: const InputDecoration(
                          hintText: 'Ketik nama mata pelajaran...',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    if (_controller.text.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _controller.clear()),
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: Color(0xFF777D90)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              if (hasil.isEmpty) ...[
                Center(
                  child: Column(
                    children: [
                      _buildSearchNotFoundIllustration(),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada hasil,\ncoba kata lain.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 25,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '“${_controller.text}” tidak ditemukan dalam mata pelajaran kelasmu. Periksa ejaan atau hapus pencarian.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFF777D90),
                            fontSize: 13,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: ShapeDecoration(
                      color: const Color(0xFFE9F0FE),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Tampilkan semua pelajaran',
                      style: TextStyle(
                          color: Color(0xFF2660F6),
                          fontSize: 15,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text('Mungkin yang kamu cari',
                    style: TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 18,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: ShapeDecoration(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        side: const BorderSide(
                            width: 1, color: Color(0xFFE7E9EF)),
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Column(
                    children: [
                      _SuggestionRow(
                          title: 'Agama', sub: 'Bapak Arif Hidayat • 10 materi'),
                      Divider(color: Color(0xFFE7E9EF), height: 24),
                      _SuggestionRow(
                          title: 'Matematika',
                          sub: 'Ibu Ratna Pratiwi • 2 tugas aktif'),
                    ],
                  ),
                ),
              ] else ...[
                ...hasil.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPelajaranRouter(
                                  namaPelajaran: m['title'].toString()),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: ShapeDecoration(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xFFE7E9EF)),
                                borderRadius: BorderRadius.circular(20)),
                          ),
                          child: _SuggestionRow(
                              title: m['title'].toString(),
                              sub: m['sub'].toString()),
                        ),
                      ),
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchNotFoundIllustration() {
    return SizedBox(
      width: 200,
      height: 170,
      child: Stack(
        children: [
          Positioned(
            left: 27,
            top: 10,
            child: Container(
              width: 146,
              height: 146,
              decoration: const ShapeDecoration(
                  color: Color(0xFFE9F0FE), shape: OvalBorder()),
            ),
          ),
          Positioned(
            left: 57,
            top: 40,
            child: Container(
              width: 86,
              height: 86,
              decoration: ShapeDecoration(
                color: const Color(0xFF2660F6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28)),
              ),
              child: const Icon(Icons.search_off_rounded,
                  color: Colors.white, size: 40),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  final String title;
  final String sub;

  const _SuggestionRow({required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: ShapeDecoration(
              color: const Color(0xFFE9F0FE),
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
              Text(sub,
                  style: const TextStyle(
                      color: Color(0xFF777D90),
                      fontSize: 11,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        const Icon(Icons.arrow_forward_ios_rounded,
            size: 16, color: Color(0xFF777D90)),
      ],
    );
  }
}