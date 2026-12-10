import 'package:business/followerAndChat/follower_list.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/utils/utilities.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InboxMain extends StatefulWidget {
  final List<Map<String, dynamic>> inboxMessages;
  final merchant_model user;
  InboxMain({Key? key, required this.user, required this.inboxMessages});
  @override
  _InboxMainState createState() =>
      _InboxMainState(inboxMessages: this.inboxMessages, user: this.user);
}

class _InboxMainState extends State<InboxMain> {
  // Bubble length state management
  final merchant_model user;
  final List<Map<String, dynamic>> inboxMessages;
  _InboxMainState({required this.user, required this.inboxMessages});
  late String selectId;
  late int selectAction;
  call_api callCenter = call_api();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // print(selectId.toLowerCase() + ' --- ' + selectAction.toString());
    return Scaffold(
      
        backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "INBOX",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () =>  Get.back(),
        ),
      ),
      body: ListView.builder(
        itemCount: inboxMessages.length,
        itemBuilder: (context, index) {
          return inboxMessages.isEmpty? const Center(
                          child: Text(
                            'No message yet',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      : buildItem(context, inboxMessages[index]);
        },
      ),
    );
  }

  Widget buildItem(BuildContext context, Map<String, dynamic>? document) {
    Size size = MediaQuery.of(context).size;
    if (document != null) {
      if (document['peerId'] == user.merchant_uid) {
        return SizedBox.shrink();
      } else {
        return Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.1 : 0,
            right: kIsWeb ? size.width * 0.1 : 0,
          ),
          child: Container(
            width: size.width>1200 ? size.width * 0.8 : size.width,
            child: TextButton(
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Container(
                      child: Column(
                        children: <Widget>[
                          Container(
                            child: Text(
                              'New message from ${document['peerName']} ',
                              maxLines: 1,
                              style: TextStyle(color: Colors.black),
                            ),
                            alignment: Alignment.centerLeft,
                            margin: EdgeInsets.fromLTRB(10, 0, 0, 5),
                          ),
                          Container(
                            child: Text(
                              '${document['time']}',
                              maxLines: 1,
                              style: TextStyle(color: Colors.black),
                            ),
                            alignment: Alignment.centerLeft,
                            margin: EdgeInsets.fromLTRB(10, 0, 0, 0),
                          ),
                        ],
                      ),
                      margin: EdgeInsets.only(left: 20),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                if (Utilities.isKeyboardShowing()) {
                  Utilities.closeKeyboard(context);
                }
                //update table
                callCenter.updateInbox(
                  document['Id'],
                  document['peerId'],
                  user.authorization,
                );
                Get.to(() => followers(vendor: user));
              },
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(
                  Colors.deepPurple,
                ),
                shape: MaterialStateProperty.all<OutlinedBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ),
            ),
            margin: EdgeInsets.only(bottom: 10, left: 5, right: 5),
          ),
        );
      }
    } else {
      return SizedBox.shrink();
    }
  }
}
