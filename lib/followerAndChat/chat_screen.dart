import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/controller/privateChatProvider.dart';
import 'package:business/models/message_model.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:business/services/chatService.dart';
import 'package:business/services/imageService.dart';
import 'package:business/services/recordAnex.dart';

class PrivateChatPage extends StatefulWidget {
  final String peerId;
  final Uint8List peerAvatar;
  final String peerNickname;
  final merchant_model vendor;

  PrivateChatPage({
    Key? key,
    required this.peerId,
    required this.peerAvatar,
    required this.peerNickname,
    required this.vendor,
  }) : super(key: key);

  @override
  State createState() => privateChatPageState(
    peerId: this.peerId,
    peerAvatar: this.peerAvatar,
    peerNickname: this.peerNickname,
    vendor: this.vendor,
  );
}

class privateChatPageState extends State<PrivateChatPage> {
  privateChatPageState({
    Key? key,
    required this.peerId,
    required this.peerAvatar,
    required this.peerNickname,
    required this.vendor,
  });

  final merchant_model vendor;
  String peerId;
  Uint8List peerAvatar;
  String peerNickname;
  late String currentUserId;

  List<QueryDocumentSnapshot> listMessage = [];
  int _limit = 10;
  int _limitIncrement = 10;
  String groupChatId = "";

  File? imageFile;
  bool isLoading = false;
  bool isShowSticker = false;
  String imageUrl = "";
  String my_name = "";
  String my_photo = "";
  String my_token = "";
  bool _isLoading = true;
  List<dynamic> messageData = [];
  call_api callCenter = call_api();

  final TextEditingController textEditingController = TextEditingController();
  final ScrollController listScrollController = ScrollController();
  final FocusNode focusNode = FocusNode();
  bool _isPlaying = false;
  late ChatService chatService;
  bool isRecording = false;
  String recordDuration = "00:00";
  Timer? _timer;
  String baseurlaas = "https://aflaosi.com/api/";
  late privateChatProvider chatProvider;
  FirebaseAuth auth = FirebaseAuth.instance;
  final player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    chatService = ChatService(vendor.merchant_uid);
    chatService.connect();

    // Listen for new messages
    chatService.messages.listen((data) {
      final msg = jsonDecode(data);
      setState(() {
        messageData.insert(0, msg); // Add new message to top
      });
    });

