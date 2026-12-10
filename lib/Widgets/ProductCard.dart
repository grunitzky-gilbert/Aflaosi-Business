import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/Home%20Screens/updateQuantity.dart';
import 'package:business/Home%20Screens/update_product_price.dart';
import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/images_widget.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/performance/product_performance.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/services/handle_dynamic_link.dart';
import 'package:business/theme/palette.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:typed_data' as ty;
import 'dart:ui' as ui;

class ProductCard extends StatefulWidget {
  final String product_key;
  final merchant_model vender;
  final Map<String, dynamic> productStream;

  ProductCard({
    required this.productStream,
    required this.product_key,
    required this.vender,
  });

  @override
  State<ProductCard> createState() => _ProductCardState(
    productStream: this.productStream,
    product_key: this.product_key,
    vender: this.vender,
  );
}

class _ProductCardState extends State<ProductCard> {
  final String product_key;
  final merchant_model vender;
  final Map<String, dynamic> productStream;

  _ProductCardState({
    required this.productStream,
    required this.product_key,
    required this.vender,
  });

  call_api callCenter = new call_api();
  List<Map<String, dynamic>> product_performance = [];
  bool _isLoading = true;
  String? dynamicLink;
  DynamicLinkHandler dLink = new DynamicLinkHandler();

  @override
  void initState() {
    super.initState();
    loadAllData();
    generateDynamicLink();
  }

  Future<void> generateDynamicLink() async {
    final link = await dLink.createProductLink(
      id: '${productStream['product_code']}',
      title:
          '${productStream['productName']} GHS${productStream['product_price']}',
      product_key: product_key,
    );
    setState(() => dynamicLink = link);
  }

