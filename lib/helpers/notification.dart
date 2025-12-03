// import 'dart:io';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// class NotificationHelper {
//   // --- Setup Singleton (biar cuma ada 1 'otak') ---
//   NotificationHelper._privateConstructor();
//   static final NotificationHelper instance = NotificationHelper._privateConstructor();

//   // Buat 'channel' notifikasi (wajib untuk Android 8+)
//   static const AndroidNotificationChannel channel = AndroidNotificationChannel(
//     'booking_channel_id_01', // id
//     'Notifikasi Booking', // title
//     description: 'Channel untuk notifikasi booking dokter hewan.', // description
//     importance: Importance.max, // Bikin notifnya 'nongol' (heads-up)
//   );

//   // Buat 'otak'-nya
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   // --- FUNGSI 1: INISIALISASI (Dijalankan di main.dart) ---
//   Future<void> init() async {
    
//     if (Platform.isAndroid) {
//       await flutterLocalNotificationsPlugin
//           .resolvePlatformSpecificImplementation<
//               AndroidFlutterLocalNotificationsPlugin>()
//           ?.requestNotificationsPermission(); // <-- INI KODENYA!
//     }

//     // Inisialisasi untuk Android
//     const AndroidInitializationSettings initializationSettingsAndroid =
//         AndroidInitializationSettings('@mipmap/ic_launcher'); // Pakai ikon launcher
    
//     // Inisialisasi untuk iOS (perlu minta izin)
//     const DarwinInitializationSettings initializationSettingsIOS =
//         DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: true,
//       requestSoundPermission: true,
//     );
    
//     // Gabungkan
//     const InitializationSettings initializationSettings = InitializationSettings(
//       android: initializationSettingsAndroid,
//       iOS: initializationSettingsIOS,
//     );

//     // Jalankan inisialisasi
//     await flutterLocalNotificationsPlugin.initialize(initializationSettings);

//     // Buat Channel (khusus Android)
//     await flutterLocalNotificationsPlugin
//         .resolvePlatformSpecificImplementation<
//             AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);
//   }

//   // --- FUNGSI 2: TEMBAK NOTIFIKASI (Dijalankan dari booking_page) ---
//   Future<void> showNotification({
//     required int id,
//     required String title,
//     required String body,
//   }) async {
    
//     // Detail notifikasi (pakai 'channel' yang kita buat)
//     NotificationDetails notificationDetails = NotificationDetails(
//       android: AndroidNotificationDetails(
//         channel.id, // 'booking_channel_id_01'
//         channel.name, // 'Notifikasi Booking'
//         channelDescription: channel.description,
//         importance: Importance.max,
//         priority: Priority.high,
//         icon: '@mipmap/ic_launcher', // Ikon kecil
//       ),
//       iOS: const DarwinNotificationDetails(),
//     );

//     // Tembak!
//     await flutterLocalNotificationsPlugin.show(
//       id,
//       title,
//       body,
//       notificationDetails,
//     );
//   }
// }


import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  // Singleton Pattern
  NotificationHelper._privateConstructor();
  static final NotificationHelper instance = NotificationHelper._privateConstructor();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Inisialisasi Notifikasi
  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Konfigurasi iOS (Kosongkan jika hanya Android)
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  // Menampilkan Notifikasi
  Future<void> showNotification({required int id, required String title, required String body}) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'halovet_channel_id', // ID Channel
      'HaloVet Notifications', // Nama Channel
      channelDescription: 'Notifikasi untuk booking dan pengingat',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
    );
  }
}