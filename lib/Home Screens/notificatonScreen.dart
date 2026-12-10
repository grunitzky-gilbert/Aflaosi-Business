import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/loading_view.dart';
import 'package:business/models/notification_model.dart';

class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "NOTIFICATION ",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: Container(
          width: kIsWeb ? size.width * 0.8 : size.width,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("Notifications")
                .doc(FirebaseAuth.instance.currentUser?.uid.toString())
                .collection('data')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(snapshot.error.toString());
              }
              if (!(snapshot.hasData)) {
                return LoadingView();
              }
              List<notification_model> notifications = snapshot.data!.docs
                  .map((doc) => notification_model.fromSnapshot(doc))
                  .toList();
              return Column(
                children: List.generate(
                  notifications.length,
                  (index) => NotificationCard(
                    title: "",
                    message: notifications[index].message,
                    timestamp: notifications[index].time,
                    onTap: () {
                      // Navigate to related order logic here
                    },
                    onDelete: () {
                      // Delete notification logic here
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final String title;
  final String message;
  final DateTime timestamp;
  final Function onTap;
  final Function onDelete;

  NotificationCard({
    required this.title,
    required this.message,
    required this.timestamp,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(message),
            SizedBox(height: 8),
            Text("${timestamp}", style: TextStyle(color: Colors.black)),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {
                    onDelete();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
