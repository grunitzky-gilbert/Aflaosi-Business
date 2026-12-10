import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/ItemCard.dart';
import 'package:business/Widgets/images_widget.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/Widgets/product_info.dart';
import 'package:business/constants/categories.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/Home Screens/BidScreen.dart';

class AuctionCenterScreen extends StatefulWidget {
  final merchant_model merchant;
  const AuctionCenterScreen({super.key, required this.merchant});

  @override
  AuctionCenterScreenState createState() => AuctionCenterScreenState();
}

class AuctionCenterScreenState extends State<AuctionCenterScreen>
    with SingleTickerProviderStateMixin {
  final List<dynamic> _item = [];
  bool _isLoading = true;
  int _currentProductPage = 1;
  final int _productsPerPage = 20;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  
  final call_api callCenter = call_api();
  final categories_model mCategories = categories_model();
  final _isController = ScrollController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    loadAllData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _isController.dispose();
    super.dispose();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await getItem();
    } catch (e) {
      debugPrint("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // FIX 1: Isolated bids state locally to prevent data bleeding between distinct item detail selections
  Future<List<Map<String, dynamic>>> fetchBidsForItem(String auctionCode) async {
    List<Map<String, dynamic>> localBids = [];
    try {
      Map<String, dynamic> value = await callCenter.getBid(
        auctionCode,
        widget.merchant.authorization,
      );

      if (value['message'] == "Bids retrieved" && value['data'] != null) {
        List<dynamic> data = value['data'];
        for (var bid in data.reversed) {
          localBids.add({
            "id": bid['id'],
            "auction_code": bid['auction_code'],
            "bidder_id": bid['bidder_uid'],
            "bidder_name": bid['bidder_name'],
            "price": double.parse(bid['price'].toString()),
            "store_image": jsonDecode(bid['store_image']),
          });
        }
      }
    } catch (e) {
      debugPrint("Error retrieving item bids: $e");
    }
    return localBids;
  }

  Future<void> getItem() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    try {
      Map<String, dynamic> value = await callCenter.getAllReverseAuction(
        widget.merchant.authorization,
        _currentProductPage,
        _productsPerPage,
      );

      if (value['message'] == "Auction Item retrieved" && value['data'] != null) {
        List data = value['data'];
        setState(() {
          _item.addAll(data.cast<Map<String, dynamic>>());
          _currentProductPage++;
          // FIX 2: Dynamic pagination checking stops requests when items run thin
       if (data.length < _productsPerPage) _hasMoreProducts = false;
          _isFetchingMoreProducts = false;
        
        
        });
        _animationController.forward();
      } else {
        setState(() {
          _hasMoreProducts = false;
          _isFetchingMoreProducts = false;
        });
      }
    } catch (e) {
      setState(() => _isFetchingMoreProducts = false);
      debugPrint("Error pulling data from stream: $e");
    }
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
          "ONGOING AUCTION",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                if (!_isFetchingMoreProducts &&
                    _hasMoreProducts &&
                    scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
                  getItem();
                }
                return false;
              },
              child: _isLoading
                  ?  LoadingView()
                  : _item.isEmpty
                      ? const Center(
                          child: Text(
                            'No ongoing auctioned item found',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: size.width > 1200 ? size.width * 0.1 : 12,
                            vertical: 12,
                          ),
                          child: SizedBox(
                            width: size.width > 1200 ? size.width * 0.8 : size.width,
                            child: Scrollbar(
                              thumbVisibility: true,
                              controller: _isController,
                              child: GridView.builder(
                                controller: _isController,
                                shrinkWrap: true,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: size.width > 1500
                                      ? 4
                                      : size.width <= 1500 && size.width > 1000
                                          ? 3
                                          : 2,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  mainAxisExtent: 440,
                                ),
                                itemCount: _item.length,
                                itemBuilder: (context, index) {
                                  final currentItem = _item[index];
                                  bool isNew = index >= _item.length - 4;

                                  return FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: kIsWeb
                                        ? MouseRegion(
                                            cursor: SystemMouseCursors.click,
                                            child: _buildAuctionItemCard(currentItem, isNew, size),
                                          )
                                        : _buildAuctionItemCard(currentItem, isNew, size),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  // FIX 3: Extracted Card Design Tree into a single clean reusable element
  Widget _buildAuctionItemCard(Map<String, dynamic> currentItem, bool isNew, Size size) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isNew ? Border.all(color: Colors.deepPurple, width: 2) : null,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          // Fetch targeted bids asynchronously into isolated runtime blocks
          List<Map<String, dynamic>> activeBids = await fetchBidsForItem(currentItem['auction_code']);
          
          Get.to(() => BidScreen(
                item: currentItem,
                merchant: widget.merchant,
                bids: activeBids,
              ));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: size.height * 0.25,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: ImageAnimation(
                  imageUrls: [
                    base64Decode(currentItem['produc_front_images'] ?? ''),
                    base64Decode(currentItem['produc_back_images'] ?? ''),
                    base64Decode(currentItem['produc_side_images'] ?? ''),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ProductInfo(
                title: currentItem['item_name'] ?? 'N/A',
                auctionPrice: double.tryParse(currentItem['auctionPrice']?.toString() ?? '0.0') ?? 0.0,
                description: currentItem['description'] ?? '',
                rating: 500,
                quantity: 1,
                numOfReviews: 500,
                isAvailable: true,
                color: currentItem['color'],
                size: currentItem['size'],
              ),
            ),
          ],
        ),
      ),
    );
  }
}