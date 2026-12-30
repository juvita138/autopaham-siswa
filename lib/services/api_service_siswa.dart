import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiServiceSiswa {
  // Kandidat alamat server Laravel (MySQL autopaham):
  // 1. 10.0.2.2       -> Emulator Android Studio
  // 2. 192.168.100.10 -> HP fisik di Wi-Fi yang sama dengan laptop
  // 3. 127.0.0.1      -> HP fisik via USB dengan `adb reverse tcp:8000 tcp:8000`
  static const List<String> _kandidatBaseUrl = [
    'http://10.0.2.2:8000/api',
    'http://192.168.100.10:8000/api',
    'http://127.0.0.1:8000/api',
  ];

  static String? _baseUrlTerpilih;

  static Future<String> _baseUrl() async {
    if (_baseUrlTerpilih != null) return _baseUrlTerpilih!;
    for (final kandidat in _kandidatBaseUrl) {
      try {
        final res = await http
            .get(Uri.parse('$kandidat/kelas'))
            .timeout(const Duration(seconds: 2));
        if (res.statusCode == 200) {
          _baseUrlTerpilih = kandidat;
          return kandidat;
        }
      } catch (_) {
        // coba kandidat berikutnya
      }
    }
    throw Exception(
      'Server database tidak dapat dihubungi. Pastikan server Laravel berjalan.',
    );
  }

  // 1. Cari data siswa berdasarkan NIS (untuk login/pemulihan Firebase Auth)
  static Future<Map<String, dynamic>?> getSiswaByNis(String nis) async {
    final base = await _baseUrl();
    final response = await http.get(
      Uri.parse('$base/siswa/email-by-nis?nis=${Uri.encodeQueryComponent(nis)}'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == 'ok') {
        return Map<String, dynamic>.from(json['data']);
      }
    }
    return null;
  }

  // 1a. Cari data siswa berdasarkan email (untuk login Google)
  static Future<Map<String, dynamic>?> getSiswaByEmail(String email) async {
    final base = await _baseUrl();
    final response = await http.get(
      Uri.parse('$base/siswa/by-email?email=${Uri.encodeQueryComponent(email)}'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == 'ok' && json['data'] is Map) {
        return Map<String, dynamic>.from(json['data']);
      }
    }
    return null;
  }

  // 2. Ambil daftar tugas berdasarkan kelas
  static Future<List<dynamic>> ambilTugas(String kelas) async {
    final base = await _baseUrl();
    final response = await http.get(
      Uri.parse('$base/tugas?kelas=${Uri.encodeQueryComponent(kelas)}'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['data'] ?? [];
    }
    throw Exception('Gagal mengambil data tugas');
  }

  // 3. Ambil daftar nilai berdasarkan siswa
  static Future<List<dynamic>> ambilNilai(int idSiswa) async {
    final base = await _baseUrl();
    final response = await http.get(
      Uri.parse('$base/nilai?id_siswa=$idSiswa'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['data'] ?? [];
    }
    throw Exception('Gagal mengambil data nilai');
  }

  // 5. Simpan perubahan profil siswa ke MySQL lewat Laravel
  static Future<Map<String, dynamic>?> updateSiswa({
    required int idSiswa,
    required String nama,
    String? email,
    String? noTelp,
    String? tanggalLahir,
    String? jenisKelamin,
    String? alamat,
  }) async {
    final base = await _baseUrl();
    String? bersih(String? v) {
      final teks = (v ?? '').trim();
      return teks.isEmpty ? null : teks;
    }

    final response = await http.put(
      Uri.parse('$base/siswa/$idSiswa'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama.trim(),
        'email': bersih(email),
        'no_telp': bersih(noTelp),
        'tanggal_lahir': bersih(tanggalLahir),
        'jenis_kelamin': bersih(jenisKelamin),
        'alamat': bersih(alamat),
      }),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == 'ok' && json['data'] is Map) {
        return Map<String, dynamic>.from(json['data']);
      }
    }
    throw Exception('Gagal menyimpan profil siswa');
  }

  // 4. Ambil daftar absensi berdasarkan siswa
  static Future<List<dynamic>> ambilAbsensi(int idSiswa) async {
    final base = await _baseUrl();
    final response = await http.get(
      Uri.parse('$base/absensi?id_siswa=$idSiswa'),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['data'] ?? [];
    }
    throw Exception('Gagal mengambil data absensi');
  }
}
