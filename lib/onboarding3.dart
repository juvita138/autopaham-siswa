import 'package:flutter/material.dart';

void main() {
  runApp(const FigmaToCodeApp());
}

class FigmaToCodeApp extends StatelessWidget {
  const FigmaToCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AUTO PAHAM',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        fontFamily: 'Nunito Sans',
      ),
      home: const OnboardingTumbuhBersamaScreen(),
    );
  }
}

class OnboardingTumbuhBersamaScreen extends StatelessWidget {
  const OnboardingTumbuhBersamaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top Bar: Logo & Tombol Lewati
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
                        child: const Icon(
                          Icons.school_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'AUTO PAHAM',
                        style: TextStyle(
                          color: Color(0xFF20243C),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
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

              // Kartu Ilustrasi Utama (Grafik & Progres)
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 360, minHeight: 350),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F0FE),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Lingkaran Hijau Muda Background
                    Container(
                      width: 240,
                      height: 240,
                      decoration: const BoxDecoration(
                        color: Color(0xFFBEEEDB),
                        shape: BoxShape.circle,
                      ),
                    ),

                    // Dot Dekorasi Kiri Atas
                    const Positioned(
                      left: 28,
                      top: 30,
                      child: CircleAvatar(
                        radius: 8,
                        backgroundColor: Color(0xFF2660F6),
                      ),
                    ),

                    // Kotak Ikon Trofi / Target Kanan Atas
                    Positioned(
                      right: 28,
                      top: 24,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2660F6),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),

                    // Kartu Diagram Batang (Chart Progres Belajar)
                    Transform.rotate(
                      angle: -0.07,
                      child: Container(
                        width: 244,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2660F6).withValues(alpha: 0.15),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Langkah kecil, hasil besar',
                              style: TextStyle(
                                color: Color(0xFF20243C),
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 22),
                            // Diagram Batang (Bar Chart)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _buildBarChartColumn(height: 48, color: const Color(0xFFBEEEDB)),
                                _buildBarChartColumn(height: 72, color: const Color(0xFFBEEEDB)),
                                _buildBarChartColumn(height: 98, color: const Color(0xFFBEEEDB)),
                                _buildBarChartColumn(height: 120, color: const Color(0xFF2660F6)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Garis Dasar Chart
                            Container(
                              width: double.infinity,
                              height: 5,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7E9EF),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Badge "Hebat! Terus berkembang."
                    Positioned(
                      bottom: 24,
                      left: 24,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2660F6),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2660F6).withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome_rounded, color: Colors.amberAccent, size: 16),
                            SizedBox(width: 8),
                            Text(
                              'Hebat! Terus berkembang.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Ornamen Kotak Miring Kanan Bawah
                    Positioned(
                      right: 24,
                      bottom: 24,
                      child: Transform.rotate(
                        angle: 0.28,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2660F6),
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Indikator Halaman (Dots - Aktif di Slide ke-3)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7E9EF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7E9EF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 28,
                    height: 7,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2660F6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Teks Judul
              const Text(
                'Lihat progresmu.\nRayakan usahamu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF20243C),
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),

              // Subtitle / Deskripsi
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: const Text(
                  'Pantau kehadiran dan nilai, kenali pencapaianmu, lalu ambil langkah berikutnya dengan percaya diri.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF777D90),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Tombol Mulai Sekarang
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2660F6),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Mulai sekarang',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pembantu untuk diagram batang
  static Widget _buildBarChartColumn({required double height, required Color color}) {
    return Container(
      width: 32,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}