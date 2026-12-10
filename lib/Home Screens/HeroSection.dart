import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart' as chart;
import 'package:business/models/order_chart_data.dart';

class HeroSection extends StatefulWidget {
  final List<order_chart_model> order_chart_data;

  const HeroSection({Key? key, required this.order_chart_data}) : super(key: key);

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late List<order_chart_model> _filteredChartData;
  String _dateFilter = "ALL TIME";

  final List<String> _dateFilterOptions = [
    "ALL TIME",
    "THIS MONTH",
    "LAST MONTH",
    "THIS YEAR",
    "LAST YEAR"
  ];

  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _filteredChartData = widget.order_chart_data;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant HeroSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order_chart_data != widget.order_chart_data) {
      _applyFilter(_dateFilter);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Safe Date Filtering (Fixing January Edge Case)
  void _applyFilter(String newValue) {
    final now = DateTime.now();

    setState(() {
      _dateFilter = newValue;

      switch (newValue) {
        case "THIS MONTH":
          _filteredChartData = widget.order_chart_data
              .where((e) => e.time.month == now.month && e.time.year == now.year)
              .toList();
          break;

        case "LAST MONTH":
          final lastMonthDate = DateTime(now.year, now.month - 1, 1);
          _filteredChartData = widget.order_chart_data
              .where((e) =>
                  e.time.month == lastMonthDate.month &&
                  e.time.year == lastMonthDate.year)
              .toList();
          break;

        case "THIS YEAR":
          _filteredChartData = widget.order_chart_data
              .where((e) => e.time.year == now.year)
              .toList();
          break;

        case "LAST YEAR":
          _filteredChartData = widget.order_chart_data
              .where((e) => e.time.year == now.year - 1)
              .toList();
          break;

        case "ALL TIME":
        default:
          _filteredChartData = widget.order_chart_data;
          break;
      }
    });
  }

  double _calculateRevenue(order_chart_model order) {
    final subtotal = (order.product_price) * (order.product_quantity);
    return subtotal * 1.1; // Subtotal + estimated 10% fees
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ===================== HEADER & FILTER =====================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Revenue Analytics",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[850],
                        ),
                      ),
                      Text(
                        "Sales performance over time",
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _dateFilter,
                        icon: const Icon(Icons.tune_outlined, size: 18, color: Colors.deepPurple),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepPurple,
                        ),
                        onChanged: (newValue) {
                          if (newValue != null) _applyFilter(newValue);
                        },
                        items: _dateFilterOptions.map((filter) {
                          return DropdownMenuItem<String>(
                            value: filter,
                            child: Text(filter),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              /// ===================== CHART CONTAINER =====================
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: SizedBox(
                  key: ValueKey(_filteredChartData.length.toString() + _dateFilter),
                  height: 280,
                  child: _filteredChartData.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.show_chart_outlined, size: 40, color: Colors.grey[300]),
                              const SizedBox(height: 8),
                              Text(
                                "No sales recorded for this period",
                                style: TextStyle(color: Colors.grey[500], fontSize: 13),
                              ),
                            ],
                          ),
                        )
                      : chart.SfCartesianChart(
                          margin: EdgeInsets.zero,
                          plotAreaBorderWidth: 0,
                          tooltipBehavior: chart.TooltipBehavior(
                            enable: true,
                            builder: (dynamic data, dynamic point, dynamic series, int pointIndex, int seriesIndex) {
                              final order = data as order_chart_model;
                              final orderDate = DateFormat('MMM d, yyyy').format(order.time);
                              final revenue = _calculateRevenue(order).toStringAsFixed(2);

                              return Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey[900],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.product_name,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('Date: $orderDate', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                                    Text('Qty: ${order.product_quantity}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                                    Text('Revenue: GHS $revenue', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                                  ],
                                ),
                              );
                            },
                          ),
                          primaryYAxis: chart.NumericAxis(
                            axisLine: const chart.AxisLine(width: 0),
                            majorTickLines: const chart.MajorTickLines(size: 0),
                            numberFormat: NumberFormat.compactCurrency(symbol: "GHS "),
                            labelStyle: TextStyle(color: Colors.grey[600], fontSize: 10),
                          ),
                          primaryXAxis: chart.DateTimeAxis(
                            axisLine: const chart.AxisLine(width: 0),
                            majorGridLines: const chart.MajorGridLines(width: 0),
                            dateFormat: DateFormat.MMMd(),
                            labelStyle: TextStyle(color: Colors.grey[600], fontSize: 10),
                          ),
                          series: <chart.LineSeries<order_chart_model, DateTime>>[
                            chart.LineSeries<order_chart_model, DateTime>(
                              name: "Sales",
                              color: Colors.deepPurple,
                              dataSource: _filteredChartData,
                              xValueMapper: (data, _) => data.time,
                              yValueMapper: (data, _) => _calculateRevenue(data),
                              width: 3,
                              markerSettings: const chart.MarkerSettings(
                                isVisible: true,
                                height: 6,
                                width: 6,
                                color: Colors.deepPurple,
                                borderColor: Colors.white,
                                borderWidth: 2,
                              ),
                              dataLabelSettings: const chart.DataLabelSettings(isVisible: false),
                            ),
                          ],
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