  List<ty.Uint8List> getImages(Map<String, dynamic> data) {
    return [
      callCenter.convertBufferToUint8List(data['produc_front_images']),
      callCenter.convertBufferToUint8List(data['produc_back_images']),
      callCenter.convertBufferToUint8List(data['produc_side_images']),
    ];
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([
        getProductStat('${productStream['product_code']}'),
      ]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getProductStat(String product_code) async {
    callCenter.getProductPerformance(product_code, vender.authorization).then((
      value,
    ) {
      if (value['message'] == 'Product performance retrieved' ||
          value['data'] != []) {
        value['data'].forEach((element) {
          setState(() {
            product_performance.add(element);
          });
        });
      } else {
        setState(() {
          product_performance.add({
            "merchant_uid": vender.merchant_uid,
            "product_code": '${productStream['product_code']}',
            "merchantName": vender.business_name,
            "product_name": product_key == "art"
                ? 'GHS${productStream['product_price']}'
                : product_key == "vehicle"
                ? "GHS${productStream['product_price']}"
                : product_key == "electronic"
                ? 'GHS${productStream['product_price']}'
                : product_key == "food"
                ? 'GHS${productStream['product_price']}'
                : product_key == "land"
                ? 'GHS${productStream['landPrice']}'
                : product_key == "instruments"
                ? 'GHS${productStream['product_price']}'
                : product_key == "room"
                ? 'GHS${productStream['product_price']}'
                : product_key == "outdoor"
                ? 'GHS${productStream['product_price']}'
                : product_key == "fashion"
                ? 'GHS${productStream['product_price']}'
                : product_key == "beauty"
                ? 'G${productStream['product_price']}'
                : product_key == "home"
                ? 'GHS${productStream['product_price']}'
                : product_key == "phone"
                ? "GHS${productStream['product_price']}"
                : "",
            "visitor": 0,
            "ordered": 0,
            "whatsapp": 0,
            "chat": 0,
            "date": DateTime.now(),
          });
        });
      }
    });
  }

  Widget gradientButton({
    required String title,
    required IconData icon,
    required VoidCallback press,
    Color? startColor,
    Color? endColor,
  }) {
    return ElevatedButton.icon(
      onPressed: press,
      icon: Icon(icon, size: 18),
      label: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
      style:
          ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: startColor,
            shadowColor: Colors.deepPurple.withOpacity(0.3),
          ).copyWith(
            backgroundColor: MaterialStateProperty.resolveWith(
              (states) => null, // We'll apply gradient manually below
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return productStream.isEmpty
        ? Center(
            child: Text(
              "No Product Found!",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          )
        : Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.hardEdge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  child: ImageAnimation(imageUrls: getImages(productStream)),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        product_key == "art"
                            ? productStream['productName']
                            : product_key == "vehicle"
                            ? "${productStream['brand']} ${productStream['model']}"
                            : product_key == "electronic"
                            ? productStream['productName']
                            : product_key == "food"
                            ? productStream['productName']
                            : product_key == "land"
                            ? productStream['land_location']
                            : product_key == "instruments"
                            ? productStream['productName']
                            : product_key == "room"
                            ? productStream['roomType']
                            : product_key == "outdoor"
                            ? productStream['productName']
                            : product_key == "fashion"
                            ? productStream['productName']
                            : product_key == "beauty"
                            ? productStream['productName']
                            : product_key == "home"
                            ? productStream['productName']
                            : product_key == "phone"
                            ? "${productStream['model']}"
                            : "Unknown Product",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepPurple,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        product_key == "art"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "vehicle"
                            ? "GHS${productStream['product_price']}"
                            : product_key == "electronic"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "food"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "land"
                            ? 'GHS${productStream['landPrice']}'
                            : product_key == "instruments"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "room"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "outdoor"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "fashion"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "beauty"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "home"
                            ? 'GHS${productStream['product_price']}'
                            : product_key == "phone"
                            ? "GHS${productStream['product_price']}"
                            : "",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Qty Available ${productStream['productQuantity'] ?? 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.deepPurple,
                        ),
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.deepPurple,
                                    Colors.purpleAccent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  if (!_isLoading)
                                    Get.to(
                                      () => ProductPerformanceChart(
                                        product_performance:
                                            product_performance,
                                        product_name: product_key == "art"
                                            ? productStream['productName']
                                            : product_key == "vehicle"
                                            ? "${productStream['brand']} ${productStream['model']}"
                                            : product_key == "electronic"
                                            ? productStream['productName']
                                            : product_key == "food"
                                            ? productStream['productName']
                                            : product_key == "land"
                                            ? productStream['land_location']
                                            : product_key == "instruments"
                                            ? productStream['productName']
                                            : product_key == "room"
                                            ? productStream['roomType']
                                            : product_key == "outdoor"
                                            ? productStream['productName']
                                            : product_key == "fashion"
                                            ? productStream['productName']
                                            : product_key == "beauty"
                                            ? productStream['productName']
                                            : product_key == "home"
                                            ? productStream['productName']
                                            : product_key == "phone"
                                            ? "${productStream['model']}"
                                            : "Unknown product",
                                      ),
                                    );
                                },
                                icon: Icon(Icons.bar_chart, size: 18),
                                label: Text(
                                  "PERFORMANCE",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  elevation: 3,
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.orange,
                                    Colors.deepOrangeAccent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Get.to(
                                    () => updatePriceScreen(
                                      vendor: vender,
                                      product_key: product_key,
                                      item: productStream,
                                    ),
                                  );
                                },
                                icon: Icon(Icons.price_check, size: 18),
                                label: Text(
                                  "PRICE",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.teal, Colors.greenAccent],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Get.to(
                                    () => updateQuantityScreen(
                                      vendor: vender,
                                      product_key: product_key,
                                      item: productStream,
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.format_list_numbered,
                                  size: 18,
                                ),
                                label: Text(
                                  "QTY",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.blue, Colors.lightBlueAccent],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  print("Dynamic Link: $dynamicLink");
                                  final box =
                                      context.findRenderObject() as RenderBox?;
                                  /* SharePlus.instance.share(
                                    ShareParams(
                                      text: dynamicLink!,
                                      sharePositionOrigin: box != null
                                          ? box.localToGlobal(ui.Offset.zero) &
                                                box.size
                                          : null,
                                    ),
                                  );*/
                                  Share.share(dynamicLink!);
                                },
                                icon: Icon(Icons.share, size: 18),
                                label: Text(
                                  "SHARE",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.red, Colors.redAccent],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  product_key == "food"
                                      ? callCenter
                                            .deleteFood(
                                              '${productStream['product_code']}',
                                              vender.merchant_uid,
                                              vender.authorization,
                                            )
                                            .then((value) {
                                              customSnackBar(
                                                "Item",
                                                "delete successful",
                                                Palette.success,
                                              );
                                            })
                                      : null;
                                  product_key == "land"
                                      ? callCenter
                                            .deleteLand(
                                              '${productStream['product_code']}',
                                              vender.merchant_uid,
                                              vender.authorization,
                                            )
                                            .then((value) {
                                              customSnackBar(
                                                "Item",
                                                "Delete successful",
                                                Palette.success,
                                              );
                                            })
                                      : null;
                                  product_key == "phone"
                                      ? callCenter
                                            .deletePhone(
                                              '${productStream['product_code']}',
                                              vender.merchant_uid,
                                              vender.authorization,
                                            )
                                            .then((value) {
                                              customSnackBar(
                                                "Item",
                                                "delete successful",
                                                Palette.success,
                                              );
                                            })
                                      : null;
                                  product_key == "room"
                                      ? callCenter
                                            .deleteRoom(
                                              '${productStream['product_code']}',
                                              vender.merchant_uid,
                                              vender.authorization,
                                            )
                                            .then((value) {
                                              customSnackBar(
                                                "Item",
                                                "delete successful",
                                                Palette.success,
                                              );
                                            })
                                      : null;
                                  product_key == "vehicle"
                                      ? callCenter
                                            .deleteVehicle(
                                              '${productStream['product_code']}',
                                              vender.merchant_uid,
                                              vender.authorization,
                                            )
                                            .then((value) {
                                              customSnackBar(
                                                "Item",
                                                "delete successful",
                                                Palette.success,
                                              );
                                            })
                                      : null;
                                  callCenter
                                      .deleteProduct(
                                        '${productStream['product_code']}',
                                        vender.merchant_uid,
                                        vender.authorization,
                                      )
                                      .then((value) {
                                        customSnackBar(
                                          "Item",
                                          "delete successful",
                                          Palette.success,
                                        );
                                      });
                                },
                                icon: Icon(Icons.delete, size: 18),
                                label: Text(
                                  "DELETE",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
  }
}
