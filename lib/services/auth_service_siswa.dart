import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'api_service_siswa.dart';

const String _serverClientId =
    String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

/// Service autentikasi Firebase untuk siswa.
///
/// Mendukung dua metode (sesuai permintaan "registrasi by email atau google"):
///  1. Email/Kata sandi — NIS converted to `<nis>@autopaham.com`.
///  2. Google Sign-In — email Google dicocokkan ke kolom email siswa di MySQL.
class AuthServiceSiswa {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
    serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
  );

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Login dengan NIP/NIS + kata sandi via Firebase Email/Password Auth.
  /// NIS dipakai sebagai identitas; email Firebase dibentuk otomatis.
  /// Mengembalikan data siswa dari MySQL bila berhasil.
  Future<Map<String, dynamic>> loginDenganNis({
    required String nis,
    required String password,
  }) async {
    // 1. Validasi NIS terhadap database MySQL lewat Laravel.
    final siswa = await ApiServiceSiswa.getSiswaByNis(nis);
    if (siswa == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'NIS tidak terdaftar di database sekolah.',
      );
    }

    // 2. Masuk ke Firebase dengan email hasil konversi NIS.
    final emailFirebase = '$nis@autopaham.com';
    try {
      await _auth.signInWithEmailAndPassword(
        email: emailFirebase,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      // 3. Jika akun Firebase belum dibuat tetapi NIS valid di MySQL,
      //    daftarkan otomatis (login pertama kali).
      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'operation-not-allowed') {
        try {
          await _auth.createUserWithEmailAndPassword(
            email: emailFirebase,
            password: password,
          );
        } on FirebaseAuthException catch (reg) {
          // Kata sandi lemah / kurang 6 karakter, dsb.
          throw FirebaseAuthException(
            code: reg.code,
            message: reg.message,
          );
        }
      } else {
        rethrow;
      }
    }

    return Map<String, dynamic>.from(siswa);
  }

  /// Login dengan akun Google. Email Google harus cocok dengan kolom email
  /// siswa di MySQL; jika tidak terdaftar, sesi Firebase dibatalkan.
  Future<Map<String, dynamic>> loginDenganGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'cancelled',
        message: 'Login Google dibatalkan.',
      );
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);

    final email = (userCredential.user?.email ?? googleUser.email).trim();
    final siswa = await ApiServiceSiswa.getSiswaByEmail(email);
    if (siswa == null) {
      await _auth.signOut();
      await _googleSignIn.signOut();
      throw FirebaseAuthException(
        code: 'user-not-found',
        message:
            'Email Google ($email) belum terdaftar sebagai akun siswa di database sekolah.',
      );
    }

    return siswa;
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}