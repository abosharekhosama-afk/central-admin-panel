import 'package:admin_store_app/app.dart';
import 'package:admin_store_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //setPathUrlStrategy();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ).then((value) {});

  // إعداد معالج الرسائل في الخلفية
  /* FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // 3. إنشاء قناة الإشعارات للأندرويد لضمان تفعيل الصوت والأهمية القصوى
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(ordersChannel);
*/
  // 4. طلب الإذن في أندرويد 13 فما فوق لضمان ظهور الإشعار
  /* await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );*/
  runApp(const App());
}
