import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'login.dart';
import 'profil.dart';
import 'services/auth_service_siswa.dart';
import 'services/sesi_siswa.dart';

class PreferensiSiswa {
  static bool notifikasiAkademik = true;
  static bool pengingatTugas = true;
  static bool ringkasanEmail = false;
}

// -------------------------------------------------------------
// TAB AKUN: PENGATURAN
// -------------------------------------------------------------
class PengaturanSiswaTab extends StatefulWidget {
  const PengaturanSiswaTab({super.key});

  @override
  State<PengaturanSiswaTab> createState() => _PengaturanSiswaTabState();
}

class _PengaturanSiswaTabState extends State<PengaturanSiswaTab> {
  String _inisial(String nama) {
    final bersih = nama.trim();
    if (bersih.isEmpty) return 'S';
    final bagian = bersih.split(RegExp(r'\s+'));
    if (bagian.length == 1) return bagian.first[0].toUpperCase();
    return (bagian[0][0] + bagian[1][0]).toUpperCase();
  }

  Future<void> _bukaEditProfil() async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const EditProfilSiswa()),
    );
    if (berubah == true && mounted) {
      setState(() {});
      await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => const ProfilSiswaScreen(baruDiperbarui: true)),
      );
      if (mounted) setState(() {});
    }
  }

  void _bukaTertunda(Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => halaman));
  }

  void _pilihBahasa() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bahasa aplikasi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Nunito Sans',
                  color: Color(0xFF20243C),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.language_rounded,
                    color: Color(0xFF2660F6)),
                title: const Text(
                  'Bahasa Indonesia',
                  style: TextStyle(
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF20243C),
                  ),
                ),
                trailing: const Icon(Icons.check_rounded, color: Color(0xFF2660F6)),
                onTap: () => Navigator.pop(sheetContext),
              ),
              const Text(
                'Saat ini hanya tersedia Bahasa Indonesia.',
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'Nunito Sans',
                  color: Color(0xFF777D90),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _konfirmasiKeluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Keluar dari akun?',
            style: TextStyle(
              fontSize: 17,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
              color: Color(0xFF20243C),
            ),
          ),
          content: const Text(
            'Kamu perlu login kembali untuk membuka data akademik.',
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'Nunito Sans',
              color: Color(0xFF777D90),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Color(0xFF777D90),
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBE4D59),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Keluar',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
    if (ya != true || !mounted) return;
    final navigator = Navigator.of(context);
    await AuthServiceSiswa().logout();
    SesiSiswa.bersihkan();
    if (!mounted) return;
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginSiswa()),
      (r) => false,
    );
  }

  Widget _judulBagian(String teks) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Text(
        teks,
        style: const TextStyle(
          color: Color(0xFF20243C),
          fontSize: 15,
          fontFamily: 'Nunito Sans',
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _kartu(List<Widget> anak) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7E9EF)),
      ),
      child: Column(children: anak),
    );
  }

  Widget _pemisah({double kiri = 66}) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: kiri,
      color: const Color(0xFFF1F3F7),
    );
  }

  Widget _barisMenu({
    required IconData ikon,
    required String judul,
    required String subjudul,
    required VoidCallback onTap,
    bool garisBawah = true,
    Color warnaIkon = const Color(0xFF2660F6),
    Color latarIkon = const Color(0xFFE9F0FE),
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: latarIkon,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(ikon, color: warnaIkon, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        judul,
                        style: const TextStyle(
                          color: Color(0xFF20243C),
                          fontSize: 13.5,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subjudul,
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
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF777D90), size: 20),
              ],
            ),
          ),
        ),
        if (garisBawah) _pemisah(),
      ],
    );
  }

  Widget _barisToggle({
    required String judul,
    required String subjudul,
    required bool nilai,
    required ValueChanged<bool> onChanged,
    bool garisBawah = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 13.5,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subjudul,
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
              Switch(
                value: nilai,
                onChanged: onChanged,
                activeThumbColor: Colors.white,
                activeTrackColor: const Color(0xFF2660F6),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFD8DCE6),
                trackOutlineColor: const WidgetStatePropertyAll(
                    Colors.transparent),
              ),
            ],
          ),
        ),
        if (garisBawah) const Divider(height: 1, indent: 16, color: Color(0xFFF1F3F7)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String nama = SesiSiswa.nama ?? 'Siswa';
    final String nis = SesiSiswa.nis ?? '-';
    final String kelas = SesiSiswa.kelas ?? '-';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengaturan',
            style: TextStyle(
              color: Color(0xFF20243C),
              fontSize: 24,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),

          // Kartu profil
          InkWell(
            onTap: _bukaEditProfil,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0FE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: const ShapeDecoration(
                          color: Color(0xFFBEEEDB),
                          shape: OvalBorder(),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _inisial(nama),
                          style: const TextStyle(
                            color: Color(0xFF247C60),
                            fontSize: 18,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                color: Color(0xFF20243C),
                                fontSize: 19,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$kelas • NIS $nis',
                              style: const TextStyle(
                                color: Color(0xFF5B6178),
                                fontSize: 11.5,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'SMA DIRGANTARA',
                              style: TextStyle(
                                color: Color(0xFF777D90),
                                fontSize: 10,
                                letterSpacing: 0.8,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: Color(0xFFD9DDF8)),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Text(
                        'Edit profil siswa',
                        style: TextStyle(
                          color: Color(0xFF3D4FD6),
                          fontSize: 12.5,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Spacer(),
                      Icon(Icons.arrow_forward_rounded,
                          color: Color(0xFF3D4FD6), size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Akun & keamanan
          _judulBagian('Akun & keamanan'),
          _kartu([
            _barisMenu(
              ikon: Icons.lock_outline_rounded,
              judul: 'Ubah kata sandi',
              subjudul: 'Jaga keamanan akunmu',
              onTap: () => _bukaTertunda(const UbahKataSandiSiswaScreen()),
            ),
            _barisMenu(
              ikon: Icons.smartphone_rounded,
              judul: 'Perangkat aktif',
              subjudul: '1 perangkat • Perangkat ini',
              onTap: () => _bukaTertunda(const PerangkatAktifScreen()),
              garisBawah: false,
            ),
          ]),
          const SizedBox(height: 22),

          // Preferensi
          _judulBagian('Preferensi'),
          _kartu([
            _barisToggle(
              judul: 'Notifikasi akademik',
              subjudul: 'Nilai, tugas, dan perubahan nilai',
              nilai: PreferensiSiswa.notifikasiAkademik,
              onChanged: (v) =>
                  setState(() => PreferensiSiswa.notifikasiAkademik = v),
            ),
            _barisToggle(
              judul: 'Pengingat tugas',
              subjudul: 'Sebelum batas waktu pengumpulan',
              nilai: PreferensiSiswa.pengingatTugas,
              onChanged: (v) =>
                  setState(() => PreferensiSiswa.pengingatTugas = v),
            ),
            _barisToggle(
              judul: 'Ringkasan lewat email',
              subjudul: 'Laporan belajar setiap minggu',
              nilai: PreferensiSiswa.ringkasanEmail,
              onChanged: (v) =>
                  setState(() => PreferensiSiswa.ringkasanEmail = v),
            ),
            InkWell(
              onTap: _pilihBahasa,
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    Text(
                      'Bahasa aplikasi',
                      style: TextStyle(
                        color: Color(0xFF20243C),
                        fontSize: 13.5,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Spacer(),
                    Text(
                      'Bahasa Indonesia',
                      style: TextStyle(
                        color: Color(0xFF777D90),
                        fontSize: 12,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ]),
          const SizedBox(height: 22),

          // Bantuan & informasi
          _judulBagian('Bantuan & informasi'),
          _kartu([
            _barisMenu(
              ikon: Icons.help_outline_rounded,
              judul: 'Pusat bantuan',
              subjudul: 'Panduan dan dukungan teknis',
              onTap: () => _bukaTertunda(const PusatBantuanScreen()),
              warnaIkon: const Color(0xFF1E9E6A),
              latarIkon: const Color(0xFFE6F6EE),
            ),
            _barisMenu(
              ikon: Icons.verified_user_outlined,
              judul: 'Privasi & ketentuan',
              subjudul: 'Pelajari bagaimana data dijaga',
              onTap: () => _bukaTertunda(const PrivasiKetentuanScreen()),
              garisBawah: false,
              warnaIkon: const Color(0xFF1E9E6A),
              latarIkon: const Color(0xFFE6F6EE),
            ),
          ]),
          const SizedBox(height: 22),

          // Keluar dari akun
          InkWell(
            onTap: _konfirmasiKeluar,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: ShapeDecoration(
                color: const Color(0xFFFCEEF0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded,
                      color: Color(0xFFBE4D59), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Keluar dari akun',
                    style: TextStyle(
                      color: Color(0xFFBE4D59),
                      fontSize: 14,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'AUTO PAHAM versi 1.0.0 • Dibuat untuk lingkungan sekolah',
              style: TextStyle(
                color: Color(0xFF9AA0B4),
                fontSize: 10,
                fontFamily: 'Nunito Sans',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// HALAMAN PENDUKUNG PENGATURAN
// -------------------------------------------------------------
class _HeaderHalaman extends StatelessWidget {
  final String judul;
  const _HeaderHalaman(this.judul);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(8),
          child: const Padding(
            padding: EdgeInsets.only(right: 10),
            child: Icon(Icons.arrow_back_rounded,
                color: Color(0xFF20243C), size: 22),
          ),
        ),
        Text(
          judul,
          style: const TextStyle(
            color: Color(0xFF20243C),
            fontSize: 20,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class UbahKataSandiSiswaScreen extends StatefulWidget {
  const UbahKataSandiSiswaScreen({super.key});

  @override
  State<UbahKataSandiSiswaScreen> createState() =>
      _UbahKataSandiSiswaScreenState();
}

class _UbahKataSandiSiswaScreenState extends State<UbahKataSandiSiswaScreen> {
  final TextEditingController _sandiSaatIniController = TextEditingController();
  final TextEditingController _sandiBaruController = TextEditingController();
  final TextEditingController _konfirmasiSandiController =
      TextEditingController();

  bool _obscureSandiSaatIni = true;
  bool _obscureSandiBaru = true;
  bool _obscureKonfirmasi = true;
  bool _menyimpan = false;

  @override
  void dispose() {
    _sandiSaatIniController.dispose();
    _sandiBaruController.dispose();
    _konfirmasiSandiController.dispose();
    super.dispose();
  }

  Future<void> _ubahSandi() async {
    final sandiSaatIni = _sandiSaatIniController.text;
    final sandiBaru = _sandiBaruController.text;
    final konfirmasi = _konfirmasiSandiController.text;

    void gagal(String pesan) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesan), backgroundColor: Colors.red),
      );
    }

    if (sandiSaatIni.isEmpty || sandiBaru.isEmpty || konfirmasi.isEmpty) {
      gagal('Lengkapi semua kolom kata sandi.');
      return;
    }
    final punyaHurufBesar = RegExp(r'[A-Z]').hasMatch(sandiBaru);
    final punyaHurufKecil = RegExp(r'[a-z]').hasMatch(sandiBaru);
    final punyaAngka = RegExp(r'[0-9]').hasMatch(sandiBaru);
    if (sandiBaru.length < 8 ||
        !punyaHurufBesar ||
        !punyaHurufKecil ||
        !punyaAngka) {
      gagal(
          'Kata sandi baru minimal 8 karakter dengan huruf besar, huruf kecil, dan angka.');
      return;
    }
    if (sandiBaru == sandiSaatIni) {
      gagal('Kata sandi baru harus berbeda dari kata sandi sebelumnya.');
      return;
    }
    if (sandiBaru != konfirmasi) {
      gagal('Konfirmasi kata sandi tidak cocok.');
      return;
    }

    setState(() => _menyimpan = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        gagal('Sesi login tidak ditemukan. Silakan login ulang.');
        return;
      }
      final kredensial = EmailAuthProvider.credential(
        email: user.email!,
        password: sandiSaatIni,
      );
      await user.reauthenticateWithCredential(kredensial);
      await user.updatePassword(sandiBaru);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi berhasil diubah'),
          backgroundColor: Color(0xFF2660F6),
        ),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String pesan = 'Gagal mengubah kata sandi: ${e.message ?? e.code}';
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        pesan = 'Kata sandi saat ini salah.';
      } else if (e.code == 'weak-password') {
        pesan = 'Kata sandi baru terlalu lemah.';
      } else if (e.code == 'requires-recent-login') {
        pesan = 'Silakan login ulang sebelum mengubah kata sandi.';
      }
      gagal(pesan);
    } catch (e) {
      if (!mounted) return;
      gagal('Gagal mengubah kata sandi: $e');
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Widget _buildRuleItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              size: 16, color: Color(0xFF2660F6)),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF777D90),
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool isObscure,
    required VoidCallback onToggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontFamily: 'Nunito Sans',
            fontWeight: FontWeight.w700,
            color: Color(0xFF20243C),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE7E9EF)),
          ),
          child: TextField(
            controller: controller,
            obscureText: isObscure,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: InputBorder.none,
              prefixIcon: IconButton(
                icon: Icon(
                  isObscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF9AA0B4),
                  size: 20,
                ),
                onPressed: onToggleVisibility,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeaderHalaman('Ubah Kata Sandi'),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 26),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Icon(Icons.lock_outline_rounded,
                      size: 54, color: Color(0xFF2660F6)),
                ),
              ),
              const SizedBox(height: 18),
              const Center(
                child: Text(
                  'Buat kata sandi yang kuat untuk menjaga keamanan\nakun Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF777D90),
                    fontFamily: 'Nunito Sans',
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _buildPasswordField(
                label: 'Masukkan sandi saat ini',
                controller: _sandiSaatIniController,
                isObscure: _obscureSandiSaatIni,
                onToggleVisibility: () => setState(
                    () => _obscureSandiSaatIni = !_obscureSandiSaatIni),
              ),
              const SizedBox(height: 14),
              _buildPasswordField(
                label: 'Kata sandi baru',
                controller: _sandiBaruController,
                isObscure: _obscureSandiBaru,
                onToggleVisibility: () =>
                    setState(() => _obscureSandiBaru = !_obscureSandiBaru),
              ),
              const SizedBox(height: 14),
              _buildPasswordField(
                label: 'Konfirmasi kata sandi baru',
                controller: _konfirmasiSandiController,
                isObscure: _obscureKonfirmasi,
                onToggleVisibility: () =>
                    setState(() => _obscureKonfirmasi = !_obscureKonfirmasi),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FE),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kata sandi harus memenuhi:',
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF20243C),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildRuleItem('Minimal 8 karakter'),
                    _buildRuleItem('Huruf besar, huruf kecil, dan angka'),
                    _buildRuleItem('Berbeda dari kata sandi sebelumnya'),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _menyimpan ? null : _ubahSandi,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2660F6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _menyimpan
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Simpan perubahan',
                          style: TextStyle(
                            fontSize: 14,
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
      ),
    );
  }
}

class PerangkatAktifScreen extends StatelessWidget {
  const PerangkatAktifScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeaderHalaman('Perangkat aktif'),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE7E9EF)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F0FE),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.smartphone_rounded,
                          color: Color(0xFF2660F6), size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Perangkat ini',
                            style: TextStyle(
                              color: Color(0xFF20243C),
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Sedang aktif • 1 perangkat',
                            style: TextStyle(
                              color: Color(0xFF777D90),
                              fontSize: 11.5,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F6EE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Aktif',
                        style: TextStyle(
                          color: Color(0xFF1E7A55),
                          fontSize: 11,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Akun siswa hanya digunakan di perangkat ini. Jika kamu merasa akunmu dibuka di perangkat lain, segera ubah kata sandi melalui menu Pengaturan.',
                style: TextStyle(
                  color: Color(0xFF777D90),
                  fontSize: 11.5,
                  fontFamily: 'Nunito Sans',
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PusatBantuanScreen extends StatelessWidget {
  const PusatBantuanScreen({super.key});

  Widget _item(String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              color: Color(0xFF20243C),
              fontSize: 13.5,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isi,
            style: const TextStyle(
              color: Color(0xFF777D90),
              fontSize: 12,
              fontFamily: 'Nunito Sans',
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeaderHalaman('Pusat bantuan'),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE7E9EF)),
                ),
                child: Column(
                  children: [
                    _item('Akun & login',
                        'Jika NIS atau akunmu bermasalah, hubungi wali kelas atau admin sekolah untuk bantuan.'),
                    const Divider(height: 1, color: Color(0xFFF1F3F7)),
                    _item('Nilai & kehadiran',
                        'Data nilai dan kehadiran diinput oleh guru. Jika ada yang keliru, sampaikan ke guru mata pelajaran atau wali kelas.'),
                    const Divider(height: 1, color: Color(0xFFF1F3F7)),
                    _item('Tugas',
                        'Tugas aktif tampil di Beranda sesuai batas waktu pengumpulan dari guru.'),
                    const Divider(height: 1, color: Color(0xFFF1F3F7)),
                    _item('Notifikasi',
                        'Pastikan izin notifikasi perangkat aktif agar pengumuman dan pengingat tugas masuk.'),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FE),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.support_agent_rounded,
                        color: Color(0xFF2660F6), size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Hubungi wali kelas atau admin SMA Dirgantara pada jam sekolah untuk bantuan lebih lanjut.',
                        style: TextStyle(
                          color: Color(0xFF5B6178),
                          fontSize: 12,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w500,
                          height: 1.4,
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
    );
  }
}

class PrivasiKetentuanScreen extends StatelessWidget {
  const PrivasiKetentuanScreen({super.key});

  Widget _item(IconData ikon, String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F6EE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon, color: const Color(0xFF1E9E6A), size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    color: Color(0xFF20243C),
                    fontSize: 13.5,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isi,
                  style: const TextStyle(
                    color: Color(0xFF777D90),
                    fontSize: 12,
                    fontFamily: 'Nunito Sans',
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HeaderHalaman('Privasi & ketentuan'),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE7E9EF)),
                ),
                child: Column(
                  children: [
                    _item(
                      Icons.folder_shared_outlined,
                      'Data yang disimpan',
                      'Nama, NIS, kelas, kontak, nilai, tugas, dan kehadiran disimpan di sistem sekolah untuk keperluan akademik.',
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F3F7)),
                    _item(
                      Icons.school_outlined,
                      'Penggunaan data',
                      'Data hanya digunakan oleh guru dan admin SMA Dirgantara untuk kegiatan belajar mengajar.',
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F3F7)),
                    _item(
                      Icons.lock_outline_rounded,
                      'Keamanan akun',
                      'Jaga kerahasiaan kata sandi dan ubah secara berkala melalui menu Pengaturan.',
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F3F7)),
                    _item(
                      Icons.support_agent_rounded,
                      'Pertanyaan',
                      'Pertanyaan tentang data dan privasi dapat disampaikan kepada admin sekolah.',
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
