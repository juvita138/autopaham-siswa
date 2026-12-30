import 'package:flutter/material.dart';
import 'login.dart';

// -------------------------------------------------------------
// 1. TAHAP 1: INPUT NO HP
// -------------------------------------------------------------
class LupaKataSandi extends StatelessWidget {
  const LupaKataSandi({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 18, 32, 47),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 402,
            constraints: const BoxConstraints(minHeight: 874),
            decoration: ShapeDecoration(
              color: const Color(0xFFF8FAFC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, 'Pulihkan akun'),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: _buildIllustrationIcon(Icons.lock_reset_rounded)),
                      const SizedBox(height: 20),
                      const Text(
                        'KAMI SIAP MEMBANTU',
                        style: TextStyle(color: Color(0xFF2660F6), fontSize: 11, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Lupa kata sandi?',
                        style: TextStyle(color: Color(0xFF20243C), fontSize: 30, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Masukkan Nomor Handphone yang terdaftar. Kami akan mengirim kode untuk memulihkan akunmu.',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Nomor Handphone siswa',
                        style: TextStyle(color: Color(0xFF20243C), fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 7),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '0851 1234 2434',
                              style: TextStyle(color: Color(0xFF20243C), fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500),
                            ),
                            Icon(Icons.phone_android_rounded, size: 19, color: Color(0xFF777D90)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Gunakan nomor handphone yang terhubung dengan NIS-mu.',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 24),

                      // Tombol Kirim Kode
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const VerifikasiSmsScreen()),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: ShapeDecoration(
                            color: const Color(0xFF2660F6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Kirim kode verifikasi',
                                style: TextStyle(color: Colors.white, fontSize: 15, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildSecurityBox('Pemulihan yang aman', 'Kode hanya berlaku selama 5 menit. Jangan bagikan kepada siapa pun.'),
                      const SizedBox(height: 24),
                      Center(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Kembali ke halaman masuk',
                            style: TextStyle(color: Color(0xFF2660F6), fontSize: 13, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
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

// -------------------------------------------------------------
// 2. TAHAP 2: VERIFIKASI SMS OTP (6 DIGIT)
// -------------------------------------------------------------
class VerifikasiSmsScreen extends StatelessWidget {
  const VerifikasiSmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 18, 32, 47),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 402,
            constraints: const BoxConstraints(minHeight: 874),
            decoration: ShapeDecoration(
              color: const Color(0xFFF8FAFC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, 'Verifikasi SMS'),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: _buildIllustrationIcon(Icons.mark_email_read_rounded)),
                      const SizedBox(height: 20),
                      const Text(
                        'SATU LANGKAH LAGI',
                        style: TextStyle(color: Color(0xFF2660F6), fontSize: 11, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Cek kotak masukmu',
                        style: TextStyle(color: Color(0xFF20243C), fontSize: 30, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Masukkan 6 digit kode yang kami kirim ke pesan Nomor Telephone Anda',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Kode verifikasi',
                        style: TextStyle(color: Color(0xFF20243C), fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),

                      // 6 Kotak Kode Verifikasi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(6, (i) {
                          final isLast = i == 5;
                          return Container(
                            width: 50,
                            height: 58,
                            alignment: Alignment.center,
                            decoration: ShapeDecoration(
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                  width: isLast ? 2 : 1,
                                  color: isLast ? const Color(0xFF2660F6) : const Color(0xFFE7E9EF),
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              isLast ? '•' : '${i + 1}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF20243C)),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 20),

                      // Status Alert Hijau
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: ShapeDecoration(
                          color: const Color(0xFFEAF8F1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Color(0xFF247C60), size: 18),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Kode telah dikirim', style: TextStyle(color: Color(0xFF247C60), fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
                                  Text('Kode berlaku sampai pukul 09.46.', style: TextStyle(color: Color(0xFF247C60), fontSize: 11, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const BuatKataSandiBaruScreen()),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: ShapeDecoration(
                            color: const Color(0xFF2660F6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Verifikasi kode',
                            style: TextStyle(color: Colors.white, fontSize: 15, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          'Belum menerima kode? Kirim ulang dalam 00:42',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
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

// -------------------------------------------------------------
// 3. TAHAP 3: BUAT KATA SANDI BARU
// -------------------------------------------------------------
class BuatKataSandiBaruScreen extends StatelessWidget {
  const BuatKataSandiBaruScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 18, 32, 47),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 402,
            constraints: const BoxConstraints(minHeight: 874),
            decoration: ShapeDecoration(
              color: const Color(0xFFF8FAFC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, 'Kata sandi baru'),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: ShapeDecoration(
                              color: const Color(0xFF2660F6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.23)),
                            ),
                            child: const Icon(Icons.school_rounded, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'AUTO PAHAM',
                            style: TextStyle(color: Color(0xFF20243C), fontSize: 24, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'NOMOR HANDPHONE BERHASIL DIVERIFIKASI',
                        style: TextStyle(color: Color(0xFF2660F6), fontSize: 11, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Awal baru,\nlebih aman.',
                        style: TextStyle(color: Color(0xFF20243C), fontSize: 30, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800, height: 1.25),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Buat kata sandi baru yang berbeda dari kata sandi sebelumnya.',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),

                      const Text('Kata sandi baru', style: TextStyle(color: Color(0xFF20243C), fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
                      const SizedBox(height: 7),
                      _mockPasswordField('••••••••••••'),
                      const SizedBox(height: 10),

                      // Indikator 4 Garis Hijau
                      Row(
                        children: List.generate(4, (i) {
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              height: 4,
                              decoration: ShapeDecoration(
                                color: const Color(0xFF247C60),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 6),
                      const Text('Kata sandi kuat', style: TextStyle(color: Color(0xFF247C60), fontSize: 11, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
                      const SizedBox(height: 18),

                      const Text('Konfirmasi kata sandi baru', style: TextStyle(color: Color(0xFF20243C), fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
                      const SizedBox(height: 7),
                      _mockPasswordField('••••••••••••'),
                      const SizedBox(height: 14),

                      _checkRequirement('Minimal 8 karakter'),
                      const SizedBox(height: 8),
                      _checkRequirement('Mengandung huruf dan angka'),
                      const SizedBox(height: 8),
                      _checkRequirement('Konfirmasi kata sandi cocok'),
                      const SizedBox(height: 24),

                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const KataSandiBerhasilDiubahScreen()),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: ShapeDecoration(
                            color: const Color(0xFF2660F6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Simpan kata sandi baru',
                            style: TextStyle(color: Colors.white, fontSize: 15, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mockPasswordField(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)), borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: const TextStyle(color: Color(0xFF20243C), fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500)),
          const Icon(Icons.visibility_off_outlined, size: 19, color: Color(0xFF777D90)),
        ],
      ),
    );
  }

  Widget _checkRequirement(String title) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF247C60)),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(color: Color(0xFF247C60), fontSize: 12, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500)),
      ],
    );
  }
}

// -------------------------------------------------------------
// 4. TAHAP 4: KATA SANDI BERHASIL DIUBAH
// -------------------------------------------------------------
class KataSandiBerhasilDiubahScreen extends StatelessWidget {
  const KataSandiBerhasilDiubahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 18, 32, 47),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 402,
            constraints: const BoxConstraints(minHeight: 874),
            decoration: ShapeDecoration(
              color: const Color(0xFFF8FAFC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: ShapeDecoration(color: const Color(0xFF2660F6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9.45))),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Text('AUTO PAHAM', style: TextStyle(color: Color(0xFF20243C), fontSize: 19, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 60),
                _buildIllustrationIcon(Icons.task_alt_rounded),
                const SizedBox(height: 24),
                const Text(
                  'Kata sandi baru,\nakun siap kembali.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF20243C), fontSize: 30, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kata sandi berhasil diperbarui. Sekarang kamu bisa kembali melanjutkan perjalanan belajarmu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 28),
                _buildSecurityBox('Akunmu tetap aman', 'Semua sesi lama telah diakhiri untuk melindungi akunmu.'),
                const SizedBox(height: 36),

                // Tombol Kembali Masuk
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const LoginSiswa()),
                      (route) => false,
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF2660F6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Kembali masuk', style: TextStyle(color: Colors.white, fontSize: 15, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
                        SizedBox(width: 10),
                        Icon(Icons.login_rounded, color: Colors.white, size: 18),
                      ],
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

// Helper Widgets
Widget _buildHeader(BuildContext context, String title) {
  return Container(
    width: double.infinity,
    height: 68,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 38,
            height: 38,
            decoration: ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Color(0xFF20243C)),
          ),
        ),
        const SizedBox(width: 12),
        Text(title, style: const TextStyle(color: Color(0xFF20243C), fontSize: 19, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

Widget _buildIllustrationIcon(IconData icon) {
  return Container(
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
            decoration: const ShapeDecoration(color: Color(0xFFE9F0FE), shape: OvalBorder()),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
            child: Icon(icon, color: Colors.white, size: 40),
          ),
        ),
      ],
    ),
  );
}

Widget _buildSecurityBox(String title, String desc) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: ShapeDecoration(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(width: 1, color: Color(0xFFE7E9EF)),
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: ShapeDecoration(
            color: const Color(0xFFEAF8F1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          ),
          child: const Icon(Icons.shield_outlined, color: Color(0xFF247C60), size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Color(0xFF20243C), fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w800)),
              Text(desc, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    ),
  );
}