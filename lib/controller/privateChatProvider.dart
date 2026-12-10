import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:business/constants/categories.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;

import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';

class privateChatProvider {
  final FirebaseFirestore firebaseFirestore;
  final FirebaseStorage firebaseStorage;

  privateChatProvider({
    required this.firebaseFirestore,
    required this.firebaseStorage,
  });

  String? getPref(String key) {
    return null;

    //return prefs.getString(key);
  }

  Future<void> updateDataFirestore(
    String collectionPath,
    String docPath,
    Map<String, dynamic> dataNeedUpdate,
  ) {
    return firebaseFirestore
        .collection(collectionPath)
        .doc(docPath)
        .update(dataNeedUpdate);
  }

  StreamController getChatStream(
    merchant_model vendor,
    String sender,
    String receiver,
    int limit,
  ) {
    StreamController? controller = new StreamController();
    call_api call_center = new call_api();
    call_center.getMessages(sender, receiver, vendor.authorization).then((
      value,
    ) {
      controller.add(value);
    });

    return controller;
  }

  Future<void> sendMessage(
    merchant_model vendor,
    String content,
    int type,
    String currentUserId,
    String peerId,
    String name,
    Uint8List avatar,
    String r_token,
  ) async {
    call_api call_center = new call_api();

    call_center
        .sendMessage(
          peerId,
          vendor.merchant_uid,
          content,
          vendor.business_name,
          avatar,
          DateTime.now(),
          vendor.authorization,
          vendor.merchant_uid,
          type,
        )
        .then((value) {
          if (value['message'] == "message sent successful") {
            call_center.addToInbox(
              currentUserId,
              name,
              content,
              DateTime.now(),
              "not_opened",
              vendor.authorization,
            );
            call_center.getNotification(
              "New message from ${name}",
              content,
              vendor.token,
              DateTime.now(),
              vendor.authorization,
            );
          }
        });
  }
}

class TypeMessage {
  static const text = 0;
  static const image = 1;
  static const sticker = 2;
}
