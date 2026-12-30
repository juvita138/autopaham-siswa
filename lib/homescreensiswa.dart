import 'package:flutter/material.dart';
import 'login.dart';

class HomeScreenSiswa extends StatefulWidget {
  const HomeScreenSiswa({super.key});

  @override
  State<HomeScreenSiswa> createState() => _HomeScreenSiswaState();
}

class _HomeScreenSiswaState extends State<HomeScreenSiswa> {
  final PageController _pageController = PageController();

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginSiswa()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        children: [
          _buildPage(
            title: 'Ruang belajarmu,\ndalam satu genggaman.',
            desc: 'Temukan pelajaran, materi, dan tugas sekolah dalam satu ruang yang dekat denganmu.',
            btnText: 'Lanjutkan',
            pageIndex: 0,
            onBtnTap: _nextPage,
            illustration: _buildBookIllustration(),
          ),
          _buildPage(
            title: 'Lebih teratur,\nlebih siap belajar.',
            desc: 'Ikuti jadwal, baca materi, dan kumpulkan tugas tepat waktu. Semua jadi lebih mudah.',
            btnText: 'Lanjut',
            btnIcon: Icons.arrow_forward_rounded,
            pageIndex: 1,
            onBtnTap: _nextPage,
            illustration: _buildScheduleIllustration(),
          ),
          _buildPage(
            title: 'Lihat progresmu.\nRayakan usahamu.',
            desc: 'Pantau kehadiran dan nilai, kenali pencapaianmu, lalu ambil langkah berikutnya dengan percaya diri.',
            btnText: 'Mulai sekarang',
            btnIcon: Icons.arrow_forward_rounded,
            pageIndex: 2,
            onBtnTap: _goToLogin,
            illustration: _buildChartIllustration(),
          ),
        ],
      ),
    );
  }

  Widget _buildPage({
    required String title,
    required String desc,
    required String btnText,
    IconData? btnIcon,
    required int pageIndex,
    required VoidCallback onBtnTap,
    required Widget illustration,
  }) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2660F6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'AUTO PAHAM',
                      style: TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _goToLogin,
                  child: const Text(
                    'Lewati',
                    style: TextStyle(
                      color: Color(0xFF2660F6),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            illustration,
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (idx) {
                final isCurrent = idx == pageIndex;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isCurrent ? 28 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isCurrent ? const Color(0xFF2660F6) : const Color(0xFFE7E9EF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF20243C),
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onBtnTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2660F6),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(btnText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    if (btnIcon != null) ...[
                      const SizedBox(width: 8),
                      Icon(btnIcon, size: 20),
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

  Widget _buildBookIllustration() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 360, minHeight: 320),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F0FE),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: const BoxDecoration(color: Color(0xFFBEEEDB), shape: BoxShape.circle),
          ),
          Transform.rotate(
            angle: -0.08,
            child: Container(
              width: 200,
              height: 125,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2660F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(child: _miniDocPage()),
                  const SizedBox(width: 8),
                  Expanded(child: _miniDocPage()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniDocPage() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(height: 6, decoration: BoxDecoration(color: const Color(0xFF2660F6), borderRadius: BorderRadius.circular(2))),
          Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFE7E9EF), borderRadius: BorderRadius.circular(2))),
          Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFE7E9EF), borderRadius: BorderRadius.circular(2))),
        ],
      ),
    );
  }

  Widget _buildScheduleIllustration() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 360, minHeight: 320),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F0FE),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: const BoxDecoration(color: Color(0xFFBEEEDB), shape: BoxShape.circle),
          ),
          Transform.rotate(
            angle: -0.07,
            child: Container(
              width: 230,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rencana belajarmu', style: TextStyle(color: Color(0xFF20243C), fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  _miniRow(Icons.calculate_rounded, 'Matematika'),
                  const SizedBox(height: 8),
                  _miniRow(Icons.menu_book_rounded, 'Bahasa Indonesia'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniRow(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: const Color(0xFFE9F0FE), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: const Color(0xFF2660F6), size: 16),
        ),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(color: Color(0xFF20243C), fontSize: 12, fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _buildChartIllustration() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 360, minHeight: 320),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F0FE),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: const BoxDecoration(color: Color(0xFFBEEEDB), shape: BoxShape.circle),
          ),
          Transform.rotate(
            angle: -0.07,
            child: Container(
              width: 230,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Langkah kecil, hasil besar', style: TextStyle(color: Color(0xFF20243C), fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _chartBar(36, const Color(0xFFBEEEDB)),
                      _chartBar(54, const Color(0xFFBEEEDB)),
                      _chartBar(76, const Color(0xFFBEEEDB)),
                      _chartBar(100, const Color(0xFF2660F6)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartBar(double h, Color c) => Container(width: 26, height: h, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)));
}