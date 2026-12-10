import 'package:business/controller/user_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:business/models/user_merchart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/OrderCard.dart';
import 'package:business/services/api_calls.dart';
import 'package:provider/provider.dart';

class OrderManagement extends StatefulWidget {
  List<Map<String, dynamic>> orders;
  final merchant_model vendor;
  OrderManagement({required this.orders, required this.vendor});
  @override
  State<OrderManagement> createState() =>
      _orderManagementState(orders: this.orders, vendor: this.vendor);
}

class _orderManagementState extends State<OrderManagement> {
  List<Map<String, dynamic>> orders;
  final merchant_model vendor;
  _orderManagementState({required this.orders, required this.vendor});

  call_api callCenter = new call_api();
  bool _isLoading = true;
  List orderStatusd = [];
  List<Map<String, dynamic>> delivery_address = [];
  String _selectedStatus = "ALL";
  String _dateFilter = "ALL TIME";
  List statuses = ["ALL", "PENDING", "ACCEPTED", "DELIVERING", "DELIVERED"];
  List dateFilter = [
    "ALL TIME",
    "THIS MONTH",
    "LAST MONTH",
    "LAST YEAR",
    "THIS YEAR",
  ];
  List<Map<String, dynamic>> orders2 = [];

  @override
  void initState() {
    // TODO: implement initState
    setState(() {
      orders2 = orders;
    });
    super.initState();
  }

  Map<String, List<Map<String, dynamic>>> sortOrders(
    List<Map<String, dynamic>> order,
  ) {
    Map<String, List<Map<String, dynamic>>> groupedData = groupBy(
      order,
      (Map<String, dynamic> item) => item['orderID'],
    );
    return groupedData;
  }

  Future<void> loadAllData(String status) async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([getPendingOrderStatus(status)]);
      // Only called AFTER all data is loaded
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getPendingOrderStatus(String status) async {
    Map<String, dynamic> valuem = await callCenter.getOrderStatusPending(
      status,
      vendor.merchant_uid,
      vendor.authorization,
    );
    if (valuem['message'] == "order retrieved successfully") {
      valuem['data'].forEach((element) {
        orderStatusd.add(element['orderID']);
      });
      //setState(() {orderStatusd=valuem['data'][0]['orderID'];});
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
     final userProviderInstance = context.watch<userProvider>();
    
    return Scaffold(
     
       backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "ORDER MANAGEMENT",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.1 : 0,
            right: kIsWeb ? size.width * 0.1 : 0,
          ),
          child: orders.length == 0
              ? Center(
                  child: Text(
                    "You currently don\'t have any order!",
                    style: TextStyle(color: Colors.black),
                  ),
                )
              : Container(
                  width: size.width > 1200 ? size.width * 0.8 : size.width,

                  child: Wrap(
                    children: [
                      Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "FILTER ORDER BY STATUS",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(width: 20),
                            DropdownButton(
                              icon: Icon(
                                Icons.filter_alt,
                                color: Colors.deepPurple,
                              ),
                              value: _selectedStatus,
                              onChanged: (newValue) {
                                setState(() {
                                  _selectedStatus = newValue!.toString();
                                });
                                if (newValue!.toString() == "ALL") {
                                  setState(() {
                                    orders2 = orders;
                                  });
                                }
                                if (newValue!.toString() == "PENDING") {
                                  setState(() {
                                    orders2 = orders
                                        .where(
                                          (element) =>
                                              element['status'] == 'pending',
                                        )
                                        .toList();
                                  });
                                }
                                if (newValue!.toString() == "ACCEPTED") {
                                  setState(() {
                                    orders2 = orders
                                        .where(
                                          (element) =>
                                              element['status'] == 'accepted',
                                        )
                                        .toList();
                                  });
                                }
                                if (newValue!.toString() == "DELIVERING") {
                                  setState(() {
                                    orders2 = orders
                                        .where(
                                          (element) =>
                                              element['status'] == 'delivering',
                                        )
                                        .toList();
                                  });
                                }
                                if (newValue!.toString() == "DELIVERED") {
                                  setState(() {
                                    orders2 = orders
                                        .where(
                                          (element) =>
                                              element['status'] == "delivered",
                                        )
                                        .toList();
                                  });
                                }
                              },
                              items: statuses.map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 100),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: size.width > 1500
                              ? 4
                              : size.width <= 1500 && size.width > 1000
                              ? 3
                              : 1,
                          childAspectRatio: 0.2, // Adjust this magic number
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          mainAxisExtent: size.width > 1500
                              ? 650
                              : size.width <= 1500 && size.width > 1000
                              ? 650
                              : 650,
                        ),
                        itemCount: orders2.length,
                        itemBuilder: (context, index) {
                          return OrderCard(
                            order: orders2[index],
                            vendor: vendor,
                          );
                        },
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
