import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'homescreensiswa.dart';
import 'services/notifikasi_lokal.dart';

// Handler untuk pesan saat aplikasi di background / terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Daftarkan perangkat Siswa ke topik notifikasi role_siswa (push notification).
  final FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();
  await messaging.subscribeToTopic('role_siswa');

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await NotifikasiLokal.init();
  FirebaseMessaging.onMessage.listen(NotifikasiLokal.tampilkan);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Auto Paham',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        fontFamily: 'Nunito Sans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2660F6),
        ),
      ),
      home: const HomeScreenSiswa(),
    );
  }
}
