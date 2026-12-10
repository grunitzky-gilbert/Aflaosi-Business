import 'package:business/constants/categories.dart';
import 'package:business/models/user_merchart.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:business/Widgets/ItemCard.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/Home Screens/myAuctionedItem.dart';

class myAuctionList extends StatefulWidget {
  final merchant_model merchant;
  myAuctionList({required this.merchant});

  @override
  myAuctionListState createState() =>
      myAuctionListState(merchant: this.merchant);
}

class myAuctionListState extends State<myAuctionList> {
  final merchant_model merchant;
  myAuctionListState({required this.merchant});

  List<dynamic> _item = [];
  bool _isLoading = true;
  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;

  call_api callCenter = new call_api();
  categories_model mCategories = new categories_model();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await getItem();
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> getItem() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.getBAuctions(
      merchant.authorization,
      merchant.merchant_uid,
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Auction Item retrieved") {
      List data = value['data'];
      setState(() {
        _item.addAll(data.cast<Map<String, dynamic>>());
        _currentProductPage++;
        _hasMoreProducts = data.length == _productsPerPage;
        _isFetchingMoreProducts = false;
      });
    } else {
      setState(() => _isFetchingMoreProducts = false);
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
          "MY AUCTIONED ITEMS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
     
      body: _isLoading
          ? LoadingView()
          : _item.isEmpty
          ? Center(
              child: Text(
                'No auctioned items found',
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
            )
          : Padding(
              padding: EdgeInsets.symmetric(
                horizontal: kIsWeb ? size.width * 0.1 : 12,
                vertical: 16,
              ),
              child: Scrollbar(
                thumbVisibility: true,
                controller: _scrollController,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (!_isFetchingMoreProducts &&
                        _hasMoreProducts &&
                        scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent) {
                      getItem();
                    }
                    return false;
                  },
                  child: GridView.builder(
                    controller: _scrollController,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: size.width > 1500
                          ? 4
                          : size.width <= 1500 && size.width > 1000
                          ? 3
                          : 2,
                      childAspectRatio: 0.2, // Adjust this magic number
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: size.width > 1500
                          ? 400
                          : size.width <= 1500 && size.width > 1000
                          ? 400
                          : 400,
                    ),
                    itemCount: _item.length,
                    itemBuilder: (context, index) {
                      return ItemCard(item: _item[index], merchant: merchant);
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
