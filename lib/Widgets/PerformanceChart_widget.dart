import "package:flutter/material.dart";
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as chart;

class PerformanceChart extends StatefulWidget {
  final List<dynamic> shop_model;

  const PerformanceChart({Key? key, required this.shop_model}) : super(key: key);

  @override
  State<PerformanceChart> createState() => _PerformanceChartState();
}

class _PerformanceChartState extends State<PerformanceChart> {
  DateTimeRange? selectedDateRange;
  bool visitor = true;
  bool orders = true;
  bool chat = true;
  bool whatsapp = true;

  final chart.TooltipBehavior _tooltipBehavior = chart.TooltipBehavior(enable: true);
  final bool isDataLabelVisible = true;
  final bool isMarkerVisible = true;

  // Helper for safe integer parsing
  int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 0;
  }

  // Helper for robust date parsing (handles int, double, ISO strings)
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

  List<dynamic> getFilteredData() {
    if (selectedDateRange == null) return widget.shop_model;

    // Set end of range to end of day (23:59:59) for inclusive filtering
    final start = DateTime(
      selectedDateRange!.start.year,
      selectedDateRange!.start.month,
      selectedDateRange!.start.day,
    );
    final end = DateTime(
      selectedDateRange!.end.year,
      selectedDateRange!.end.month,
      selectedDateRange!.end.day,
      23,
      59,
      59,
    );

    return widget.shop_model.where((data) {
      final date = _parseDate(data['date']);
      return date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          date.isBefore(end.add(const Duration(seconds: 1)));
    }).toList();
  }

  void _handleSwitchChange(String type, bool newValue) {
    setState(() {
      switch (type) {
        case 'visitor':
          visitor = newValue;
          break;
        case 'orders':
          orders = newValue;
          break;
        case 'whatsapp':
          whatsapp = newValue;
          break;
        case 'chat':
          chat = newValue;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final filteredData = getFilteredData();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prevent row overflow on narrow screens
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Switches(
            visitor: visitor,
            orders: orders,
            chat: chat,
            whatsapp: whatsapp,
            onSwitchChanged: _handleSwitchChange,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () async {
                DateTimeRange? pickedDateRange = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2023),
                  lastDate: DateTime.now(),
                  initialDateRange: selectedDateRange,
                );
                if (pickedDateRange != null) {
                  setState(() {
                    selectedDateRange = pickedDateRange;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.deepPurple.shade400),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Text(
                      selectedDateRange != null
                          ? "${DateFormat('yyyy-MM-dd').format(selectedDateRange!.start)} ~ ${DateFormat('yyyy-MM-dd').format(selectedDateRange!.end)}"
                          : "Select Date Range",
                      style: const TextStyle(fontSize: 14, color: Colors.black),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.calendar_today, size: 16, color: Colors.deepPurple),
                  ],
                ),
              ),
            ),
            if (selectedDateRange != null)
              TextButton(
                onPressed: () => setState(() => selectedDateRange = null),
                child: const Text("Reset Filter"),
              )
            else
              const Text(
                'All Time',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: size.height * 0.55,
          child: chart.SfCartesianChart(
            legend: const chart.Legend(isVisible: true),
            tooltipBehavior: _tooltipBehavior,
            primaryYAxis: const chart.NumericAxis(
              title: chart.AxisTitle(text: "QUANTITY"),
              isVisible: true,
            ),
            primaryXAxis: chart.DateTimeAxis(
              title: const chart.AxisTitle(text: "DATE"),
              dateFormat: DateFormat.MMMd(),
              // Changed from milliseconds to auto to prevent app freezing
              intervalType: chart.DateTimeIntervalType.auto,
            ),
            title: const chart.ChartTitle(text: 'Business Performance'),
            series: <chart.CartesianSeries>[
              if (visitor)
                chart.LineSeries<dynamic, DateTime>(
                  name: "Visitor",
                  enableTooltip: true,
                  animationDuration: 1000,
                  dataSource: filteredData,
                  xValueMapper: (data, _) => _parseDate(data['date']),
                  yValueMapper: (data, _) => _toInt(data['visitor']),
                  color: Colors.deepPurple,
                  width: 2,
                  markerSettings: const chart.MarkerSettings(
                    isVisible: true,
                    height: 4,
                    width: 4,
                    shape: chart.DataMarkerType.circle,
                    borderWidth: 3,
                    borderColor: Colors.deepPurple,
                  ),
                  dataLabelSettings: chart.DataLabelSettings(
                    isVisible: isDataLabelVisible,
                    labelAlignment: chart.ChartDataLabelAlignment.auto,
                  ),
                ),
              if (orders)
                chart.LineSeries<dynamic, DateTime>(
                  name: "Phone Call",
                  enableTooltip: true,
                  animationDuration: 1000,
                  dataSource: filteredData,
                  xValueMapper: (data, _) => _parseDate(data['date']),
                  yValueMapper: (data, _) => _toInt(data['phone_number']),
                  color: Colors.orange,
                  width: 2,
                  markerSettings: const chart.MarkerSettings(
                    isVisible: true,
                    height: 4,
                    width: 4,
                    shape: chart.DataMarkerType.circle,
                    borderWidth: 3,
                    borderColor: Colors.orange,
                  ),
                  dataLabelSettings: chart.DataLabelSettings(
                    isVisible: isDataLabelVisible,
                    labelAlignment: chart.ChartDataLabelAlignment.auto,
                  ),
                ),
              if (whatsapp)
                chart.LineSeries<dynamic, DateTime>(
                  name: "WhatsApp",
                  enableTooltip: true,
                  animationDuration: 1000,
                  dataSource: filteredData,
                  xValueMapper: (data, _) => _parseDate(data['date']),
                  yValueMapper: (data, _) => _toInt(data['whatsapp']),
                  color: Colors.yellow.shade700,
                  width: 2,
                  markerSettings: chart.MarkerSettings(
                    isVisible: true,
                    height: 4,
                    width: 4,
                    shape: chart.DataMarkerType.circle,
                    borderWidth: 3,
                    borderColor: Colors.yellow.shade700,
                  ),
                  dataLabelSettings: chart.DataLabelSettings(
                    isVisible: isDataLabelVisible,
                    labelAlignment: chart.ChartDataLabelAlignment.auto,
                  ),
                ),
              if (chat)
                chart.LineSeries<dynamic, DateTime>(
                  name: "Chat",
                  enableTooltip: true,
                  animationDuration: 1000,
                  dataSource: filteredData,
                  xValueMapper: (data, _) => _parseDate(data['date']),
                  yValueMapper: (data, _) => _toInt(data['chat']),
                  color: Colors.green,
                  width: 2,
                  markerSettings: const chart.MarkerSettings(
                    isVisible: true,
                    height: 4,
                    width: 4,
                    shape: chart.DataMarkerType.circle,
                    borderWidth: 3,
                    borderColor: Colors.green,
                  ),
                  dataLabelSettings: chart.DataLabelSettings(
                    isVisible: isDataLabelVisible,
                    labelAlignment: chart.ChartDataLabelAlignment.auto,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class Switches extends StatelessWidget {
  final bool visitor;
  final bool orders;
  final bool chat;
  final bool whatsapp;
  final Function(String, bool) onSwitchChanged;

  const Switches({
    Key? key,
    required this.visitor,
    required this.orders,
    required this.chat,
    required this.whatsapp,
    required this.onSwitchChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildCustomSwitch('Visitor', visitor, 'visitor', Colors.deepPurple),
        _buildCustomSwitch('Orders', orders, 'orders', Colors.orange),
        _buildCustomSwitch('WhatsApp', whatsapp, 'whatsapp', Colors.yellow.shade700),
        _buildCustomSwitch('Chat', chat, 'chat', Colors.green),
      ],
    );
  }

  Widget _buildCustomSwitch(String title, bool value, String type, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          Switch(
            value: value,
            activeColor: color,
            onChanged: (newValue) => onSwitchChanged(type, newValue),
          ),
        ],
      ),
    );
  }
}