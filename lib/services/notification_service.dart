import 'dart:convert';

import 'package:business/Home%20Screens/auction_center_screen.dart';
import 'package:business/Home%20Screens/paystack_payment_screen.dart';
import 'package:business/Widgets/PendingPaymentsSection.dart';
import 'package:business/bookings/PendingBookingsScreen.dart';
import 'package:business/dashboard/home.dart';
import 'package:business/firebase_options.dart';
import 'package:business/followerAndChat/chat_screen.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:business/Home Screens/OrderManagement.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Best practice: Reuse the channel details consistently
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    "aflaosi_general",
    "aflaosi",
    channelDescription: "aflaosi general notifications",
    icon: 'launch_background',
    importance: Importance.max,
    priority: Priority.high,
    ticker: 'ticker',
  );

  if (message.notification != null && !kIsWeb) {
    final FlutterLocalNotificationsPlugin localPlugin =
        FlutterLocalNotificationsPlugin();
    await localPlugin.show(
      id: message.notification.hashCode ?? 0,
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: jsonEncode(message.data), // Serialize complete data map
    );
  }
  print('Handling a background message ${message.messageId}');
}

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  static final _fcm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();

  bool isFlutterLocalNotificationsInitialized = false;

  // Unified Android Notification Details config
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        "aflaosi_general",
        "aflaosi",
        channelDescription: "aflaosi general notifications",
        icon: 'launch_background',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
      );
  call_api callCenter = call_api();
  List<Map<String, dynamic>> product_ordered = [];
  getOrders(String merchant_uid, String authorization) async {
    Map<String, dynamic> valueNx = await callCenter.getOrder(
      merchant_uid,
      authorization,
    );
    if (valueNx['message'] == "order retrieved successfully") {
      product_ordered.addAll(valueNx['data']);
    }
  }

  Future<void> init() async {
    await _fcm.requestPermission();

    if (!kIsWeb) {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings settings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      // Setup channels for Android foreground heads-up display
      final androidPlugin = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin != null) {
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            "aflaosi_general",
            "aflaosi",
            description: "aflaosi general notifications",
            importance: Importance.max,
          ),
        );
      }

      await _local.initialize(
        settings:settings,
        onDidReceiveNotificationResponse: _onNotificationClick,
      );

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }

    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showInApp);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNavigation);

    final message = await _fcm.getInitialMessage();
    if (message != null) {
      _handleNavigation(message);
    }
  }

  static void _showInApp(RemoteMessage message) {
    if (kIsWeb) {
      Get.snackbar(
        message.notification?.title ?? "New Message",
        message.notification?.body ?? "",
        snackPosition: SnackPosition.TOP,
        onTap: (_) => _handleInAppClick(message),
      );
    } else {
      _local.show(
        id: message.notification.hashCode ?? 0,
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        notificationDetails: NotificationDetails(android: _androidDetails),
        payload: jsonEncode(message.data), // Keep payload format standardized
      );
    }
  }

  static void _handleInAppClick(RemoteMessage message) {
    // Since _handleNavigation is instance-based, you might need
    // to make it static or use a service locator.
    NotificationService()._handleNavigation(message);
  }

  void _onNotificationClick(NotificationResponse response) {
    if (response.payload != null) {
      try {
        Map<String, dynamic> data = jsonDecode(response.payload!);
        _navigateByType(data['type'] ?? '', data);
      } catch (e) {
        print("Error parsing notification payload: $e");
      }
    }
  }

  void _handleNavigation(RemoteMessage message) {
    _navigateByType(message.data['type'] ?? '', message.data);
  }

  void _navigateByType(String type, Map data) async {
    Map<String, dynamic>? _map_user = data['peerId'] != null
        ? await callCenter.getBusiness(data['peerId'])
        : {};
    merchant_model? user = _map_user != {}
        ? merchant_model.fromJson(_map_user)
        : null;

    switch (type) {
      case 'CHAT':
        Get.to(
          () => PrivateChatPage(
            peerId: data['senderId'],
            peerAvatar: callCenter.convertBufferToUint8List(data['peerAvatar']),
            peerNickname: data['peerNickname'],
            vendor: user!,
          ),
        );

        break;
      case 'OFFLINE_PAY':
        PaystackPaymentScreen(
          seller_uid: user!.merchant_uid,
          seller_name: user!.business_name,
          agent_name: data['agent_name'],
          agent_uid: data['agent_uid'],
          serviceFee: data['serviceFee'],
          booking_id: data['booking_id'],
          merchant: user!,
        );

        break;
      case 'reverse_auction':
        Get.to(() => AuctionCenterScreen(merchant: user!));
        break;
      case 'NEW_INSPECTION':
        Get.to(() => PendingBookingsScreen(vender: user!));
        break;
      case 'NEW_ORDERS':
        getOrders(user!.merchant_uid, user!.authorization);
        Get.to(() => OrderManagement(orders: product_ordered, vendor: user!));
        break;
      case 'ORDER_WIN':
        getOrders(user!.merchant_uid, user!.authorization);
        Get.to(() => OrderManagement(orders: product_ordered, vendor: user!));
        break;
    }
  }
}
