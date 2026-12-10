import 'dart:convert';
import 'dart:typed_data';
import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/images_widget.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/constants/categories.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Maintaining your exact class naming
class cerateAds extends StatefulWidget {
  final merchant_model vendor;
  cerateAds({super.key, required this.vendor});

  @override
  State<cerateAds> createState() => _cerateAdsState(vendor: this.vendor);
}

class _cerateAdsState extends State<cerateAds> {
  final merchant_model vendor;
  _cerateAdsState({required this.vendor});

  List<Map<String, dynamic>> product_stream = [];
  // Maintaining your variables
  Map<String, dynamic>? selectedItem;
  String description = "";
  String auction_code = "";
  String? color = "";
  String? size = "";
  double price = 0.0;
  Uint8List? produc_front_images;
  Uint8List? produc_back_images;
  Uint8List? produc_side_images;
  String? xxName;
  String? advertisementType;
  ScrollController _bottomSheetScrollController = ScrollController();
  bool _isLoading = true;
  bool _isLoading2 = true;
  call_api callCenter = call_api();
  List<Map<String, dynamic>> ads_stream = [];
  int _currentProductPage = 1;
  final int _productsPerPage = 10;
  bool _isFetchingMoreProducts = false;
  bool _hasMoreProducts = true;

  categories_model mCategories = categories_model();
  int _currentProductPage2 = 1;
  final int _productsPerPage2 = 10;
  bool _isFetchingMoreProducts2 = true;
  bool _hasMoreProducts2 = true;

  final _isController = ScrollController();
  int _hoveredIndex = -1;
  String _selectedPackageName = ""; // Added for better UI tracking

  @override
  void initState() {
    super.initState();
    loadAllData();
    loadAllData2();
  }

  // Logic remains identical to your original flow
  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([getAds()]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> loadAllData3() async {
    setState(() => _isFetchingMoreProducts2 = true);
    try {
      await Future.wait<void>([getProductAdsR()]);
      setState(() {
        _currentProductPage2++;
        _hasMoreProducts2 = true;
        _isFetchingMoreProducts2 = false;
      });
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() {
        _isFetchingMoreProducts2 = false;
        _isLoading2 = false;
      });
    }
  }

