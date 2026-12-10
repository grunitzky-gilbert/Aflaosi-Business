import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/controller/followersController.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/models/user_model.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/utils/debouncer.dart';
import 'package:business/followerAndChat/chat_screen.dart';

class followers extends StatefulWidget {
  final merchant_model vendor;
  followers({Key? key, required this.vendor});

  @override
  State createState() => followersState(vendor: this.vendor);
}

class followersState extends State<followers> {
  final merchant_model vendor;
  followersState({Key? key, required this.vendor});

  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final ScrollController listScrollController = ScrollController();
  FirebaseAuth auth = FirebaseAuth.instance;

  int _limit = 10;
  int _limitIncrement = 10;
  String _textSearch = "";
  bool isLoading = false;
  String currentUserId = "";

  late FollowerProvider homeProvider;
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  StreamController<bool> btnClearController = StreamController<bool>();
  TextEditingController searchBarTec = TextEditingController();
  int position = 0;

  late user_model buyers;
  List<dynamic> recentChatData = [];
  List<dynamic> recentChatData2 = [];
  bool _isLoading = true;

  call_api callCenter = call_api();

  @override
  void initState() {
    super.initState();
    loadAllData();
    listScrollController.addListener(scrollListener);
  }

  @override
  void dispose() {
    super.dispose();
    btnClearController.close();
  }

  void scrollListener() {
    if (listScrollController.offset >=
            listScrollController.position.maxScrollExtent &&
        !listScrollController.position.outOfRange) {
      setState(() {
        _limit += _limitIncrement;
      });
    }
  }

  Future<bool> onBackPress() {
    return Future.value(true);
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([getMM()]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> loadAllDataXx(String userName) async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([getMMxx(userName)]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getMM() async {
    Map<String, dynamic> value = await callCenter.getFollowers(
        vendor.merchant_uid, vendor.authorization);
    if (value['message'] == "Follower Retrieved") {
      setState(() {
        recentChatData = value['data'];
        recentChatData2 = value['data'];
      });
    }
  }

  getMMxx(String userName) async {
    Map<String, dynamic> value =
        await callCenter.getFollowersTxt(userName, vendor.authorization);
    if (value['message'] == "Follower Retrieved") {
      setState(() {
        recentChatData = value['data'];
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
          "CUSTOMERS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      
      
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width>1200  ? size.width * 0.1 : 10,
          vertical: 10,
        ),
        child: Container(
          width: size.width>1200 ? size.width * 0.8 : size.width,
          child: Column(
            children: [
              buildSearchBar(),
              const SizedBox(height: 10),
              _isLoading
                  ? LoadingView()
                  : recentChatData.isEmpty
                      ? const Center(
                          child: Text(
                            "No followers found!",
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        )
                      : Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemBuilder: (context, index) => buildItem(
                                context, recentChatData[index], index),
                            itemCount: recentChatData.length,
                            controller: listScrollController,
                          ),
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSearchBar() {
    return TextFormField(
      textInputAction: TextInputAction.done,
      controller: searchBarTec,
      onFieldSubmitted: (value) {
        searchDebouncer.run(() {
          if (value.isNotEmpty) {
            loadAllDataXx(value);
            setState(() {
              _textSearch = value;
            });
          } else {
            setState(() {
              _textSearch = "";
            });
          }
        });
      },
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search_rounded, color: Colors.deepPurple),
        labelText: 'Looking for a follower?',
        hintText: 'Looking for a follower?',
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.deepPurple.shade50,
      ),
      style: const TextStyle(fontSize: 14),
    );
  }

  Widget buildItem(
      BuildContext context, Map<String, dynamic> user_opp, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + index * 50),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, opacity, child) {
        return Opacity(opacity: opacity, child: child);
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (event) => setState(() {}),
        onExit: (event) => setState(() {}),
        child: Card(
          elevation: 5,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          shadowColor: Colors.deepPurple.shade100,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(user_opp['buy_photo']),
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person,
                              color: Colors.deepPurple, size: 18),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${user_opp['buyer_name']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone,
                              color: Colors.deepPurple, size: 18),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${user_opp['buyer_contact']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GradientButton(
                        title: "CHAT",
                        onPressed: () {
                          Get.to(() => PrivateChatPage(
                                peerId: user_opp['buyer_uid'],
                                peerAvatar: base64Decode(user_opp['buy_photo']),
                                peerNickname: '${user_opp['buyer_name']}',
                                vendor: vendor,
                              ));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}

/// Gradient button used for CHAT
class GradientButton extends StatefulWidget {
  final String title;
  final VoidCallback onPressed;

  const GradientButton({Key? key, required this.title, required this.onPressed})
      : super(key: key);

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHover = true),
      onExit: (_) => setState(() => isHover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isHover
                ? [Colors.purpleAccent, Colors.deepPurple]
                : [Colors.deepPurple, Colors.purpleAccent],
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Center(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
