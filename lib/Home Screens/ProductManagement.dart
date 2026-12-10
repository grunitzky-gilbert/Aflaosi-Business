import 'package:business/Widgets/loading_view.dart';
import 'package:business/constants/categories.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/Widgets/ProductCard.dart';
import 'package:business/models/arts_model.dart';
import 'package:business/models/beauty_model.dart';
import 'package:business/models/car_model.dart';
import 'package:business/models/electronics_model.dart';
import 'package:business/models/food_model.dart';
import 'package:business/models/home_and_garden_model.dart';
import 'package:business/models/land_model.dart';
import 'package:business/models/musical_instrument_model.dart';
import 'package:business/models/outdoor_model.dart';
import 'package:business/models/phone_and_tablet_model.dart';
import 'package:business/models/product_model.dart';
import 'package:business/models/room_model.dart';
import 'package:business/utils/debouncer.dart';

class ProductManagement extends StatefulWidget {
  final merchant_model vendor;
  ProductManagement({required this.vendor});
  @override
  State<ProductManagement> createState() =>
      _ProductManagementState(vendor: this.vendor);
}

class _ProductManagementState extends State<ProductManagement> {
  final merchant_model vendor;
  _ProductManagementState({required this.vendor});

  //product models declarations
  List<art_model> arts = [];
  List<car_model> vehicle = [];
  List<electronic_model> electronic = [];
  List<food_model> food = [];
  List<land_model> land = [];
  List<musical_instrument_model> instruments = [];
  List<room_model> room = [];
  List<outdoor_model> outdoor_sport = [];
  List<product_model> fashion = [];
  List<beauty_model> health_beauty = [];
  List<garden_model> home_garden = [];
  List<phone_and_tablet_model> phone_tablets = [];
  List<dynamic> selectedProduct = [];
  TextEditingController searchBarTec = TextEditingController();
  Debouncer searchDebouncer = Debouncer(milliseconds: 300);
  String _textSearch = "";
  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;
  String product_key = "phone";
  call_api callCenter = new call_api();
  categories_model mCategories = new categories_model();
  final _scrollController = ScrollController();
  bool _isLoading = true;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() => _isLoading = true);
    await loadAllData2();
    setState(() => _isLoading = false);
  }

  Future<void> loadAllData2() async {
    await Future.wait<void>([
      product_key == "fashion"
          ? getLProducts(mCategories.sub_list_of_fashion)
          : product_key == "food"
          ? getFood()
          : product_key == "beauty"
          ? getLProducts(mCategories.get_main_Beauty_Health())
          : product_key == "home"
          ? getLProducts(mCategories.get_main_Home_Garden())
          : product_key == "phone"
          ? getPhoneR()
          : product_key == "electronic"
          ? getLProducts(mCategories.get_main_electronics())
          : product_key == "land"
          ? getLand()
          : product_key == "room"
          ? getRoom()
          : product_key == "vehicle"
          ? getVehicle()
          : product_key == "outdoor"
          ? getLProducts(mCategories.sub_list_of_Sports_Outdoors)
          : product_key == "art"
          ? getLProducts(mCategories.sub_list_of_Art_Handmade)
          : getLProducts(mCategories.get_main_Musical_Instruments()),
    ]);
  }

  Future<void> getRoom() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.getRoom(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        //data.cast<Map<String, dynamic>>().forEach((element) {selectedProduct.addAll(element);});
        if (mounted) {
          setState(() {
            selectedProduct.addAll(newItems);
            _currentProductPage++;

            _isFetchingMoreProducts = false;
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {
      setState(() {
        _hasMoreProducts = false;
        _isFetchingMoreProducts = false;
      });
    }
  }

  Future<void> getLand() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.getLand(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        //data.cast<Map<String, dynamic>>().forEach((element) {selectedProduct.addAll(element);});
        if (mounted) {
          setState(() {
            selectedProduct.addAll(newItems);
            _currentProductPage++;

            _isFetchingMoreProducts = false;
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {
      setState(() {
        _hasMoreProducts = false;
        _isFetchingMoreProducts = false;
      });
    }
  }

  Future<void> getVehicle() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.getVehicle(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        //data.cast<Map<String, dynamic>>().forEach((element) {selectedProduct.addAll(element);});
        if (mounted) {
          setState(() {
            selectedProduct.addAll(newItems);
            _currentProductPage++;
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
            _isFetchingMoreProducts = false;
          });
        }
      }
    } else {
      setState(() {
        _hasMoreProducts = false;
        _isFetchingMoreProducts = false;
      });
    }
  }

  Future<void> getFood() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.getFood(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        //data.cast<Map<String, dynamic>>().forEach((element) {selectedProduct.addAll(element);});
        if (mounted) {
          setState(() {
            selectedProduct.addAll(newItems);
            _currentProductPage++;
            _isFetchingMoreProducts = false;
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {
      setState(() {
        _hasMoreProducts = false;
        _isFetchingMoreProducts = false;
      });
    }
  }

  //get products
  Future<void> getLProducts(List<String> category) async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.getProduct(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
      category,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        //data.cast<Map<String, dynamic>>().forEach((element) {selectedProduct.addAll(element);});
        if (mounted) {
          setState(() {
            selectedProduct.addAll(newItems);
            _currentProductPage++;

            _isFetchingMoreProducts = false;
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {
      setState(() {
        _hasMoreProducts = false;
        _isFetchingMoreProducts = false;
      });
    }
  }

  Future<void> getPhoneR() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);

    Map<String, dynamic> value = await callCenter.getPhone(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      if (data.isNotEmpty) {
        final newItems = data.cast<Map<String, dynamic>>();
        //data.cast<Map<String, dynamic>>().forEach((element) {selectedProduct.addAll(element);});
        if (mounted) {
          setState(() {
            selectedProduct.addAll(newItems);
            _currentProductPage++;

            _isFetchingMoreProducts = false;
            if (value['pagination']['totalPages'] <= _productsPerPage)
              _hasMoreProducts = false;
          });
        }
      }
    } else {
      setState(() {
        _hasMoreProducts = false;
        _isFetchingMoreProducts = false;
      });
    }
  }

  void switchCategory(String key) async {
    setState(() {
      _isLoading = true;
      selectedProduct = [];
      product_key = key;
      _currentProductPage = 1;
      _hasMoreProducts = true;
      _isFetchingMoreProducts = false;
    });

    _scrollController.jumpTo(0);

    await loadAllData2();

    setState(() {
      _isLoading = false;
    });
  }

  Widget buildSearchBar() {
    return TextFormField(
      controller: searchBarTec,
      onFieldSubmitted: (value) {
        searchDebouncer.run(() {
          if (value.isNotEmpty) {
            //loadAllDataXx(value);

            call_api()
                .businessSearch(
                  vendor.merchant_uid,
                  vendor.authorization,
                  value,
                  _currentProductPage,
                  _productsPerPage,
                )
                .then((results) {
                  if (mounted) {
                    setState(() {
                      _currentProductPage = 1;

                      selectedProduct = results[0];
                    });
                  }
                });
          } else {
            setState(() {
              _textSearch = "";
            });

            // loadAllData();
          }
        });
      },
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.search_rounded, color: Colors.deepPurple),
        labelText: 'Looking for a product?',
        contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
        hintText: "Looking for a product?",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      style: TextStyle(fontSize: 13),
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    //List<String> _categories =mCategories.get_main();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "PRODUCT MANAGEMENT",
          style: TextStyle(color: Colors.black),
        ),
        
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("fashion");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.baby_changing_station_rounded,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Fashion"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("food");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(Icons.food_bank, size: 40, color: Colors.deepPurple),
                      Text("Food & Beverages"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("beauty");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.health_and_safety,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Beauty & Health"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("home");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(Icons.chair, size: 40, color: Colors.deepPurple),
                      Text("Home & Garden"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("phone");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.mobile_friendly_sharp,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Phone & Tablets"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("electronic");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.electrical_services,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Electronics"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("land");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.real_estate_agent,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Lands"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("room");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.room_preferences,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Rooms"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("vehicle");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.emoji_transportation,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Vehicles"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("outdoor");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.directions_run_sharp,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Sport & Outdoor"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("instruments");
                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(
                        Icons.music_note,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                      Text("Musical Instrument"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  switchCategory("art");

                  Navigator.pop(context);
                },
                child: Container(
                  child: Column(
                    children: [
                      Icon(Icons.art_track, size: 40, color: Colors.deepPurple),
                      Text("Arts and Handmade"),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    

      body: Padding(
        padding: EdgeInsets.only(
          left: size.width > 1200 ? size.width * 0.1 : 0,
          right: size.width > 1200 ? size.width * 0.1 : 0,
        ),
        child: Container(
          width: size.width > 1200 ? size.width * 0.8 : size.width,
          child: _isLoading
              ? LoadingView()
              : selectedProduct.isEmpty
              ? Center(
                  child: Text(
                    "You currently don\'t have any item in your inventory in this category!",
                    style: TextStyle(color: Colors.black),
                  ),
                )
              : Column(
                  children: [
                    buildSearchBar(),
                    SizedBox(height: 10),
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          if (!_isFetchingMoreProducts &&
                              _hasMoreProducts &&
                              scrollInfo.metrics.pixels ==
                                  scrollInfo.metrics.maxScrollExtent) {
                            loadAllData2();
                          }
                          return false;
                        },
                        child: Scrollbar(
                          thumbVisibility: true,
                          controller: _scrollController,
                          child: GridView.builder(
                            controller: _scrollController,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: size.width > 1500
                                      ? 4
                                      : size.width <= 1500 && size.width > 1000
                                      ? 3
                                      : 2,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  mainAxisExtent: size.width > 1500
                                      ? 580
                                      : size.width <= 1500 && size.width > 1000
                                      ? 580
                                      : 480,
                                ),
                            itemCount:
                                selectedProduct.length +
                                (_isFetchingMoreProducts ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == selectedProduct.length) {
                                return Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              return ProductCard(
                                vender: vendor,
                                product_key: product_key,
                                productStream: selectedProduct[index],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),

    );
  }
}