  Future<void> loadAllData2() async {
    setState(() => _isFetchingMoreProducts2 = true);
    try {
      await Future.wait<void>([getProductAdsR()]);
      setState(() {
        _currentProductPage2++;
        _hasMoreProducts2 = true;
        _isFetchingMoreProducts2 = false;
      });
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() {
        _isFetchingMoreProducts2 = false;
        _isLoading2 = false;
      });
    }
  }

  // --- API Methods maintained exactly as requested ---
  getAds() async {
    if (_isFetchingMoreProducts || !_hasMoreProducts) return;
    setState(() => _isFetchingMoreProducts = true);
    Map<String, dynamic> value = await callCenter.getAds(
      vendor.authorization,
      _currentProductPage,
      _productsPerPage,
    );
    if (value['message'] == "Retrieved") {
      List data = value['data'];
      setState(() {
        ads_stream.addAll(data.cast<Map<String, dynamic>>());
        _currentProductPage++;
        _hasMoreProducts = data.length == _productsPerPage;
        _isFetchingMoreProducts = false;
      });
    } else {
      setState(() => _isFetchingMoreProducts = false);
    }
  }

  Future<void> getProductAdsR() async {
    Map<String, dynamic> value = await callCenter.getProductAds(
      vendor.merchant_uid,
      vendor.authorization,
      _currentProductPage2,
      _productsPerPage2,
    );

    if (value['message'] == "Data retrieved") {
      List data = value['data'];
      setState(() => product_stream.addAll(data.cast<Map<String, dynamic>>()));
    }
  }

  List<Uint8List> getImages(Map<String, dynamic> data) {
    return [
      base64Decode(data['produc_front_images']),
      base64Decode(data['produc_back_images']),
      base64Decode(data['produc_side_images']),
    ];
  }

  // --- UI Components ---

  Widget _buildAdsCard(Map<String, dynamic> ad, double commissionPerUnit) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Expanded(
              child: ImageAnimation(
                imageUrls: [
                  base64Decode(ad['produc_front_images']),
                  base64Decode(ad['produc_back_images']),
                  base64Decode(ad['produc_side_images']),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Text(
                    "${ad['itemName']}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "${ad['advertisementType']}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Cost: GHS $commissionPerUnit",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    "Units: ${ad['total_quantity_to_be_sold']}",
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalance(String packageType, String message) {
    // Logic for costs and units (exact match to your code)
    double debit = packageType == "STARTER"
        ? 150
        : packageType == "ADVANCE"
        ? 250
        : packageType == "EXPERT"
        ? 450
        : 1000;
    IconData icon = packageType == "STARTER"
        ? Icons.star_border
        : packageType == "ADVANCE"
        ? Icons.trending_up
        : packageType == "EXPERT"
        ? Icons.workspace_premium
        : Icons.business_center;

    return InkWell(
      onTap: () {
        if (price > 0.0 && selectedItem != null) {
          setState(() => _isFetchingMoreProducts = true);

          // Maintaining your precise commission and quantity logic
          double commissionPerUnit = packageType == "STARTER"
              ? 15.0
              : packageType == "ADVANCE"
              ? 17.0
              : packageType == "EXPERT"
              ? 18.0
              : 20.0;
          int totalQuantity = packageType == "STARTER"
              ? 5
              : packageType == "ADVANCE"
              ? 9
              : packageType == "EXPERT"
              ? 14
              : 25;

          callCenter
              .addAds(
                packageType,
                auction_code,
                price,
                commissionPerUnit,
                xxName!,
                vendor.authorization,
                totalQuantity,
                produc_front_images!,
                produc_back_images!,
                produc_side_images!,
                vendor.merchant_uid,
                vendor.business_name,
              )
              .then((value) {
                if (value['message'] == 'ads added successful') {
                  callCenter
                      .businessUpdate(
                        vendor.merchant_uid,
                        vendor.balance,
                        vendor.assets + debit,
                        vendor.authorization,
                      )
                      .then((b_value) {
                        if (b_value['message'] == 'Update successful') {
                          callCenter.businessTransaction(
                            vendor.merchant_uid,
                            vendor.business_name,
                            vendor.merchant_email,
                            vendor.paymentAuthorizationUrl,
                            vendor.business_country,
                            vendor.business_phone_number,
                            debit,
                            "debit",
                            vendor.authorization,
                            auction_code,
                            'completed',
                          );
                          setState(() => _isFetchingMoreProducts = false);

                          Navigator.pop(context);
                          getAds();
                          customSnackBar(
                            "Ads",
                            "added successful",
                            Palette.success,
                          );
                        }
                      });
                } else {
                  customSnackBar(
                    "Error!",
                    "${value['message']}",
                    Palette.error,
                  );
                }
              });
        } else {
          customSnackBar("Error!", "Select a product first", Palette.error);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade700],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 5),
            Text(
              packageType,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message,
              style: const TextStyle(color: Colors.white70, fontSize: 9),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  _showQuantityDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              icon: GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Icon(Icons.cancel_outlined),
              ),
              content: Container(
                height: 500,
                child: Column(
                  children: [
                    Text(
                      "ADVERTISEMENT",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    if (selectedItem != null)
                      Text("Selected: ${xxName} - GHS${price}"),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildBalance(
                          "STARTER",
                          "THE TOTAL UNIT OF ITEM TO BE SOLD IN THIS PACKAGE IS 5. COST IS GHS150",
                        ),
                        _buildBalance(
                          "ADVANCE",
                          "THE TOTAL UNIT OF ITEM TO BE SOLD IN THIS PACKAGE IS 10. COST IS GHS250",
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildBalance(
                          "EXPERT",
                          "THE TOTAL UNIT OF ITEM TO BE SOLD IN THIS PACKAGE IS 20. COST IS GHS450",
                        ),
                        _buildBalance(
                          "PROFESSIONAL",
                          "THE TOTAL UNIT OF ITEM TO BE SOLD IN THIS PACKAGE IS 35. COST IS GHS1000",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showProductSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height:
                  MediaQuery.of(context).size.height *
                  0.8, // Slightly taller for better view
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "Select Product",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  // FIX: Use Expanded to allow the list to show up inside the Column
                  Expanded(
                    child: product_stream.isEmpty && _isLoading2
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.deepPurple,
                            ),
                          )
                        : NotificationListener<ScrollNotification>(
                            onNotification: (ScrollNotification scrollInfo) {
                              if (!_isFetchingMoreProducts2 &&
                                  scrollInfo.metrics.pixels ==
                                      scrollInfo.metrics.maxScrollExtent) {
                                loadAllData3();
                              }
                              return false;
                            },
                            child: ListView.builder(
                              // FIX: Ensure itemCount matches the list length
                              itemCount: product_stream.length,
                              itemBuilder: (context, index) {
                                final product = product_stream[index];
                                return ListTile(
                                  leading: const Icon(
                                    Icons.phone_android,
                                    color: Colors.deepPurple,
                                  ),
                                  title: Text(
                                    product['name'] ?? "Unknown Product",
                                  ),
                                  subtitle: Text("GHS ${product['price']}"),
                                  trailing: const Icon(
                                    Icons.add_circle_outline,
                                  ),
                                  onTap: () {
                                    setState(() {
                                      selectedItem = product;
                                      price = (product['price'] ?? 0.0)
                                          .toDouble();
                                      xxName = product['name'];
                                      auction_code =
                                          product['product_code'] ?? "";

                                      // Make sure images exist before decoding
                                      // var images = getImages(selectedItem!);
                                      produc_front_images = callCenter
                                          .convertBufferToUint8List(
                                            product['produc_front_images'],
                                          );
                                      produc_back_images = callCenter
                                          .convertBufferToUint8List(
                                            product['produc_back_images'],
                                          );
                                      produc_side_images = callCenter
                                          .convertBufferToUint8List(
                                            product['produc_side_images'],
                                          );
                                    });
                                    Navigator.pop(context);
                                    _showQuantityDialog(context);
                                  },
                                );
                              },
                            ),
                          ),
                  ),
                  // Show a small loader at the bottom when fetching more
                  if (_isLoading2)
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "MY ADS",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: _isLoading
          ? LoadingView()
          : ads_stream.isEmpty
          ? const Center(child: Text("You currently don't have any ads!"))
          : RefreshIndicator(
              onRefresh: () => loadAllData(),
              child: GridView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width > 1200 ? size.width * 0.1 : 0,
                  vertical: size.width > 1200 ? size.width * 0.1 : 0,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: size.width > 1200
                      ? 4
                      : size.width > 800
                      ? 3
                      : 2,
                  mainAxisExtent: 320,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemCount: ads_stream.length,
                itemBuilder: (context, index) {
                  final ad = ads_stream[index];
                  double cost = ad['advertisementType'] == "STARTER"
                      ? 150
                      : ad['advertisementType'] == "ADVANCE"
                      ? 250
                      : ad['advertisementType'] == "EXPERT"
                      ? 450
                      : 1000;
                  return _buildAdsCard(ad, cost);
                },
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _isFetchingMoreProducts2
            ? customSnackBar("Wait", "Loading products...", Palette.warning)
            : _showProductSelector(context),
        label: const Text("CREATE ADS", style: TextStyle(color: Colors.white)),
        icon: const Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }
}
