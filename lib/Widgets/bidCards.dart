import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';

class BidCard extends StatefulWidget {
  final Map<String, dynamic> bid;
  final Map<String, dynamic> item;
  final String auctioner_id;
  final merchant_model vender;

  const BidCard({
    super.key,
    required this.bid,
    required this.item,
    required this.vender,
    required this.auctioner_id,
  });

  @override
  State<BidCard> createState() => _BidCardState();
}

class _BidCardState extends State<BidCard> with SingleTickerProviderStateMixin {
  final call_api callCenter = call_api();

  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  bool get isAuctioneer => widget.auctioner_id == widget.vender.merchant_uid;

  /// ⭐ FROM BACKEND (REAL TIME)
  bool get isHighestBid => widget.bid['is_highest'] == true;

  /// 🥇 FROM BACKEND (FINAL)
  bool get isWinner => widget.bid['is_winner'] == true;

  bool get auctionEnded => widget.item['status'] == 'ended';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnim = Tween<double>(
      begin: 1,
      end: 1.06,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant BidCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    if (isHighestBid && !auctionEnded) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Uint8List imageBytes = callCenter.convertBufferToUint8List(
      widget.bid['store_image'],
    );

    return ScaleTransition(
      scale: isHighestBid ? _scaleAnim : const AlwaysStoppedAnimation(1),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        elevation: isHighestBid ? 9 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isHighestBid ? Colors.amber : Colors.transparent,
            width: 2,
          ),
        ),
        color: isHighestBid ? Colors.amber.withOpacity(0.07) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      imageBytes,
                      height: 50,
                      width: 50,
                      fit: BoxFit.cover,
                    ),
                  ),

                  /// 🥇 WINNER BADGE (ONLY AFTER END)
                  if (auctionEnded && isWinner)
                    Positioned(top: -6, right: -6, child: _winnerBadge()),
                ],
              ),

              const SizedBox(width: 12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.bid['bidder_name'],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Offer: GHS${widget.bid['price']}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isHighestBid
                          ? Colors.amber[800]
                          : Colors.deepPurple,
                    ),
                  ),

                  if (isHighestBid && !auctionEnded)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        '⭐ Highest Bid',
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  if (auctionEnded && isWinner)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        '🥇 Winner',
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),

              const Spacer(),

              /* if (isAuctioneer && !auctionEnded)
                SizedBox(
                  width: 50,
                  child: CartButtonAnn(
                    title: 'APPROVE',
                    press: () async {
                      await callCenter.updateBidStattus(
                        widget.bid['auction_code'],
                        widget.vender.authorization,
                      );
                    },
                  ),
                ),*/
            ],
          ),
        ),
      ),
    );
  }

  /// 🥇 Animated Winner Badge
  Widget _winnerBadge() {
    return AnimatedScale(
      scale: 1.25,
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.amber,
        ),
        child: const Icon(Icons.emoji_events, color: Colors.white, size: 20),
      ),
    );
  }
}
