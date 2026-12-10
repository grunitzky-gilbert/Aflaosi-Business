import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:business/Widgets/StatisticsCard_widget.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as chart;

class ProductPerformanceChart extends StatefulWidget {
  final List<Map<String, dynamic>> product_performance;
  final String product_name;

  const ProductPerformanceChart({
    super.key,
    required this.product_performance,
    required this.product_name,
  });

  @override
  State<ProductPerformanceChart> createState() => _ProductPerformanceChartState();
}

class _ProductPerformanceChartState extends State<ProductPerformanceChart> {
  final chart.TooltipBehavior _tooltipBehavior = chart.TooltipBehavior(enable: true);
  final chart.TrackballBehavior _trackballBehavior = chart.TrackballBehavior(
    enable: true,
    activationMode: chart.ActivationMode.singleTap,
    tooltipSettings: const chart.InteractiveTooltip(
      color: Colors.deepPurpleAccent,
      textStyle: TextStyle(color: Colors.white),
    ),
    markerSettings: const chart.TrackballMarkerSettings(
      markerVisibility: chart.TrackballVisibilityMode.visible,
      height: 8,
      width: 8,
      borderWidth: 2,
    ),
  );

  int visitors = 0;
  int ordered = 0;
  int whatsapp = 0;
  int chat = 0;

  @override
  void initState() {
    super.initState();
    _calculateTotals();
  }

  // Safely parse integers from dynamic JSON data
  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  // Single pass calculation without calling setState in a loop
  void _calculateTotals() {
    int tempVisitors = 0;
    int tempOrdered = 0;
    int tempWhatsapp = 0;
    int tempChat = 0;

    for (var element in widget.product_performance) {
      tempVisitors += _toInt(element['visitor']);
      tempOrdered += _toInt(element['ordered']);
      tempWhatsapp += _toInt(element['whatsapp']);
      tempChat += _toInt(element['chat']);
    }

    setState(() {
      visitors = tempVisitors;
      ordered = tempOrdered;
      whatsapp = tempWhatsapp;
      chat = tempChat;
    });
  }

  // Robust date parser (handles ISO strings, and int/string timestamps)
  DateTime _parseDate(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();
    if (timestamp is int) {
      return timestamp > 9999999999
          ? DateTime.fromMillisecondsSinceEpoch(timestamp)
          : DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    }
    if (timestamp is String) {
      final numVal = int.tryParse(timestamp);
      if (numVal != null) {
        return numVal > 9999999999
            ? DateTime.fromMillisecondsSinceEpoch(numVal)
            : DateTime.fromMillisecondsSinceEpoch(numVal * 1000);
      }
      return DateTime.tryParse(timestamp) ?? DateTime.now();
    }
    return DateTime.now();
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
          "PRODUCT PERFORMANCE",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () =>  Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? size.width * 0.1 : 16,
          vertical: 16,
        ),
        child: Center(
          child: Container(
            width: size.width > 1200 ? size.width * 0.8 : size.width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Performance Overview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple[700],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Changed to Wrap so cards don't overflow on small mobile screens
                  Wrap(
                    spacing: 8,
                    runSpacing: 16,
                    alignment: WrapAlignment.spaceAround,
                    children: [
                      StatisticsCard(
                        label: 'Visitors',
                        count: visitors,
                        color: Colors.deepPurple,
                      ),
                      StatisticsCard(
                        label: 'Orders',
                        count: ordered,
                        color: Colors.orange,
                      ),
                      StatisticsCard(
                        label: 'WhatsApp',
                        count: whatsapp,
                        color: Colors.yellow[700]!,
                      ),
                      StatisticsCard(
                        label: 'Chat',
                        count: chat,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    height: size.height * 0.6,
                    child: chart.SfCartesianChart(
                      legend: const chart.Legend(isVisible: true),
                      tooltipBehavior: _tooltipBehavior,
                      trackballBehavior: _trackballBehavior,
                      primaryYAxis: const chart.NumericAxis(
                        title: chart.AxisTitle(text: "ITEM PERFORMANCE"),
                        interval: 1,
                        axisLine: chart.AxisLine(width: 1),
                      ),
                      primaryXAxis: chart.DateTimeAxis(
                        title: const chart.AxisTitle(text: "DATE"),
                        dateFormat: DateFormat.MMMd(),
                        intervalType: chart.DateTimeIntervalType.days,
                        maximum: DateTime.now(),
                        majorGridLines: const chart.MajorGridLines(width: 0.5),
                      ),
                      title: chart.ChartTitle(
                        text: widget.product_performance.isNotEmpty
                            ? "${widget.product_performance[0]['product_name'] ?? widget.product_name}"
                            : widget.product_name,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      series: <chart.CartesianSeries>[
                        chart.LineSeries<Map<String, dynamic>, DateTime>(
                          name: "Visitor",
                          animationDuration: 1000,
                          dataSource: widget.product_performance,
                          xValueMapper: (data, _) => _parseDate(data['date']),
                          yValueMapper: (data, _) => _toInt(data['visitor']),
                          color: Colors.deepPurple,
                          width: 2,
                          markerSettings: const chart.MarkerSettings(
                            isVisible: true,
                            height: 6,
                            width: 6,
                            shape: chart.DataMarkerType.circle,
                            borderWidth: 3,
                            borderColor: Colors.deepPurple,
                          ),
                        ),
                        chart.LineSeries<Map<String, dynamic>, DateTime>(
                          name: "Ordered",
                          animationDuration: 1000,
                          dataSource: widget.product_performance,
                          xValueMapper: (data, _) => _parseDate(data['date']),
                          yValueMapper: (data, _) => _toInt(data['ordered']),
                          color: Colors.orange,
                          width: 2,
                          markerSettings: const chart.MarkerSettings(
                            isVisible: true,
                            height: 6,
                            width: 6,
                            shape: chart.DataMarkerType.circle,
                            borderWidth: 3,
                            borderColor: Colors.orange,
                          ),
                        ),
                        chart.LineSeries<Map<String, dynamic>, DateTime>(
                          name: "WhatsApp",
                          animationDuration: 1000,
                          dataSource: widget.product_performance,
                          xValueMapper: (data, _) => _parseDate(data['date']),
                          yValueMapper: (data, _) => _toInt(data['whatsapp']),
                          color: Colors.yellow[700]!,
                          width: 2,
                          markerSettings: chart.MarkerSettings(
                            isVisible: true,
                            height: 6,
                            width: 6,
                            shape: chart.DataMarkerType.circle,
                            borderWidth: 3,
                            borderColor: Colors.yellow[700]!,
                          ),
                        ),
                        chart.LineSeries<Map<String, dynamic>, DateTime>(
                          name: "Chat",
                          animationDuration: 1000,
                          dataSource: widget.product_performance,
                          xValueMapper: (data, _) => _parseDate(data['date']),
                          yValueMapper: (data, _) => _toInt(data['chat']),
                          color: Colors.green,
                          width: 2,
                          markerSettings: const chart.MarkerSettings(
                            isVisible: true,
                            height: 6,
                            width: 6,
                            shape: chart.DataMarkerType.circle,
                            borderWidth: 3,
                            borderColor: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}