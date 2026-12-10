import 'package:badges/badges.dart';
import 'package:business/Widgets/images_widget.dart';
import 'package:business/bookings/SellerApprovalScreen.dart';
import 'package:business/bookings/upcomingInspection.dart';
import 'package:business/services/api_calls.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:business/models/user_merchart.dart';
import 'package:badges/badges.dart' as thBadge;

class PendingBookingsScreen extends StatefulWidget {
  final merchant_model vender;

  const PendingBookingsScreen({super.key, required this.vender});

  @override
  State<PendingBookingsScreen> createState() => _PendingBookingsScreenState();
}

class _PendingBookingsScreenState extends State<PendingBookingsScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  List<dynamic> _bookings = [];

  call_api call = call_api();
  int _currentProductPage = 1;
  int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  final _scrollController = ScrollController();
  int _selectedIndex = 1;
  List<dynamic> myBookingsList = [];

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    loadAllData();
    getMyBookings();
  }

  @override
  void dispose() {
      _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  getMyBookings() async {
    Map<String, dynamic> value = await call.getBookingByMerchantUid_TWO(
      widget.vender.merchant_uid,
      widget.vender.authorization,
      _productsPerPage,
      _currentProductPage,
    );
    if (value['message'] == 'Booking Retrieved') {
      setState(() {
        myBookingsList = value['data'];
      });
    }
  }

  Future<void> loadAllData() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    try {
      await Future.wait<void>([getAllBooking()]);
      setState(() {
        _currentProductPage++;
        _hasMoreProducts = true;
        _isFetchingMoreProducts = false;
        _isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      print("Error loading data: $e");
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  Future<void> getAllBooking() async {
    Map<String, dynamic> value = await call.getBookingByMerchantUid(
      widget.vender.merchant_uid,
      widget.vender.authorization,
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == 'Booking Retrieved') {
      setState(() {
        _bookings.addAll(value['data']);
      });
    }
  }

  Future<void> _goToApprovalScreen(Map<String, dynamic> booking) async {
    Get.to(() => SellerApprovalScreen(vender: widget.vender, book: booking));
  }

  Widget _buildAnimatedCard(int index, Map<String, dynamic> booking) {
    final Animation<double> animation = Tween<double>(begin: 50, end: 0)
        .animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(
              (index / _bookings.length),
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        );

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, animation.value),
          child: Opacity(opacity: _animationController.value, child: child),
        );
      },
      child: Card(
        elevation: 6,
        shadowColor: Colors.deepPurple.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 180,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: ImageAnimation(
                  imageUrls: [
                    base64Decode(booking['produc_front_images']),
                    base64Decode(booking['produc_back_images']),
                    base64Decode(booking['produc_side_images']),
                  ],
                ),
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: const Icon(Icons.shopping_bag, color: Colors.deepPurple),
              title: Text(
                booking['item_name'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Buyer: ${booking['contact_person_name']}'),
                  Text('Date: ${booking['bookedDate']}'),
                  const Text('Wait for our agent call'),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.deepPurple),
                onPressed: () => _goToApprovalScreen(booking),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
       backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "PENDING INSPECTIONS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
         actions: [
          thBadge.Badge(
            position: BadgePosition.topEnd(top: 15, end: 10),
            badgeContent: Text(
              "${myBookingsList.length}",
              style: const TextStyle(color: Colors.white),
            ),
            child: IconButton(
              icon: const Icon(Icons.bookmarks, color: Colors.black),
              onPressed: () => Get.to(() => myBookings(vender: widget.vender)),
            ),
          ),
        ],
        
      ),

      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? size.width * 0.1 : 12,
          vertical: 12,
        ),
        child: Column(
          children: [
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scrollInfo) {
                  if (!_isFetchingMoreProducts &&
                      _hasMoreProducts &&
                      scrollInfo.metrics.pixels ==
                          scrollInfo.metrics.maxScrollExtent) {
                    loadAllData();
                  }
                  return false;
                },
                child: Scrollbar(
                  thumbVisibility: true,
                  controller: _scrollController,
                  thickness: 6,
                  radius: const Radius.circular(12),
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Colors.deepPurple,
                          ),
                        )
                      : _bookings.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.pending_actions,
                                size: 60,
                                color: Colors.deepPurple,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "No pending bookings",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(8),
                          itemCount: _bookings.length,
                          itemBuilder: (context, index) {
                            return _buildAnimatedCard(index, _bookings[index]);
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
