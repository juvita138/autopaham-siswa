import 'package:flutter/material.dart';

// Router untuk mengarahkan ke materi yang sesuai
class DetailPelajaranRouter extends StatelessWidget {
  final String namaPelajaran;

  const DetailPelajaranRouter({super.key, required this.namaPelajaran});

  @override
  Widget build(BuildContext context) {
    switch (namaPelajaran) {
      case 'Bahasa Indonesia':
        return const DetailMateriBahasaIndonesia();
      case 'Matematika':
        return const DetailMateriMatematika();
      case 'Bahasa Inggris':
        return const DetailMateriBahasaInggris();
      case 'Agama':
        return const DetailMateriAgama();
      case 'Sejarah':
      default:
        return const DetailMateriSejarah();
    }
  }
}

// ==============================================================
// 1. DETAIL MATERI TIAP PELAJARAN
// ==============================================================
class DetailMateriBahasaIndonesia extends StatelessWidget {
  const DetailMateriBahasaIndonesia({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildMateriScaffold(
      context: context,
      badge: 'Bahasa Indonesia • Bab 3',
      title: 'Teks Argumentasi',
      author: 'Bapak Dimas Saputra',
      date: '5 Oktober 2026',
      cardSubtitle: 'Bahasa Indonesia • BAB 3',
      cardTitle: 'Teks Argumentasi',
      relatedTaskTitle: 'Latihan Menulis Teks Argumentasi',
      learningDesc:
          'Memahami pengertian dan tujuan teks argumentasi, struktur teks argumentasi, ciri-ciri teks argumentasi, menentukan fakta dan opini, kaidah kebahasaan teks argumentasi, cara menyusun argumentasi yang logis, menulis teks argumentasi dengan baik.',
    );
  }
}

class DetailMateriMatematika extends StatelessWidget {
  const DetailMateriMatematika({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildMateriScaffold(
      context: context,
      badge: 'Matematika • Bab 3',
      title: 'Memahami fungsi kuadrat',
      author: 'Ibu Ratna Pratiwi',
      date: '5 Oktober 2026',
      cardSubtitle: 'Matematika • BAB 3',
      cardTitle: 'Fungsi kuadrat',
      relatedTaskTitle: 'Latihan fungsi kuadrat',
      learningDesc:
          'Kenali bentuk umum fungsi kuadrat, arah buka parabola, dan cara menentukan titik puncak. Gunakan contoh di halaman 4 untuk mencoba sendiri.',
    );
  }
}

class DetailMateriBahasaInggris extends StatelessWidget {
  const DetailMateriBahasaInggris({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildMateriScaffold(
      context: context,
      badge: 'Bahasa Inggris • Bab 3',
      title: 'Understanding Narrative Text',
      author: 'Ibu Maya Lestari',
      date: '5 Oktober 2026',
      cardSubtitle: 'Bahasa Inggris • BAB 3',
      cardTitle: 'Narrative Text',
      relatedTaskTitle: 'Latihan Reading and Narrative Text',
      learningDesc:
          'Kenali struktur umum teks naratif (generic structure), ciri-ciri kebahasaan (language features), serta penggunaan Simple Past Tense.',
    );
  }
}

class DetailMateriAgama extends StatelessWidget {
  const DetailMateriAgama({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildMateriScaffold(
      context: context,
      badge: 'Agama • Bab 3',
      title: 'Memahami Ajaran Islam',
      author: 'Bapak Arif Hidayat',
      date: '5 Oktober 2026',
      cardSubtitle: 'Agama • BAB 3',
      cardTitle: 'Rukun Islam',
      relatedTaskTitle: 'Latihan ajaran Islam',
      learningDesc:
          'Kamu akan mempelajari pengertian rukun islam, penjelasan tiap rukun, serta contoh penerapannya dalam kehidupan sehari-hari.',
    );
  }
}

class DetailMateriSejarah extends StatelessWidget {
  const DetailMateriSejarah({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildMateriScaffold(
      context: context,
      badge: 'Sejarah • Bab 3',
      title: 'Memahami Pergerakan Nasional',
      author: 'Bapak Budi Santoso',
      date: '5 Oktober 2026',
      cardSubtitle: 'Sejarah • BAB 3',
      cardTitle: 'Pergerakan Nasional',
      relatedTaskTitle: 'Latihan Pergerakan Nasional Indonesia',
      learningDesc:
          'Latar belakang lahirnya pergerakan nasional, perkembangan organisasi modern di Indonesia, serta dampaknya menuju kemerdekaan.',
    );
  }
}

// ==============================================================
// 2. TEMPLATE TAMPILAN MATERI
// ==============================================================
Widget _buildMateriScaffold({
  required BuildContext context,
  required String badge,
  required String title,
  required String author,
  required String date,
  required String cardSubtitle,
  required String cardTitle,
  required String relatedTaskTitle,
  required String learningDesc,
}) {
  return Scaffold(
    backgroundColor: const Color(0xFFF8FAFC),
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF20243C)),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Materi pelajaran',
        style: TextStyle(
          color: Color(0xFF20243C),
          fontSize: 18,
          fontFamily: 'Nunito Sans',
          fontWeight: FontWeight.w800,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.bookmark_border_rounded, color: Color(0xFF20243C)),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Materi disimpan ke bookmark')),
            );
          },
        ),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F0FE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Color(0xFF2660F6),
                    fontSize: 12,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PDF',
                  style: TextStyle(
                    color: Color(0xFF777D90),
                    fontSize: 11,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF20243C),
              fontSize: 26,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$author • $date',
            style: const TextStyle(
              color: Color(0xFF777D90),
              fontSize: 13,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF4FE),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Container(
              height: 240,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cardSubtitle,
                        style: const TextStyle(
                          color: Color(0xFF2660F6),
                          fontSize: 10,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cardTitle,
                        style: const TextStyle(
                          color: Color(0xFF20243C),
                          fontSize: 18,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Center(
                        child: CustomPaint(
                          size: const Size(120, 80),
                          painter: _CurvePainter(),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2660F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '1 / 8',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE7E9EF)),
            ),
            child: const Column(
              children: [
                _InfoItem(label: 'Jenis berkas', val: 'PDF • 8 halaman'),
                Divider(color: Color(0xFFE7E9EF), height: 20),
                _InfoItem(label: 'Ukuran', val: '2,4 MB'),
                Divider(color: Color(0xFFE7E9EF), height: 20),
                _InfoItem(label: 'Estimasi baca', val: '15 menit'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Yang akan kamu pelajari',
            style: TextStyle(
              color: Color(0xFF20243C),
              fontSize: 18,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            learningDesc,
            style: const TextStyle(
              color: Color(0xFF676D80),
              fontSize: 13,
              fontFamily: 'Nunito Sans',
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF8F1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Color(0xFF247C60),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tersambung dengan tugas',
                        style: TextStyle(
                          color: Color(0xFF247C60),
                          fontSize: 13,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Materi ini membantumu mengerjakan $relatedTaskTitle.',
                        style: const TextStyle(
                          color: Color(0xFF247C60),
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
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Materi berhasil ditandai selesai dibaca!'),
                    backgroundColor: Color(0xFF247C60),
                  ),
                );
              },
              icon: const Text(
                'Tandai selesai dibaca',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
              label: const Icon(Icons.check, size: 20),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2660F6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mengunduh berkas PDF...')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE9F0FE),
                foregroundColor: const Color(0xFF2660F6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Unduh materi • 2,4 MB',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String val;
  const _InfoItem({required this.label, required this.val});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF777D90),
            fontSize: 12,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          val,
          style: const TextStyle(
            color: Color(0xFF20243C),
            fontSize: 12,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = const Color(0xFFE0E2EC)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paintLine,
    );
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paintLine,
    );

    final paintCurve = Paint()
      ..color = const Color(0xFF2660F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    path.moveTo(size.width * 0.1, size.height * 0.1);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 1.1,
      size.width * 0.9,
      size.height * 0.1,
    );
    canvas.drawPath(path, paintCurve);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}