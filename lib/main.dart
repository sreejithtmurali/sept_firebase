import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sept_firebase/login.dart';
import 'package:sept_firebase/notificationservice.dart';
import 'package:sept_firebase/register.dart';
import 'package:sept_firebase/phone_auth.dart';
import 'add_user.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
  await NotificationService().registerPushNotificationHandler();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Firebase Auth',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/phone',
      routes: {
        '/': (context) => const PhoneAuth(),
        '/register': (context) => const Register(),
        '/phone': (context) => const PhoneAuth(),
      },
    );
  }
}
