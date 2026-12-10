import 'package:flutter/material.dart';

class AuctionLeaderboard extends StatelessWidget {
  final List leaders;

  const AuctionLeaderboard({
    super.key,
    required this.leaders,
  });

  @override
  Widget build(BuildContext context) {
    if (leaders.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "🏆 Leaderboard",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 2),

            /// HORIZONTAL SCROLL
            SizedBox(
              height: 86,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: leaders.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final leader = leaders[index];
                  final isTop = index == 0;

                  return _LeaderboardItem(
                    rank: index + 1,
                    name: leader['name'],
                    totalBids: leader['total'],
                    amount: leader['amount'],
                    highlight: isTop,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------------- LEADER ITEM CARD ---------------- */

class _LeaderboardItem extends StatelessWidget {
  final int rank;
  final String name;
  final int totalBids;
  final double amount;
  final bool highlight;

  const _LeaderboardItem({
    required this.rank,
    required this.name,
    required this.totalBids,
    required this.amount,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: highlight
            ? LinearGradient(
                colors: [Colors.amber.shade400, Colors.orange.shade600],
              )
            : null,
        color: highlight ? null : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: highlight
                ? Colors.orange.withOpacity(.4)
                : Colors.black12,
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor:
                    highlight ? Colors.white : Colors.grey.shade300,
                child: Text(
                  "$rank",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: highlight ? Colors.orange : Colors.black,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: highlight ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 2),

          Text(
            "$totalBids bids",
            style: TextStyle(
              fontSize: 12,
              color: highlight ? Colors.white70 : Colors.black54,
            ),
          ),

          Text(
            "GHS${amount.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: highlight ? Colors.white : Colors.deepPurple,
            ),
          ),
        ],
      ),
    );
  }
}
