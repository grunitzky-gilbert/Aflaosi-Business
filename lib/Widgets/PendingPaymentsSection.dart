import 'dart:async';
import 'package:business/Home%20Screens/paystack_payment_screen.dart';
import 'package:business/models/user_merchart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PendingPaymentsSection extends StatelessWidget {
  final List<dynamic> pendingOrders;
  final String authorizationToken;
  final merchant_model user;

  const PendingPaymentsSection({
    super.key,
    required this.pendingOrders,
    required this.authorizationToken,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    if (pendingOrders.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                "ACTION REQUIRED",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "${pendingOrders.length}",
                  style: TextStyle(
                    color: Colors.red.shade800,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pendingOrders.length,
          itemBuilder: (context, index) {
            return PendingPaymentCard(order: pendingOrders[index], user: user);
          },
        ),
      ],
    );
  }
}

class PendingPaymentCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final merchant_model user;

  const PendingPaymentCard({
    super.key,
    required this.order,
    required this.user,
  });

  @override
  State<PendingPaymentCard> createState() => _PendingPaymentCardState();
}

class _PendingPaymentCardState extends State<PendingPaymentCard> {
  Timer? _timer;
  Duration _timeRemaining = Duration.zero;
  bool _isExpired = false;

  @override
  void initState() {
    super.initState();
    _calculateTimeRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _calculateTimeRemaining();
    });
  }

  void _calculateTimeRemaining() {
    if (widget.order['deadline'] == null) return;

    DateTime deadline = DateTime.parse(
      widget.order['deadline'].toString(),
    ).toLocal();
    DateTime now = DateTime.now();

    if (now.isAfter(deadline)) {
      setState(() {
        _timeRemaining = Duration.zero;
        _isExpired = true;
        _timer?.cancel();
      });
    } else {
      setState(() {
        _timeRemaining = deadline.difference(now);
      });
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    if (_isExpired)
      return const SizedBox.shrink(); // Hide if expired automatically

    bool isUrgent = _timeRemaining.inHours < 12;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isUrgent
              ? Colors.red.shade300
              : Colors.deepPurple.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // 🚨 TOP SECTION: COUNTDOWN TICKER & SCARCITY STATUS
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: isUrgent
                  ? Colors.red.shade50
                  : Colors.deepPurple.withOpacity(0.05),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.hourglass_top_rounded,
                        size: 16,
                        color: isUrgent
                            ? Colors.red.shade700
                            : Colors.deepPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isUrgent
                            ? "CRITICAL DEADLINE CLOSING"
                            : "TIME REMAINING TO SECURE",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isUrgent
                              ? Colors.red.shade700
                              : Colors.deepPurple,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _formatDuration(_timeRemaining),
                    style: TextStyle(
                      fontFamily:
                          'Courier', // Keeps digits stable during live tick
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isUrgent ? Colors.red.shade700 : Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ITEM INFO & VALUE
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "6% Service Fee charge for ${widget.order['booking_id']}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${widget.order['item_name']}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              "Agent ${widget.order['agent_name']}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: const [
                                Icon(
                                  Icons.shield_outlined,
                                  size: 14,
                                  color: Colors.green,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "Protected by Aflaosi Escrow",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "Amount Paid Offline",
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            "GHS ${widget.order['amount']}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "Our Service Fee",
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            "GHS ${widget.order['serviceFee']}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: Colors.black12),
                  ),

                  // ⚠️ DETERRING PENALTY NOTICE
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.report_problem_rounded,
                        color: Colors.amber.shade800,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "Warning: Failure to complete the service fee payment within the timeframe will result in an automatic -15 reduction to your Trust Score and prompt account suspension.",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 💳 PAYNOW ACTION BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Get.offAll(
                          () => PaystackPaymentScreen(
                            seller_uid: widget.order['seller_uid'],
                            seller_name: widget.order['seller_name'],
                            agent_name: widget.order['agent_name'],
                            agent_uid: widget.order['agent_uid'],
                            serviceFee: widget.order['serviceFee'],
                            booking_id: widget.order['booking_id'],
                            merchant: widget.user,
                          ),
                        );
                      },
                      icon: const Icon(Icons.lock_outline_rounded, size: 18),
                      label: Text(
                        "Pay Service Fee GHS${widget.order['serviceFee']}",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
