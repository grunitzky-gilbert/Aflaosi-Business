import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:business/Widgets/AuctionCountdown.dart';
import 'package:business/Widgets/AuctionLeaderboard.dart';
import 'package:business/services/api_calls.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:business/Widgets/bidCards.dart';
import 'package:business/models/user_merchart.dart';

class BidScreen extends StatefulWidget {
  final merchant_model merchant;
  final Map<String, dynamic> item;
  final List<Map<String, dynamic>> bids;

  const BidScreen({
    super.key,
    required this.item,
    required this.merchant,
    required this.bids,
  });

  @override
  State<BidScreen> createState() => _BidScreenState();
}

class _BidScreenState extends State<BidScreen> {
  // Optimized & private controllers to avoid memory leaks
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Local state to prevent mutating parent widget parameters directly
  late List<Map<String, dynamic>> _localBids;

  WebSocketChannel? channel;
  bool auctionEnded = false;
  DateTime? serverEndTime;
  List<dynamic> leaderboard = [];
  String? _inputError; // Handles inline real-time error feedback

  final String wsUrlWeb = "ws://aflaosi.com/api/wss/reverse";
  final String wsUrlMobile = "ws://aflaosi.com/api/wss/reverse";
  final call_api callCenter = call_api();

  List<Uint8List> getImages = [];
  int _mainImageIndex = 0;

  @override
  void initState() {
    super.initState();

    // Copy parent parameters securely into state initialization
    _localBids = List<Map<String, dynamic>>.from(widget.bids);

    getImages = [
      base64Decode(widget.item['produc_front_images'] ?? ''),
      base64Decode(widget.item['produc_back_images'] ?? ''),
      base64Decode(widget.item['produc_side_images'] ?? ''),
    ];

    _updateLeaderboard();
    _connectWebSocket();
  }

  // ===================== WEBSOCKET CONNECTION =====================
  void _connectWebSocket() {
    final url = kIsWeb ? wsUrlWeb : wsUrlMobile;
    try {
      channel = WebSocketChannel.connect(Uri.parse(url));
      channel!.sink.add(
        jsonEncode({
          "type": "JOIN_AUCTION",
          "auction_code": widget.item['auction_code'],
        }),
      );
      channel!.stream.listen(
        _handleMessage,
        onError: (err) => debugPrint("WS Error: $err"),
      );
    } catch (e) {
      debugPrint("WebSocket failed to establish stream: $e");
    }
  }

  void _handleMessage(dynamic message) async {
    final data = jsonDecode(message);

    // New bid received from socket stream
    if (data['type'] == 'BID_UPDATE') {
      final bid = {
        "id": DateTime.now().millisecondsSinceEpoch,
        "auction_code": data['auctionCode'],
        "bidder_id": data['bidder_id'],
        "bidder_name": data['bidder_name'],
        "price": double.parse(data['bid_amount'].toString()),
        "store_image": jsonDecode(data['store_image']),
      };

      try {
        await _audioPlayer.play(AssetSource('sounds/bid_sound.mp3'));
      } catch (e) {
        debugPrint("Audio warning: $e");
      }

      setState(() {
        _localBids.insert(0, bid);
        _listKey.currentState?.insertItem(0);
        _updateLeaderboard();
      });
    }

    if (data['type'] == 'AUCTION_STARTED') {
      setState(() {
        serverEndTime = DateTime.parse(data['ended_at']).toUtc();
        auctionEnded = false;
      });
    }

    if (data['type'] == 'AUCTION_ENDED') {
      setState(() {
        auctionEnded = true;
      });
    }

    if (data['type'] == 'LEADERBOARD_UPDATE') {
      setState(() {
        leaderboard = data['leaders'];
      });
    }
  }

