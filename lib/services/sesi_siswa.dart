/// Menyimpan data siswa yang sedang login agar bisa dipakai lintas layar
/// tanpa perlu meneruskan parameter berulang-ulang.
class SesiSiswa {
  static int? idSiswa;
  static String? nis;
  static String? nama;
  static String? kelas;
  static String? email;
  static String? noTelp;
  static String? tanggalLahir; // format yyyy-MM-dd
  static String? jenisKelamin;
  static String? alamat;

  static void simpan({
    required int idSiswa,
    required String nis,
    required String nama,
    required String kelas,
    String? email,
    String? noTelp,
    String? tanggalLahir,
    String? jenisKelamin,
    String? alamat,
  }) {
    SesiSiswa.idSiswa = idSiswa;
    SesiSiswa.nis = nis;
    SesiSiswa.nama = nama;
    SesiSiswa.kelas = kelas;
    SesiSiswa.email = email;
    SesiSiswa.noTelp = noTelp;
    SesiSiswa.tanggalLahir = tanggalLahir;
    SesiSiswa.jenisKelamin = jenisKelamin;
    SesiSiswa.alamat = alamat;
  }

  static void perbaruiProfil({
    required String nama,
    String? email,
    String? noTelp,
    String? tanggalLahir,
    String? jenisKelamin,
    String? alamat,
  }) {
    SesiSiswa.nama = nama;
    SesiSiswa.email = email;
    SesiSiswa.noTelp = noTelp;
    SesiSiswa.tanggalLahir = tanggalLahir;
    SesiSiswa.jenisKelamin = jenisKelamin;
    SesiSiswa.alamat = alamat;
  }

  static void bersihkan() {
    idSiswa = null;
    nis = null;
    nama = null;
    kelas = null;
    email = null;
    noTelp = null;
    tanggalLahir = null;
    jenisKelamin = null;
    alamat = null;
  }
}
