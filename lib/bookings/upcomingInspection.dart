import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:business/followerAndChat/chat_screen.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/models/user_model.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/utils/debouncer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/loading_view.dart';

class myBookings extends StatefulWidget {
  merchant_model vender;
  myBookings({Key? key, required this.vender});
  @override
  State createState() => myBookings_State(vender: this.vender);
}

class myBookings_State extends State<myBookings> {
  merchant_model vender;
  myBookings_State({required this.vender});

  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  FirebaseAuth auth = FirebaseAuth.instance;

  String _textSearch = "";
  bool isLoading = false;
  String currentUserId = "";
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  StreamController<bool> btnClearController = StreamController<bool>();
  TextEditingController searchBarTec = TextEditingController();
  int position = 0;
  late Map<String, dynamic> agent;
  List<dynamic> myBookings = [];
  bool _isLoading = true;
  int _currentProductPage = 1;
  int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();
  call_api callCenterG = call_api();

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();
    btnClearController.close();
  }

  Future<void> loadAllData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await Future.wait<void>([getMyBookings()]);
      setState(() {
        _currentProductPage++;
        _hasMoreProducts = true;
        _isFetchingMoreProducts = false;
      });
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  getMyBookings() async {
    Map<String, dynamic> value = await callCenterG.getBookingByMerchantUid_TWO(
      vender.merchant_uid,
      vender.authorization,
      _productsPerPage,
      _currentProductPage,
    );
    if (value['message'] == 'Booking Retrieved') {
      setState(() {
        myBookings = value['data'];
      });
    }
  }

  Future<void> getAgent(String agentCode) async {
    call_api CallCenter = call_api();
    Map<String, dynamic> value = await CallCenter.getAgent(
      agentCode,
      vender.authorization,
    );
    if (value['message'] == "Agent Retrieved") {
      setState(() {
        agent = value['data'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "UPCOMING INSPECTIONS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),

      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0.1,
          right: kIsWeb ? size.width * 0.1 : 0.1,
        ),
        child: Container(
          width: size.width > 1200 ? size.width * 0.8 : size.width,
          child: Column(
            children: [
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (!_isFetchingMoreProducts &&
                        _hasMoreProducts &&
                        scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent) {
                      loadAllData();
                    }
                    return false;
                  },
                  child: Scrollbar(
                    thumbVisibility: true,
                    controller: _scrollController,
                    child: _isFetchingMoreProducts
                        ? LoadingView()
                        : ListView.builder(
                            controller: _scrollController,
                            padding: EdgeInsets.all(10),
                            itemBuilder: (context, index) =>
                                buildItem(context, myBookings[index]),
                            itemCount: myBookings.length,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildItem(BuildContext context, Map<String, dynamic> booked) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image & Item Info Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(booked['produc_front_images']),
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booked['item_name'],
                        maxLines: 1,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Price: \$${booked['item_price']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Inspection Date: ${booked['bookedDate'].toDate()}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20, thickness: 1),
            // Agent & Buyer Info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Agent Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Agent Info',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.person,
                            color: Colors.deepPurple,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Name: ${booked['agent_engaged_name']}',
                              style: const TextStyle(fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone,
                            color: Colors.deepPurple,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${booked['agent_engaged_phone']}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      CartButtonAnn(
                        press: () async {
                          await getAgent(booked['agentCode']);
                          Get.to(
                            () => PrivateChatPage(
                              peerId: booked['agentCode'],
                              peerAvatar: callCenterG.convertBufferToUint8List(
                                agent['agentPicture'],
                              ),
                              peerNickname: booked['agent_engaged_name'],
                              vendor: vender,
                            ),
                          );
                        },
                        title: "CHAT WITH AGENT",
                      ),
                      const SizedBox(height: 6),
                      CartButtonAnn(
                        press: () async {
                          await launchUrl(
                            Uri.parse('${agent['agentPhoneNumber']}'),
                          );
                        },
                        title: "CALL AGENT",
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Buyer Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Buyer Info',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.person,
                            color: Colors.deepPurple,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Name: ${booked['contact_person_name']}',
                              style: const TextStyle(fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone,
                            color: Colors.deepPurple,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${booked['contact_person_phoneNumber']}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'You are to meet the buyer with the agent and show them the item above for inspection. The item will be converted to an order and paid for once the buyer likes it.',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
