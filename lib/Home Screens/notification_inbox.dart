import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationInbox extends StatelessWidget {
  final List<dynamic> notifications;

  const NotificationInbox({super.key, required this.notifications});

  @override
  Widget build(BuildContext context) {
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
          onPressed: () => Get.back(),
        ),
      ),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, i) {
          final n = notifications[i];
          return ListTile(
            leading: Icon(
              n['type'] == 'payment'
                  ? Icons.payment
                  : n['type'] == 'delivery'
                  ? Icons.local_shipping
                  : Icons.notifications,
              color: Colors.deepPurple,
            ),
            title: Text(
              n['title'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(n['body']),
            trailing: n['is_read'] == 0
                ? const CircleAvatar(radius: 5, backgroundColor: Colors.red)
                : null,
          );
        },
      ),
    );
  }
}
