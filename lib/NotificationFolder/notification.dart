import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/models/notification_model.dart';

class NotificationScreen extends StatefulWidget {
  final List<notification_model> notifications;
  NotificationScreen({required this.notifications});
  @override
  _NotificationScreenState createState() =>
      _NotificationScreenState(notifications: this.notifications);
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<notification_model> notifications;
  _NotificationScreenState({required this.notifications});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "NOTIFICATIONS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () =>  Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: Container(
          width: size.width>1200 ? size.width * 0.8 : size.width,
          child: ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              return NotificationCard(notifications[index]);
            },
          ),
        ),
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final notification_model notification;
  NotificationCard(this.notification);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          color: notification.status == false
              ? Colors.deepPurple
              : Colors.white,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 16,
                        color: notification.status == false
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    Text(
                      "${notification.time}",
                      style: TextStyle(
                        fontSize: 12,
                        color: notification.status == false
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete,
                  color: notification.status == false
                      ? Colors.white
                      : Colors.deepPurple,
                ),
                onPressed: () {
                  FirebaseFirestore.instance
                      .collection('Notifications')
                      .doc(FirebaseAuth.instance.currentUser?.uid.toString())
                      .collection('data')
                      .doc(notification.id)
                      .delete();
                  // Delete notification
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.mark_chat_read,
                  color: notification.status == false
                      ? Colors.white
                      : Colors.deepPurple,
                ),
                onPressed: () {
                  FirebaseFirestore.instance
                      .collection('Notifications')
                      .doc(FirebaseAuth.instance.currentUser?.uid.toString())
                      .collection('data')
                      .doc(notification.id)
                      .update({"status": true});
                  // Delete notification
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
