import 'package:business/route/goRouter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/services/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'Home Screens/landing_page.dart';
import 'controller/followersController.dart';
import 'controller/privateChatProvider.dart';
import 'firebase_options.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:business/models/user_merchart.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:business/controller/user_provider.dart';

//Initialize the [FlutterLocalNotificationsPlugin] package.

Future<void> setupTopSubscription() async {
  if (kIsWeb) {
    print("Firebase Messaging Topics are not supported natively on Web.");
    // Optional: Send the registration token to your backend to subscribe them via Admin SDK
    // String? token = await FirebaseMessaging.instance.getToken();
    return;
  }
  // 2. Safe guard for Mobile-only platforms
  if (!kIsWeb) {
    try {
      await FirebaseMessaging.instance.subscribeToTopic('activate_account');
      await FirebaseMessaging.instance.subscribeToTopic('sellers');
      print('Subscribed to new product');
    } catch (e) {
      print("Error subscribing to topic: $e");
    }
  }
}


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  try {
    if (!kIsWeb) {
      await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    await NotificationService().init();
  } catch (e) {
    print("Firebase initialization error: $e");
  }
   setupTopSubscription();
  //await SharedPreferences.getInstance();

  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Set the background messaging handler early on, as a named top-level function
  runApp(
    MultiProvider(
      providers: [
        // Use standard Provider and explicitly pass the type if they aren't ChangeNotifiers
        ChangeNotifierProvider(create: (initialUser) => userProvider()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'AFLAOSI BUSINESS',
      theme: ThemeData(
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
        brightness: Brightness.light,
      ),
      // Individual structural elements feeding to GoRouter bindings seamlessly
      routerDelegate: AppRouter.appRouter.routerDelegate,
      routeInformationParser: AppRouter.appRouter.routeInformationParser,
      routeInformationProvider: AppRouter.appRouter.routeInformationProvider,
    );
  }
}
