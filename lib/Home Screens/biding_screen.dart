import 'package:business/models/user_merchart.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'package:business/Widgets/ItemCard.dart';
import 'package:business/Widgets/bidCards.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/models/Bid_model.dart';
import 'package:business/models/bidItem_model.dart';

class Biding_Screen extends StatefulWidget {
  final merchant_model merchant;
  final Map<String, dynamic> item;
  Biding_Screen({required this.item, required this.merchant});
  @override
  Biding_ScreenState createState() =>
      Biding_ScreenState(item: this.item, merchant: this.merchant);
}

class Biding_ScreenState extends State<Biding_Screen> {
  final Map<String, dynamic> item;
  final merchant_model merchant;
  Biding_ScreenState({required this.item, required this.merchant});

  final TextEditingController textEditingController = TextEditingController();
  final ScrollController listScrollController = ScrollController();
  final FocusNode focusNode = FocusNode();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<dynamic>? _bids;

  @override
  void initState() {
    super.initState();
    _retrieveBids();
  }

  String _generateUniqueCode() {
    return Uuid().v4();
  }

  Future<void> _retrieveBids() async {
    final QuerySnapshot querySnapshot = await _firestore
        .collection('requests')
        .doc(item['auction_code'])
        .collection('bids')
        .get();
    if (querySnapshot.docs.isNotEmpty) {
      setState(() {
        _bids = querySnapshot.docs
            .map((doc) => Bid.fromMap(doc.data() as Map<String, dynamic>))
            .toList();
      });
    }
  }

  Future<void> onSendMessage(String content) async {
    if (content.trim().isNotEmpty) {
      textEditingController.clear();
      final bidAmount = content;

      //chatProvider.sendMessage(content, type, groupChatId, currentUserId, group_name,my_name,my_photo,group,user);
      listScrollController.animateTo(
        0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      // Fluttertoast.showToast(msg: 'Nothing to send', backgroundColor: ColorConstants.greyColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
       backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "AUCTION CENTER",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Display the item information
          item != null
              ? ItemCard(item: item as Map<String, dynamic>, merchant: merchant)
              : Center(child: CircularProgressIndicator()),
          SizedBox(height: 16),
          // Display the bids
          _bids != null
              ? Expanded(
                  child: ListView.builder(
                    itemCount: _bids!.length,
                    itemBuilder: (context, index) {
                      return BidCard(
                        item: widget.item!,
                        bid: _bids![index],
                        vender: merchant,
                        auctioner_id: '',
                      );
                    },
                  ),
                )
              : Center(child: LoadingView()),
          buildInput(),
        ],
      ),
    );
  }

  Widget buildInput() {
    return Container(
      child: Row(
        children: <Widget>[
          // Edit text
          Flexible(
            child: Container(
              child: TextField(
                onSubmitted: (value) {
                  onSendMessage(textEditingController.text);
                },
                style: TextStyle(color: Color(0xff203152), fontSize: 15),
                controller: textEditingController,
                decoration: InputDecoration.collapsed(
                  hintText: 'Type your message...',
                  hintStyle: TextStyle(color: Color(0xffaeaeae)),
                ),
                focusNode: focusNode,
              ),
            ),
          ),

          // Button send message
          Material(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 8),
              child: IconButton(
                icon: Icon(Icons.send),
                onPressed: () => onSendMessage(textEditingController.text),
                color: Colors.deepPurple,
              ),
            ),
            color: Colors.white,
          ),
        ],
      ),
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xffaeaeae), width: 0.5)),
        color: Colors.white,
      ),
    );
  }
}
