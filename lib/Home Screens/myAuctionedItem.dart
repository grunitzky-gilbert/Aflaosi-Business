import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:business/Widgets/AuctionCountdown.dart';
import 'package:business/Widgets/AuctionLeaderboard.dart';
import 'package:business/Widgets/product_info.dart';
import 'package:business/services/api_calls.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:business/Widgets/ItemCard.dart';
import 'package:business/Widgets/bidCards.dart';
import 'package:business/models/user_merchart.dart';

class myAuctionedItem extends StatefulWidget {
  final merchant_model merchant;
  final Map<String, dynamic> item;
  List<Map<String, dynamic>> bids;

  myAuctionedItem({
    super.key,
    required this.item,
    required this.merchant,
    required this.bids,
  });

  @override
  State<myAuctionedItem> createState() => _myAuctionedItemState();
}

class _myAuctionedItemState extends State<myAuctionedItem> {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  final AudioPlayer _audioPlayer = AudioPlayer();

  WebSocketChannel? channel;
  bool auctionEnded = false;

  DateTime? serverEndTime;

  List<dynamic> leaderboard = [];

  final String wsUrlWeb = "ws://aflaosi.com/api/wss/auction";
  final String wsUrlMobile = "ws://aflaosi.com/api/wss/auction";
  call_api callCenter = new call_api();
  List<Uint8List> getImages = [];
  int _mainImageIndex = 0;
  @override
  void initState() {
    super.initState();

    getImages = [
      base64Decode(widget.item['produc_front_images']),
      base64Decode(widget.item['produc_back_images']),
      base64Decode(widget.item['produc_side_images']),
    ];
    _updateLeaderboard();

    _connectWebSocket();
  }

  // ===================== WEBSOCKET =====================
  void _connectWebSocket() {
    final url = kIsWeb ? wsUrlWeb : wsUrlMobile;
    channel = WebSocketChannel.connect(Uri.parse(wsUrlWeb));

    channel!.sink.add(
      jsonEncode({
        "type": "JOIN_AUCTION",
        "auction_code": widget.item['auction_code'],
      }),
    );

    channel!.stream.listen(_handleMessage);
  }

  void _handleMessage(dynamic message) async {
    final data = jsonDecode(message);

    // ===================== BID UPDATE =====================
    if (data['type'] == 'BID_UPDATE') {
      final bid = {
        "id": DateTime.now().millisecondsSinceEpoch,
        "auction_code": data['auctionCode'],
        "bidder_id": data['bidder_id'],
        "bidder_name": data['bidder_name'],
        "price": double.parse(data['bid_amount'].toString()),
        "store_image": jsonDecode(data['store_image']),
      };

      // 🔊 Play sound
      try {
        await _audioPlayer.play(AssetSource('sounds/bid_sound.mp3'));
      } catch (e) {
        print("Audio error: $e");
      }

      setState(() {
        widget.bids.insert(0, bid);
        _listKey.currentState?.insertItem(0);
        _updateLeaderboard();
      });
    }

    // ===================== AUCTION START =====================
    if (data['type'] == 'AUCTION_STARTED') {
      setState(() {
        serverEndTime = DateTime.parse(data['ended_at']).toUtc();
        auctionEnded = false;
      });
    }

    // ===================== AUCTION END =====================
    if (data['type'] == 'AUCTION_ENDED') {
      setState(() {
        auctionEnded = true;
      });
    }

    // ===================== LEADERBOARD =====================
    if (data['type'] == 'LEADERBOARD_UPDATE') {
      setState(() {
        leaderboard = data['leaders'];
      });
    }
  }

  // ===================== SEND BID =====================
  void sendBid() {
    if (auctionEnded) return;
    if (textController.text.isEmpty) return;

    channel?.sink.add(
      jsonEncode({
        "type": "NEW_BID",
        "auctionCode": widget.item['auction_code'],
        "bidder_id": widget.merchant.merchant_uid,
        "bidder_name": widget.merchant.business_name,
        "bid_amount": textController.text,
        "store_image": jsonEncode(widget.merchant.business_photo),
      }),
    );

    textController.clear();
  }

  void _updateLeaderboard() {
    Map<String, Map<String, dynamic>> temp = {};

    for (var bid in widget.bids) {
      final bidderId = bid['bidder_id'];
      if (!temp.containsKey(bidderId)) {
        temp[bidderId] = {
          'name': bid['bidder_name'],
          'amount': bid['price'],
          'total': 1,
        };
      } else {
        temp[bidderId]!['amount'] = (bid['price'] > temp[bidderId]!['amount']
            ? bid['price']
            : temp[bidderId]!['amount']);
        temp[bidderId]!['total'] += 1;
      }
    }

    leaderboard = temp.values.toList()
      ..sort(
        (a, b) => (b['amount'] as double).compareTo(a['amount'] as double),
      );
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
         backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "AUCTIONED ITEM",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
    
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? size.width * 0.15 : 12,
          vertical: 16,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Product Images with shadow effect
            Container(
              height: size.height * 0.23,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    children: getImages.map((image) {
                      int index = getImages.indexOf(image);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _mainImageIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          margin: EdgeInsets.symmetric(vertical: 6),
                          padding: EdgeInsets.all(
                            _mainImageIndex == index ? 4 : 0,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _mainImageIndex == index
                                ? [
                                    BoxShadow(
                                      color: Colors.deepPurple.withOpacity(0.5),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              image,
                              height: 40,
                              width: 40,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(getImages[_mainImageIndex]),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Product name
                Text(
                  '${widget.item['item_name']}',
                  style: TextStyle(
                    fontSize: 16,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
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
                  'Total Bids:${widget.bids.length}',
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
            /*ProductInfo(
              title: widget.item['item_name'],
              auctionPrice: double.parse(widget.item['auctionPrice']),
              description: widget.item['description'],
              rating: 500,
              quantity: 1,
              numOfReviews: 500,
              isAvailable: true,
              color: widget.item['color'],
              size: widget.item['size'],
            ),*/
            if (serverEndTime != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: AuctionCountdown(serverEndTime: serverEndTime!),
              ),
            AuctionCountdown(
              serverEndTime: DateTime.parse(widget.item['ended_at']),
            ),

            if (leaderboard.isNotEmpty)
              AuctionLeaderboard(leaders: leaderboard),

            Expanded(
              child: AnimatedList(
                controller: scrollController,
                key: _listKey,
                initialItemCount: widget.bids.length,
                itemBuilder: (context, index, animation) {
                  final bid = widget.bids[index];
                  return SizeTransition(
                    sizeFactor: animation,
                    child: BidCard(
                      bid: bid,
                      item: widget.item,
                      vender: widget.merchant,
                      auctioner_id: widget.item['auctioner_id'],
                    ),
                  );
                },
              ),
            ),

            // _buildInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              enabled: !auctionEnded,
              controller: textController,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => sendBid(),
              decoration: const InputDecoration(
                hintText: "Enter bid amount",
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.deepPurple),
            onPressed: auctionEnded ? null : sendBid,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    channel?.sink.close();
    _audioPlayer.dispose();
    super.dispose();
  }
}
