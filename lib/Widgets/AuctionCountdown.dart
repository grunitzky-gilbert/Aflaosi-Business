import 'dart:async';
import 'package:flutter/material.dart';

class AuctionCountdown extends StatefulWidget {
  final DateTime serverEndTime;

  const AuctionCountdown({super.key, required this.serverEndTime});

  @override
  State<AuctionCountdown> createState() => _AuctionCountdownState();
}

class _AuctionCountdownState extends State<AuctionCountdown> {
  late Timer timer;
  Duration remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => _sync());
  }

  void _sync() {
    setState(() {
      remaining = widget.serverEndTime.difference(DateTime.now().toUtc());
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (remaining.isNegative) {
      return _badge("Auction Ended", Colors.red);
    }

    return _badge(
      "Remaining Time: ${(remaining.inHours).toString().padLeft(2, '0')} hr:"
      " ${(remaining.inMinutes % 60).toString().padLeft(2, '0')} mins:"
      " ${(remaining.inSeconds % 60).toString().padLeft(2, '0')} sec",
      Colors.deepPurple,
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
        color: color.withOpacity(.1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
