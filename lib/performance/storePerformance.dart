import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/Widgets/MenuItems_widget.dart';
import 'package:business/Widgets/PerformanceChart_widget.dart';
import 'package:business/Widgets/StatisticsBar_widget.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';

class PerformanceDashboard extends StatefulWidget {
  final List<dynamic> product_performance;
  final merchant_model vender;
  PerformanceDashboard({
    required this.vender,
    required this.product_performance,
  });
  @override
  State<PerformanceDashboard> createState() => _PerformanceDashboardState(
    vender: this.vender,
    product_performance: this.product_performance,
  );
}

class _PerformanceDashboardState extends State<PerformanceDashboard> {
  final List<dynamic> product_performance;
  final merchant_model vender;
  _PerformanceDashboardState({
    required this.vender,
    required this.product_performance,
  });

  int v_value = 0;
  int o_value = 0;
  int w_value = 0;
  int c_value = 0;

  List<Map<String, dynamic>> product_ordered = [];
  call_api callCenter = new call_api();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    getCount();
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait<void>([getOrders()]);
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  getOrders() async {
    Map<String, dynamic> valueNx = await callCenter.getOrder(
      vender.merchant_uid,
      vender.authorization,
    );
    if (valueNx['message'] == "order retrieved successfully") {
      valueNx['data'].forEach((element) {
        setState(() {
          product_ordered.add(element);
        });
      });
    }
  }

  void getCount() {
    product_performance.forEach((element) {
      setState(() {
        v_value += int.parse("${element['visitor']}");
        o_value += int.parse("${element['phone_number']}");
        w_value += int.parse("${element['whatsapp']}");
        c_value += int.parse("${element['chat']}");
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "${vender.business_name}",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width > 1200 ? size.width * 0.1 : 16,
            vertical: 16,
          ),
          child: Container(
            width: size.width > 1200 ? size.width * 0.8 : size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Menu Items Card
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  margin: EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Gradient header
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                          gradient: LinearGradient(
                            colors: [Colors.deepPurple, Colors.purpleAccent],
                          ),
                        ),
                        child: Text(
                          'Menu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      MenuItems(
                        vendor: vender,
                        product_ordered: product_ordered,
                      ),
                    ],
                  ),
                ),

                // Performance Chart Card
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  margin: EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              Colors.deepPurple,
                              Colors.deepPurpleAccent,
                            ],
                          ),
                        ),
                        child: Text(
                          'Performance Chart',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      PerformanceChart(shop_model: product_performance),
                    ],
                  ),
                ),

                // Statistics Bar Card
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                          gradient: LinearGradient(
                            colors: [Colors.deepPurple, Colors.purple],
                          ),
                        ),
                        child: Text(
                          'Statistics',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatIcon(
                            Icons.person,
                            'Visitors',
                            v_value,
                            Colors.orange,
                          ),
                          _buildStatIcon(
                            Icons.shopping_cart,
                            'Orders',
                            o_value,
                            Colors.green,
                          ),
                          _buildStatIcon(
                            Icons.chat,
                            'Chats',
                            c_value,
                            Colors.blue,
                          ),
                          _buildStatIcon(
                            Icons.message,
                            'WhatsApp',
                            w_value,
                            Colors.teal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatIcon(IconData icon, String label, int value, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 28),
        ),
        SizedBox(height: 8),
        Text(
          '$value',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.black54)),
      ],
    );
  }
}