    loadAllData();
  }

  _scrollListener() {
    if (listScrollController.offset >=
            listScrollController.position.maxScrollExtent &&
        !listScrollController.position.outOfRange &&
        _limit <= listMessage.length) {
      setState(() {
        _limit += _limitIncrement;
      });
    }
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await getMM();
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getMM() async {
    Map<String, dynamic> value = await callCenter.getMessages(
      vendor.merchant_uid,
      peerId,
      vendor.authorization,
    );
    if (value['message'] == "messages retrieved") {
      setState(() {
        messageData = value['data'];
      });
    }
  }

  void onSendMessage(String content, String type) {
    if (content.trim().isNotEmpty) {
      Uint8List avarta = callCenter.convertBufferToUint8List(
        vendor.business_photo,
      );
      textEditingController.clear();
      chatService.sendMessage(
        vendor.merchant_uid,
        peerId,
        content,
        vendor.business_name,
        avarta,
        DateTime.now(),
        vendor.authorization,
        vendor.merchant_uid,
        "text",
        vendor.token,
      );

      listScrollController.animateTo(
        0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      customSnackBar("Error sending", "Nothing to send", Palette.error);
    }
  }

  Widget buildItem(int index, Map<String, dynamic>? document) {
    if (document != null) {
      message_chat messageChat = message_chat.fromMap(document);
      bool isMe = messageChat.who == vendor.merchant_uid;

      final bubbleColor = isMe
          ? LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent])
          : LinearGradient(
              colors: [Colors.grey.shade200, Colors.grey.shade300],
            );

      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe)
              CircleAvatar(
                radius: 18,
                backgroundImage: messageChat.image.isNotEmpty
                    ? MemoryImage(base64Decode(messageChat.image))
                    : null,
                child: messageChat.image.isEmpty
                    ? const Icon(Icons.account_circle, color: Colors.white)
                    : null,
                backgroundColor: Colors.deepPurple,
              ),
            if (!isMe) const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: isMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: bubbleColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(18),
                        topRight: Radius.circular(18),
                        bottomLeft: Radius.circular(isMe ? 18 : 0),
                        bottomRight: Radius.circular(isMe ? 0 : 18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: messageChat.type == "text"
                        ? Text(
                            messageChat.message,
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : messageChat.type == "image" &&
                              messageChat.fileUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              "$baseurlaas${messageChat.fileUrl}",
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.broken_image,
                                    color: Colors.red,
                                  ),
                            ),
                          )
                        : messageChat.fileUrl.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              _isPlaying
                                  ? Icons.pause_circle
                                  : Icons.play_circle,
                              color: isMe ? Colors.white : Colors.deepPurple,
                              size: 30,
                            ),
                            onPressed: () async {
                              try {
                                await player.setUrl(
                                  "$baseurlaas${messageChat.fileUrl}",
                                );
                                if (_isPlaying) {
                                  setState(() {
                                    _isPlaying = false;
                                  });
                                  player.pause();
                                } else {
                                  setState(() {
                                    _isPlaying = true;
                                  });
                                  player.play();
                                  setState(() {
                                    _isPlaying = false;
                                  });
                                }
                              } catch (e) {
                                print("Error playing audio: $e");
                              }
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat(
                      'hh:mm a',
                    ).format(DateTime.parse(messageChat.timestamp.toString())),
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            if (isMe) const SizedBox(width: 8),
            if (isMe)
              CircleAvatar(
                radius: 18,
                backgroundImage: messageChat.image.isNotEmpty
                    ? MemoryImage(base64Decode(messageChat.image))
                    : null,
                child: messageChat.image.isEmpty
                    ? const Icon(Icons.account_circle, color: Colors.white)
                    : null,
                backgroundColor: Colors.deepPurple,
              ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Future<bool> onBackPress() {
    if (isShowSticker) {
      setState(() {
        isShowSticker = false;
      });
    } else {
      Get.back();
    }

    return Future.value(false);
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Row(
          children: [
            Material(
              child: peerAvatar.isNotEmpty
                  ? Image.memory(
                      peerAvatar,
                      width: 35,
                      height: 35,
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.account_circle,
                      size: 35,
                      color: Colors.deepPurple,
                    ),
              borderRadius: BorderRadius.all(Radius.circular(18)),
              clipBehavior: Clip.hardEdge,
            ),
            const SizedBox(width: 12),
            Text(
              peerNickname,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: Container(
          width: kIsWeb ? size.width * 0.8 : size.width,
          child: WillPopScope(
            child: Stack(
              children: <Widget>[
                Column(children: <Widget>[buildListMessage()]),
                buildLoading(),
              ],
            ),
            onWillPop: onBackPress,
          ),
        ),
      ),
      bottomNavigationBar: buildInput(),
    );
  }

  Widget buildLoading() {
    return Positioned(
      child: isLoading ? LoadingView() : const SizedBox.shrink(),
    );
  }

  Widget buildInput() {
    return Container(
      width: double.infinity,
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Colors.white,
      child: Row(
        children: <Widget>[
          Flexible(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onSubmitted: (value) {
                  onSendMessage(textEditingController.text, "text");
                },
                style: const TextStyle(color: Colors.black, fontSize: 15),
                controller: textEditingController,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Type your message...",
                ),
                focusNode: focusNode,
              ),
            ),
          ),
          const SizedBox(width: 6),
          ImagePickerWidget(
            onSend: (file) async {
              Uint8List avarta = callCenter.convertBufferToUint8List(
                vendor.business_photo,
              );
              await chatService.sendImage(
                vendor.merchant_uid,
                peerId,
                "",
                vendor.business_name,
                avarta,
                DateTime.now(),
                vendor.authorization,
                vendor.merchant_uid,
                "image",
                vendor.token,
                file,
              );
            },
          ),
          const SizedBox(width: 6),
          AudioRecorderWidget(
            onSend: (file) async {
              Uint8List avarta = callCenter.convertBufferToUint8List(
                vendor.business_photo,
              );
              await chatService.stopRecording(
                vendor.merchant_uid,
                peerId,
                "",
                vendor.business_name,
                avarta,
                DateTime.now(),
                vendor.authorization,
                vendor.merchant_uid,
                "voice",
                vendor.token,
                file,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget buildListMessage() {
    return Flexible(
      child: !_isLoading
          ? messageData.isNotEmpty
                ? Container(
                    color: Colors.white70,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemBuilder: (context, index) =>
                          buildItem(index, messageData[index]),
                      itemCount: messageData.length,
                      reverse: true,
                      controller: listScrollController,
                    ),
                  )
                : const Center(child: Text("No message here yet"))
          : const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            ),
    );
  }
}
