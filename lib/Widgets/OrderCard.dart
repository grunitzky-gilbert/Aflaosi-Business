import 'dart:convert';
import 'package:business/constants/categories.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'package:business/models/user_model.dart';
import 'package:business/followerAndChat/chat_screen.dart';
import 'package:intl/intl.dart';

class OrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final merchant_model vendor;
  const OrderCard({super.key, required this.order, required this.vendor});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard>
    with SingleTickerProviderStateMixin {
  final call_api callCenter = call_api();
  Map<String, dynamic> deliveryAddress = {};
  Map<String, dynamic> deliveryAddressFallback = {};
  user_model? buyer;
  bool _isLoading = true;
  bool _isHovered = false;
  late AnimationController _animationController;

  final categories_model mCategories = categories_model();
  int deliveryFee = 0;

  @override
  void initState() {
    super.initState();
    loadAllData(widget.order['reference'], widget.order['user_id']);

    double subTotal = (widget.order['subTotal'] ?? 0).toDouble();
    setState(() {
      deliveryFee = ((8 / 100) * subTotal).round();
    });

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadAllData(String orderID, String userUid) async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getOrderDeliveryUserxx(orderID, userUid),
        getOrderDeliveryUserOO(userUid),
        getBuyerx(userUid),
      ]);
    } catch (e) {
      debugPrint("Error loading order data: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> getBuyerx(String userId) async {
    final valueme = await callCenter.getBuyer(
      userId,
      widget.vendor.authorization,
    );

    if (valueme['message'] == "Retrieved" && mounted) {
      setState(() {
        buyer = user_model.fromJson(valueme['data'][0]);
      });
    }
  }

  Future<void> getOrderDeliveryUserxx(String orderID, String userUid) async {
    Map<String, dynamic> value = await callCenter.getOrderDeliveryAddress(
      orderID,
      widget.vendor.authorization,
    );
    if (value['message'] == "Retrieved" &&
        value['data'].isNotEmpty &&
        mounted) {
      setState(() {
        deliveryAddress = value['data'][0];
      });
    }
  }

  Future<void> getOrderDeliveryUserOO(String userUid) async {
    Map<String, dynamic> value = await callCenter.getOrderDeliveryUserrr(
      userUid,
      widget.vendor.authorization,
    );
    if (value['message'] == "Retrieved!" &&
        value['data'].isNotEmpty &&
        mounted) {
      setState(() {
        deliveryAddressFallback = value['data'][0];
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.amber.shade800;
      case "accepted":
        return Colors.blue.shade700;
      case "delivering":
        return Colors.purple.shade700;
      case "delivered":
        return Colors.green.shade700;
      case "cancelled":
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.amber.shade50;
      case "accepted":
        return Colors.blue.shade50;
      case "delivering":
        return Colors.purple.shade50;
      case "delivered":
        return Colors.green.shade50;
      case "cancelled":
        return Colors.red.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.order['status']?.toString() ?? 'pending';
    final double subTotal = (widget.order['subTotal'] ?? 0).toDouble();
    final double totalPaid = subTotal + (0.10 * subTotal);
    final double escrowFee = totalPaid * 0.06;
    final double payable = totalPaid - escrowFee;

    final String recipientName =
        deliveryAddress['user_name'] ??
        deliveryAddressFallback['user_name'] ??
        'Customer';
    final String fullAddress =
        "${deliveryAddress['address'] ?? deliveryAddressFallback['address'] ?? ''}, "
        "${deliveryAddress['city'] ?? deliveryAddressFallback['city'] ?? ''}, "
        "${deliveryAddress['country'] ?? deliveryAddressFallback['country'] ?? ''}";
    final String phone =
        "${deliveryAddress['countryCode'] ?? deliveryAddressFallback['countryCode'] ?? ''}"
        "${deliveryAddress['phone'] ?? deliveryAddressFallback['phone'] ?? ''}";

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isHovered ? 0.08 : 0.04),
              blurRadius: _isHovered ? 12 : 6,
              offset: Offset(0, _isHovered ? 6 : 2),
            ),
          ],
          border: Border.all(
            color: _isHovered
                ? Colors.deepPurple.withOpacity(0.5)
                : Colors.grey.shade200,
            width: 1.2,
          ),
        ),
        child: _isLoading
            ? const Padding(
                padding: EdgeInsets.all(40.0),
                child: Center(
                  child: CircularProgressIndicator(color: Colors.deepPurple),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. HEADER SECTION
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ORDER #${widget.order['reference']}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 12,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('MMM dd, yyyy').format(
                                    DateTime.parse(
                                      widget.order['date'].toString(),
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusBgColor(status),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _getStatusColor(status).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(status),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Colors.black12),
                    const SizedBox(height: 12),

                    // 2. ORDER ITEMS LIST
                    Column(
                      children: List.generate(
                        (widget.order['items'] as List).length,
                        (index) {
                          final e = widget.order['items'][index];
                          final animation =
                              Tween<Offset>(
                                begin: const Offset(0.05, 0),
                                end: Offset.zero,
                              ).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Interval(
                                    (index / widget.order['items'].length),
                                    1.0,
                                    curve: Curves.easeOut,
                                  ),
                                ),
                              );

                          return SlideTransition(
                            position: animation,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(
                                      base64Decode(e['produc_front_images']),
                                      width: 55,
                                      height: 55,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 55,
                                        height: 55,
                                        color: Colors.grey.shade200,
                                        child: const Icon(
                                          Icons.image,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e['product_name'] ?? 'Product',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            if (e['color'] != null &&
                                                e['color']
                                                    .toString()
                                                    .isNotEmpty)
                                              _buildAttributeTag(
                                                'Color: ${e['color']}',
                                              ),
                                            if (e['size'] != null &&
                                                e['size'].toString().isNotEmpty)
                                              _buildAttributeTag(
                                                'Size: ${e['size']}',
                                              ),
                                            _buildAttributeTag(
                                              'Qty: ${e['product_quantity']}',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'GHS ${(e['product_price'] * e['product_quantity']).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 8),

                    // 3. SHIPPING ADDRESS CARD
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade50.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: Colors.deepPurple,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recipientName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  fullAddress,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade700,
                                    height: 1.3,
                                  ),
                                ),
                                if (phone.trim().isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Contact: $phone',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 4. FINANCIAL SUMMARY RECEIPT
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.deepPurple.withOpacity(0.1),
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildSummaryRow(
                            'Subtotal',
                            'GHS ${subTotal.toStringAsFixed(2)}',
                          ),
                          const SizedBox(height: 4),
                          _buildSummaryRow(
                            'Delivery Fee',
                            'GHS ${deliveryFee.toStringAsFixed(2)}',
                          ),
                          const SizedBox(height: 4),
                          _buildSummaryRow(
                            'Platform/Escrow Fee (6%)',
                            '- GHS ${escrowFee.toStringAsFixed(2)}',
                            isDeduction: true,
                          ),
                          const Divider(height: 16, color: Colors.black12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Merchant Payable',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                'GHS ${payable.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 5. ACTION BUTTONS FOOTER
                    _buildActionFooter(status),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildAttributeTag(String label) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: Colors.grey.shade800,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isDeduction = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDeduction ? Colors.red.shade700 : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildActionFooter(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _cancelOrder,
                child: const Text(
                  'CANCEL ORDER',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _acceptOrder,
                child: const Text(
                  'ACCEPT ORDER',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );

      case 'accepted':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Has the package been dispatched?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green.shade700,
                      side: BorderSide(color: Colors.green.shade700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.chat, size: 16),
                    label: const Text('WHATSAPP'),
                    onPressed: _openWhatsApp,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _markAsDelivering,
                    child: const Text(
                      'DISPATCHED',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      case 'delivering':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Has the buyer received the package?',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.deepPurple,
                      side: const BorderSide(color: Colors.deepPurple),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.message_outlined, size: 16),
                    label: const Text('CHAT'),
                    onPressed: _openInAppChat,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _markAsDelivered,
                    child: const Text(
                      'DELIVERED',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  // --- Helper API Action Handlers ---

  void _cancelOrder() {
    callCenter
        .updateOrderStatus(
          widget.order['reference'],
          widget.vendor.merchant_uid,
          'Cancelled',
          widget.vendor.authorization,
          widget.order['parentOrderId'],
        )
        .then((value) {
          if (value['message'] == "Update successfully make") {
            widget.order['status'] = "Cancelled";
            if (buyer != null) {
              callCenter.notify(buyer!.token, "ORDER_CANCELLED", {
                "peerId": buyer!.user_uid,
                "peerNickname": widget.vendor.business_name,
                "senderId": widget.vendor.merchant_uid,
                "click_action": 'FLUTTER_NOTIFICATION_CLICK',
              }, widget.vendor.authorization);
            }
            customSnackBar("Order Cancelled", "Order updated", Palette.success);
            loadAllData(widget.order['reference'], widget.order['user_id']);
          } else {
            customSnackBar("Error", value['message'], Palette.error);
          }
        });
  }

  void _acceptOrder() {
    callCenter
        .updateOrderStatus(
          widget.order['reference'],
          widget.vendor.merchant_uid,
          "accepted",
          widget.vendor.authorization,
          "${widget.order['parentOrderId']}",
        )
        .then((value) {
          if (value['message'] == "Update successfully make") {
            widget.order['status'] = "accepted";
            if (buyer != null) {
              callCenter.notify(buyer!.token, "ORDER_ACCEPTED", {
                "peerId": buyer!.user_uid,
                "peerNickname": widget.vendor.business_name,
                "senderId": widget.vendor.merchant_uid,
                "click_action": 'FLUTTER_NOTIFICATION_CLICK',
              }, widget.vendor.authorization);
            }
            customSnackBar("Order Accepted", "Order updated", Palette.success);
            loadAllData(widget.order['reference'], widget.order['user_id']);
          } else {
            customSnackBar("Error", value['message'], Palette.error);
          }
        });
  }

  void _markAsDelivering() {
    callCenter
        .updateOrderStatus(
          widget.order['reference'],
          widget.vendor.merchant_uid,
          'delivering',
          widget.vendor.authorization,
          "${widget.order['parentOrderId']}",
        )
        .then((value) {
          if (value['message'] == "Update successfully make") {
            widget.order['status'] = "delivering";
            if (buyer != null) {
              callCenter.notify(buyer!.token, "ORDER_SHIPPED", {
                "peerId": buyer!.user_uid,
                "peerNickname": widget.vendor.business_name,
                "senderId": widget.vendor.merchant_uid,
                "click_action": 'FLUTTER_NOTIFICATION_CLICK',
              }, widget.vendor.authorization);
            }
            customSnackBar("Order Shipped", "Order updated", Palette.success);
            loadAllData(widget.order['reference'], widget.order['user_id']);
          } else {
            customSnackBar("Error", value['message'], Palette.error);
          }
        });
  }

  void _markAsDelivered() {
    callCenter
        .updateOrderStatus(
          widget.order['reference'],
          widget.vendor.merchant_uid,
          'delivered',
          widget.vendor.authorization,
          "${widget.order['parentOrderId']}",
        )
        .then((value) {
          if (value['message'] == "Update successfully make") {
            widget.order['status'] = "delivered";
            if (buyer != null) {
              callCenter.notify(buyer!.token, "ORDER_DELIVERED", {
                "peerId": buyer!.user_uid,
                "peerNickname": widget.vendor.business_name,
                "senderId": widget.vendor.merchant_uid,
                "click_action": 'FLUTTER_NOTIFICATION_CLICK',
              }, widget.vendor.authorization);
            }
            customSnackBar(
              "Order Delivered",
              "Order completed",
              Palette.success,
            );
            loadAllData(widget.order['reference'], widget.order['user_id']);
          } else {
            customSnackBar("Error", value['message'], Palette.error);
          }
        });
  }

  Future<void> _openWhatsApp() async {
    final countryCode =
        deliveryAddress['countryCode'] ??
        deliveryAddressFallback['countryCode'] ??
        '';
    final phone =
        deliveryAddress['phone'] ?? deliveryAddressFallback['phone'] ?? '';
    await launchUrl(
      Uri.parse(
        'https://wa.me/$countryCode$phone?text=Hi%20regarding%20your%20order%20%23${widget.order['reference']}',
      ),
    );
  }

  void _openInAppChat() {
    if (buyer == null) return;
    Get.to(
      () => PrivateChatPage(
        peerId: buyer!.user_uid,
        peerAvatar: callCenter.convertBufferToUint8List(buyer!.user_photo),
        peerNickname: buyer!.user_name,
        vendor: widget.vendor,
      ),
    );
  }
}
