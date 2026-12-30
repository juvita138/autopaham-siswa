import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dashboard.dart';
import 'lupakatasandi.dart';
import 'services/auth_service_siswa.dart';
import 'services/sesi_siswa.dart';

class LoginSiswa extends StatefulWidget {
  const LoginSiswa({super.key});

  @override
  State<LoginSiswa> createState() => _LoginSiswaState();
}

class _LoginSiswaState extends State<LoginSiswa> {
  final TextEditingController _nisController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final AuthServiceSiswa _authService = AuthServiceSiswa();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  void _tampilkanPesan(String pesan, bool berhasil) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: berhasil ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _masuk() async {
    final nis = _nisController.text.trim();
    final password = _passwordController.text;

    if (nis.isEmpty || password.isEmpty) {
      _tampilkanPesan('Silakan lengkapi NIS dan Kata Sandi!', false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final siswa = await _authService.loginDenganNis(
        nis: nis,
        password: password,
      );

      if (!mounted) return;
      _tampilkanPesan('Login berhasil! Selamat datang, ${siswa['nama']}.', true);
      SesiSiswa.simpan(
        idSiswa: siswa['id_siswa'] is int
            ? siswa['id_siswa'] as int
            : int.tryParse('${siswa['id_siswa']}') ?? 0,
        nis: nis,
        nama: '${siswa['nama']}',
        kelas: '${siswa['kelas']}',
        email: siswa['email']?.toString(),
        noTelp: siswa['no_telp']?.toString(),
        tanggalLahir: siswa['tanggal_lahir']?.toString(),
        jenisKelamin: siswa['jenis_kelamin']?.toString(),
        alamat: siswa['alamat']?.toString(),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardSiswa()),
      );
    } on FirebaseAuthException catch (e) {
      String pesan = 'Login gagal. Periksa kembali NIS dan Kata Sandi.';
      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password') {
        pesan = 'NIS tidak terdaftar atau kata sandi salah.';
      }
      _tampilkanPesan(pesan, false);
    } catch (e) {
      final teksError = e.toString();
      if (teksError.contains('Server database')) {
        _tampilkanPesan(
          'Tidak dapat terhubung ke server database. Pastikan server Laravel berjalan.',
          false,
        );
      } else {
        _tampilkanPesan('Terjadi kesalahan: $e', false);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _masukGoogle() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final siswa = await _authService.loginDenganGoogle();

      if (!mounted) return;
      _tampilkanPesan('Login Google berhasil! Selamat datang, ${siswa['nama']}.', true);
      SesiSiswa.simpan(
        idSiswa: siswa['id_siswa'] is int
            ? siswa['id_siswa'] as int
            : int.tryParse('${siswa['id_siswa']}') ?? 0,
        nis: '${siswa['nis']}',
        nama: '${siswa['nama']}',
        kelas: '${siswa['kelas']}',
        email: siswa['email']?.toString(),
        noTelp: siswa['no_telp']?.toString(),
        tanggalLahir: siswa['tanggal_lahir']?.toString(),
        jenisKelamin: siswa['jenis_kelamin']?.toString(),
        alamat: siswa['alamat']?.toString(),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardSiswa()),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'cancelled') {
        _tampilkanPesan('Login Google dibatalkan.', false);
      } else if (e.code == 'user-not-found') {
        _tampilkanPesan(e.message ?? 'Email Google belum terdaftar sebagai akun siswa.', false);
      } else if (e.code == 'account-exists-with-different-credential') {
        _tampilkanPesan('Akun ini sudah terdaftar dengan metode lain.', false);
      } else {
        _tampilkanPesan('Login Google gagal: ${e.message ?? e.code}', false);
      }
    } on PlatformException catch (e) {
      if (e.code == 'sign_in_failed' || e.code == 'network_error') {
        _tampilkanPesan(
          'Login Google belum dikonfigurasi. Daftarkan SHA-1 aplikasi siswa di Firebase Console, aktifkan penyedia Google, lalu unduh ulang google-services.json.',
          false,
        );
      } else {
        _tampilkanPesan('Login Google gagal: ${e.message ?? e.code}', false);
      }
    } catch (e) {
      final teksError = e.toString();
      if (teksError.contains('Server database')) {
        _tampilkanPesan(
          'Tidak dapat terhubung ke server database. Pastikan server Laravel berjalan.',
          false,
        );
      } else {
        _tampilkanPesan('Login Google gagal: $e', false);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nisController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo & Brand Figma
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: ShapeDecoration(
                                color: const Color(0xFF2660F6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.23),
                                ),
                              ),
                              child: const Icon(Icons.school_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'AUTO PAHAM',
                              style: TextStyle(
                                color: Color(0xFF20243C),
                                fontSize: 24,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Kartu Sekolah
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: ShapeDecoration(
                            color: const Color(0xFFE9F0FE),
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(width: 1, color: Color(0xFFE9F0FE)),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.account_balance_rounded, color: Color(0xFF2660F6), size: 28),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SMA DIRGANTARA',
                                      style: TextStyle(
                                        color: Color(0xFF20243C),
                                        fontSize: 14,
                                        fontFamily: 'Nunito Sans',
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Tahun ajaran 2026/2027',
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

                        // Greeting
                        const Text(
                          'SELAMAT DATANG KEMBALI',
                          style: TextStyle(
                            color: Color(0xFF2660F6),
                            fontSize: 11,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Hai, siap belajar\nhari ini?',
                          style: TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 30,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Masuk dengan akun siswa dari sekolahmu.',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // NIS Field
                        const Text(
                          'NIS',
                          style: TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 12,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        TextFormField(
                          controller: _nisController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 14,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Masukkan NIS',
                            hintStyle: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            suffixIcon: const Icon(
                              Icons.badge_outlined,
                              size: 20,
                              color: Color(0xFF777D90),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFFE7E9EF), width: 1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFF2660F6), width: 1.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        const Text(
                          'Kata sandi',
                          style: TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 12,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(
                            color: Color(0xFF20243C),
                            fontSize: 14,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Masukkan kata sandi',
                            hintStyle: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: const Color(0xFF777D90),
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFFE7E9EF), width: 1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFF2660F6), width: 1.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Ingat Saya & Lupa Sandi
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _rememberMe = !_rememberMe;
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: ShapeDecoration(
                                      color: _rememberMe
                                          ? const Color(0xFF2660F6)
                                          : Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        side: BorderSide(
                                          color: _rememberMe
                                              ? const Color(0xFF2660F6)
                                              : const Color(0xFFCBD5E1),
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    child: _rememberMe
                                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Ingat saya',
                                    style: TextStyle(
                                      color: Color(0xFF20243C),
                                      fontSize: 12,
                                      fontFamily: 'Nunito Sans',
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const LupaKataSandi()),
                                );
                              },
                              child: const Text(
                                'Lupa kata sandi?',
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
                        const SizedBox(height: 20),

                        // Tombol Masuk
                        GestureDetector(
                          onTap: _isLoading ? null : _masuk,
                          child: Container(
                            width: double.infinity,
                            height: 52,
                            decoration: ShapeDecoration(
                              color: const Color(0xFF2660F6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_isLoading)
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                else ...[
                                  const Text(
                                    'Masuk',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontFamily: 'Nunito Sans',
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Tombol Masuk dengan Google
                        OutlinedButton.icon(
                          onPressed: _isLoading ? null : _masukGoogle,
                          icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                          label: const Text(
                            'Masuk dengan Google',
                            style: TextStyle(
                              color: Color(0xFF20243C),
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            side: const BorderSide(color: Color(0xFFE7E9EF), width: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.verified_user_outlined, size: 16, color: Color(0xFF64748B)),
                            SizedBox(width: 8),
                            Text(
                              'Akun sekolahmu aman bersama kami',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontFamily: 'Nunito Sans',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Footer Figma
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 12, left: 24, right: 24, bottom: 20),
                    child: const Column(
                      children: [
                        Text(
                          'Butuh bantuan? Hubungi admin sekolah',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                            fontFamily: 'Nunito Sans',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'RuangSiswa • SMA DIRGANTARA',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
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
        ),
      );
  }
}