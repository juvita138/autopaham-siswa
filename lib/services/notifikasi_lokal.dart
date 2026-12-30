import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Menampilkan notifikasi FCM sebagai notifikasi sistem saat aplikasi
/// sedang dibuka (foreground), memakai channel Android berprioritas tinggi.
class NotifikasiLokal {
  static const String channelId = 'autopaham_notifikasi';
  static const String channelName = 'Notifikasi AUTO PAHAM';
  static const String channelDeskripsi =
      'Pemberitahuan tugas, nilai, dan informasi sekolah';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _siap = false;

  static Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            channelName,
            description: channelDeskripsi,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );
    _siap = true;
  }

  static Future<void> tampilkan(RemoteMessage pesan) async {
    if (!_siap) return;
    final notif = pesan.notification;
    final judul =
        (notif?.title ?? pesan.data['judul'] ?? 'AUTO PAHAM').toString();
    final isi = (notif?.body ?? pesan.data['isi'] ?? '').toString();
    if (judul.isEmpty && isi.isEmpty) return;

    await _plugin.show(
      id: pesan.messageId?.hashCode ??
          DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
      title: judul,
      body: isi,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDeskripsi,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
    );
  }
}