  // ===================== VALIDATION & SUBMISSION =====================
  void sendBid() {
    if (auctionEnded || _textController.text.isEmpty || _inputError != null)
      return;

    // 1. Double check value safely
    final double? enteredBid = double.tryParse(_textController.text);
    if (enteredBid == null || enteredBid <= 0) {
      Get.snackbar(
        "Invalid Amount",
        "Please enter a valid price proposal greater than 0.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
      );
      return;
    }

    // 2. Enforce Buyer Maximum Budget Limit
    final double targetPrice =
        double.tryParse(widget.item['auctionPrice']?.toString() ?? '0.0') ??
        0.0;
    if (enteredBid > targetPrice) {
      Get.snackbar(
        "Bid Too High",
        "Your offer exceeds the buyer's absolute budget ceiling of GHS ${targetPrice.toStringAsFixed(2)}.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade900,
        colorText: Colors.white,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
      );
      return;
    }

    // 3. Competitive Check: Must beat the current lowest offer in the market
    if (leaderboard.isNotEmpty) {
      final double currentLowestBid = leaderboard.first['amount'] as double;
      if (enteredBid >= currentLowestBid) {
        Get.snackbar(
          "Not Competitive",
          "A lower offer of GHS ${currentLowestBid.toStringAsFixed(2)} already exists. Drop your price to take the lead!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blueGrey.shade800,
          colorText: Colors.white,
        );
        return;
      }
    }

    // 4. Pass validation checks successfully, send out payload
    channel?.sink.add(
      jsonEncode({
        "type": "NEW_BID",
        "auctionCode": widget.item['auction_code'],
        "bidder_id": widget.merchant.merchant_uid,
        "bidder_name": widget.merchant.business_name,
        "bid_amount": enteredBid.toString(),
        "store_image": jsonEncode(widget.merchant.business_photo),
      }),
    );

    _textController.clear();
    setState(() => _inputError = null);
  }

  // ===================== REVERSE AUCTION LOGIC =====================
  void _updateLeaderboard() {
    Map<String, Map<String, dynamic>> temp = {};

    for (var bid in _localBids) {
      final bidderId = bid['bidder_id'];
      double bidPrice = bid['price'];

      if (!temp.containsKey(bidderId)) {
        temp[bidderId] = {
          'name': bid['bidder_name'],
          'amount': bidPrice,
          'total': 1,
        };
      } else {
        // REVERSE AUCTION RULE: Track the LOWEST price proposal sent by the merchant
        if (bidPrice < temp[bidderId]!['amount']) {
          temp[bidderId]!['amount'] = bidPrice;
        }
        temp[bidderId]!['total'] += 1;
      }
    }

    // Sort ASCENDING: Smallest price quote sits at index 0 (Winner)
    leaderboard = temp.values.toList()
      ..sort(
        (a, b) => (a['amount'] as double).compareTo(b['amount'] as double),
      );
  }

  // ===================== UI RENDERING =====================
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    // Unified countdown parameters tracking
    final DateTime runtimeEndTime =
        serverEndTime ??
        DateTime.parse(widget.item['ended_at'] ?? DateTime.now().toString());

    return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "BIDDING CENTER",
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
          children: [
            // Gallery Selector Row View Layout
            SizedBox(
              height: size.height * 0.30,
              child: Row(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(getImages.length, (index) {
                      final imageBytes = getImages[index];
                      bool isSelected = _mainImageIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _mainImageIndex = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.deepPurple
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.memory(
                              imageBytes,
                              height: 45,
                              width: 45,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        getImages[_mainImageIndex],
                        fit: BoxFit.cover,
                        height: double.infinity,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.item['item_name'] ?? 'Unknown Item',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                Text(
                  'Status: ${widget.item['status'] ?? 'pending'}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Target Budget: GHS ${widget.item['auctionPrice']}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  'Total Proposals: ${_localBids.length}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Unified Countdown clock
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: AuctionCountdown(serverEndTime: runtimeEndTime),
            ),

            if (leaderboard.isNotEmpty)
              AuctionLeaderboard(leaders: leaderboard),

            const SizedBox(height: 8),
            Expanded(
              child: AnimatedList(
                key: _listKey,
                controller: _scrollController,
                initialItemCount: _localBids.length,
                itemBuilder: (context, index, animation) {
                  final bid = _localBids[index];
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

            // Render text input only if current user is a bidder, not the item owner
            if (widget.item['auctioner_id'] != widget.merchant.merchant_uid)
              _buildInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              enabled: !auctionEnded,
              controller: _textController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onSubmitted: (_) => sendBid(),
              onChanged: (value) {
                final double? val = double.tryParse(value);
                final double maxPrice =
                    double.tryParse(
                      widget.item['auctionPrice']?.toString() ?? '0',
                    ) ??
                    0;

                setState(() {
                  if (val != null && val > maxPrice) {
                    _inputError =
                        "Must be below GHS ${maxPrice.toStringAsFixed(2)}";
                  } else {
                    _inputError = null;
                  }
                });
              },
              decoration: InputDecoration(
                hintText: "Enter your price proposal...",
                errorText: _inputError,
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.deepPurple),
            onPressed: (auctionEnded || _inputError != null) ? null : sendBid,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Explicit clean-ups to preserve device lifecycle memory pools
    _textController.dispose();
    _scrollController.dispose();
    channel?.sink.close();
    _audioPlayer.dispose();
    super.dispose();
  }
}
