import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';

import 'package:business/services/api_calls.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';

class message_chat {
  final String sender;
  final String receiver;
  final String message;
  final String name;
  final dynamic image;
  final DateTime timestamp;
  final String type;
  final String who;
  final String fileUrl;

  message_chat({
    required this.who,
    required this.type,
    required this.sender,
    required this.message,
    required this.name,
    required this.image,
    required this.receiver,
    required this.timestamp,
    required this.fileUrl,
  });

  factory message_chat.fromMap(Map<String, dynamic> map) {
    return message_chat(
      sender: map['sender'],
      message: map['messagew'] ?? '',
      name: map['name'],
      image: map['image'],
      receiver: map['receiver'],
      timestamp: DateTime.parse("${map['timestamp']}"),
      type: map['type'],
      who: map['who'],
      fileUrl: map['fileUrl'] ?? '',
    );
  }
  factory message_chat.fromDocument(DocumentSnapshot doc) {
    call_api callCenter = call_api();
    String sender = doc.get("sender");
    String message = doc.get("messagew");
    String name = doc.get("name");
    Uint8List image = doc.get('image');
    String receiver = doc.get("receiver");
    DateTime timestamp = DateTime.parse(doc.get("timestamp"));
    String type = doc.get("type");
    String who = doc.get("who");
    String fileUrl = doc.get("fileUrl");
    return message_chat(
      who: who,
      sender: sender,
      message: message,
      timestamp: timestamp,
      name: name,
      image: image,
      receiver: receiver,
      type: type,
      fileUrl: fileUrl,
    );
  }
}
