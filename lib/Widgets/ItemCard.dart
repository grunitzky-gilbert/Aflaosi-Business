import 'dart:convert';
import 'dart:typed_data';
import 'package:business/Home%20Screens/BidScreen.dart';
import 'package:business/Home%20Screens/myAuctionedItem.dart';
import 'package:business/models/user_merchart.dart';
import 'package:get/get.dart';
import 'package:business/Widgets/images_widget.dart';
import 'package:flutter/material.dart';
import 'package:business/services/api_calls.dart';

class ItemCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final merchant_model merchant;
  ItemCard({required this.item, required this.merchant});

  @override
  _ItemCardState createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  call_api callCenter = call_api();
  bool _isHovered = false;
  bool _isPressed = false;

  List<Uint8List> getImages(Map<String, dynamic> data) {
    List<Uint8List> returnImage = [
      callCenter.convertBufferToUint8List(data['produc_front_images']),
      callCenter.convertBufferToUint8List(data['produc_back_images']),
      callCenter.convertBufferToUint8List(data['produc_side_images']),
    ];
    return returnImage;
  }

  List<Map<String, dynamic>> bids = [];

  @override
  void initState() {
    super.initState();

    // Initialize animation
    getBids(widget.item['auction_code']);
  }

  Future<void> getBids(String auction_code) async {
    Map<String, dynamic> value = await callCenter.getBid(
      auction_code,
      widget.merchant.authorization,
    );

    if (value['message'] == "Bids retrieved") {
      List<dynamic> data = value['data'];
      for (var bid in data.reversed) {
        Map<String, dynamic> newBid = {
          "id": bid['id'],
          "auction_code": bid['auction_code'],
          "bidder_id": bid['bidder_uid'],
          "bidder_name": bid['bidder_name'],
          "price": double.parse(bid['price'].toString()),
          "store_image": jsonDecode(bid['store_image']),
        };
        bids.insert(0, newBid);
      }
      setState(() => {});
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    double scale = _isHovered ? 1.03 : (_isPressed ? 0.97 : 1.0);
    double elevation = _isHovered ? 12 : 5;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        setState(() => _isHovered = false);
      },
      child: GestureDetector(
        onTapDown: (_) {
          //await getBids(widget.item['auction_code']);
          //BidScreen myAuctionedItem
          Get.to(
            () => myAuctionedItem(
              item: widget.item,
              merchant: widget.merchant,
              bids: bids,
            ),
          );

          setState(() => _isPressed = true);
        },
        onTapUp: (_) {
          setState(() => _isPressed = false);
        },
        onTapCancel: () {
          setState(() => _isPressed = false);
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..scale(scale),
          margin: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: elevation,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.hardEdge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image carousel
                SizedBox(
                  height: size.height * 0.25,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: ImageAnimation(
                      imageUrls: [
                        base64Decode(widget.item['produc_front_images']),
                        base64Decode(widget.item['produc_back_images']),
                        base64Decode(widget.item['produc_side_images']),
                      ],
                    ),
                  ),
                ),

                // Product info
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Product name
                          Text(
                            '${widget.item['item_name']}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 6),

                          // Auction price badge
                          Text(
                            'Status: ${widget.item['status'] ?? 'pending'}',
                            style: TextStyle(fontSize: 13),
                          ),
                          // Auction price badge
                        ],
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Starting Price: GHS${widget.item['auctionPrice']}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            ' Total Bids:${bids.length}',
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),

                      // Description
                      Text(
                        '${widget.item['description']}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.deepPurple.shade400,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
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
