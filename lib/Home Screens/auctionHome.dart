import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/constants/categories.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/Home Screens/auctionItem.dart';
import 'package:business/Home Screens/auction_center_screen.dart';
import 'package:business/Home Screens/myAuctionList.dart';

class auctionHome extends StatefulWidget {
  final merchant_model vendor;
  auctionHome({super.key, required this.vendor});

  @override
  State<auctionHome> createState() => _auctionHomeState(vendor: this.vendor);
}

class _auctionHomeState extends State<auctionHome> {
  final merchant_model vendor;
  _auctionHomeState({required this.vendor});
  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  String product_key = "fashion";
  call_api callCenter = new call_api();
  categories_model mCategories = new categories_model();
  List<Map<String, dynamic>> product_stream = [];

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => _isFetchingMoreProducts = true);
    try {
      await getPhone();
      await getLProducts(mCategories.sub_list_of_fashion);
      await getLProducts(mCategories.sub_list_of_Beauty_Health);
      await getLProducts(mCategories.sub_list_of_Home_Garden);
      await getLProducts(mCategories.sub_list_of_electronics);
      await getLProducts(mCategories.sub_list_of_Sports_Outdoors);
      await getLProducts(mCategories.sub_list_of_Art_Handmade);
      await getRoom();
      await getLand();
      await getVehicle();
      await getFood();
      setState(() {
        _currentProductPage++;
        _isFetchingMoreProducts = false;
      });
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() {
        _isFetchingMoreProducts = false;
      });
    }
  }

  Future<void> getRoom() async {
    Map<String, dynamic> value = await callCenter.getRoom(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      setState(() {
        product_stream.addAll(data.cast<Map<String, dynamic>>());
        if (data.length < _productsPerPage) _hasMoreProducts = false;
      });
    }
  }

  Future<void> getLand() async {
    Map<String, dynamic> value = await callCenter.getLand(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      setState(() {
        product_stream.addAll(data.cast<Map<String, dynamic>>());
        if (data.length < _productsPerPage) _hasMoreProducts = false;
      });
    }
  }

  Future<void> getVehicle() async {
    Map<String, dynamic> value = await callCenter.getVehicle(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      setState(() {
        product_stream.addAll(data.cast<Map<String, dynamic>>());
        if (data.length < _productsPerPage) _hasMoreProducts = false;
      });
    }
  }

  Future<void> getFood() async {
    Map<String, dynamic> value = await callCenter.getFood(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      setState(() {
        product_stream.addAll(data.cast<Map<String, dynamic>>());
        _currentProductPage++;
        if (data.length < _productsPerPage) _hasMoreProducts = false;
        _isFetchingMoreProducts = false;
      });
    } else {
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  Future<void> getLProducts(List<String> category) async {
    Map<String, dynamic> value = await callCenter.getProduct(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
      category,
    );
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      setState(() {
        product_stream.addAll(data.cast<Map<String, dynamic>>());
        if (data.length < _productsPerPage) _hasMoreProducts = false;
      });
    }
  }

  Future<void> getPhone() async {
    Map<String, dynamic> value = await callCenter.getPhone(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      setState(() {
        product_stream.addAll(data.cast<Map<String, dynamic>>());
        if (data.length < _productsPerPage) _hasMoreProducts = false;
      });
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
          "AUCTION HOME",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
     
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? size.width * 0.2 : 16,
          vertical: 20,
        ),
        child: Column(
          children: [
            _buildAuctionButton(
              title: 'AUCTION ITEM',
              onTap: () {
                _isFetchingMoreProducts
                    ? customSnackBar(
                        "Please Wait",
                        "We are gathering your products",
                        Palette.warning,
                      )
                    : Get.to(
                        () => AuctionItem(
                          vendor: vendor,
                          product_stream: product_stream,
                        ),
                      );
              },
            ),
            SizedBox(height: 20),
            _buildAuctionButton(
              title: 'MANAGE AUCTION',
              onTap: () => Get.to(() => myAuctionList(merchant: vendor)),
            ),
            SizedBox(height: 20),
            _buildAuctionButton(
              title: 'ONGOING AUCTION',
              onTap: () => Get.to(() => AuctionCenterScreen(merchant: vendor)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuctionButton({
    required String title,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withOpacity(0.3),
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
