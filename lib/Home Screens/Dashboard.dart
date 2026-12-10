import 'package:flutter/material.dart';
import 'package:business/Widgets/StatisticsBar_widget.dart';
import 'package:business/models/user_merchart.dart';

class Dashboard extends StatefulWidget {
  final int total_products;
  final int total_orders;
  final double total_asset;
  final double total_balance;
  final double stock;
  final merchant_model vendor;
  final List<Map<String, dynamic>> product_performance;
  final int wdelivery_products;
  final int delivery_products;
  final int delivery_completed;
  final int pending_order_wa;

  const Dashboard({
    Key? key,
    required this.product_performance,
    required this.total_products,
    required this.total_orders,
    required this.total_asset,
    required this.total_balance,
    required this.stock,
    required this.vendor,
    required this.wdelivery_products,
    required this.delivery_products,
    required this.delivery_completed,
    required this.pending_order_wa,
  }) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int vValue = 0;
  int oValue = 0;
  int wValue = 0;
  int cValue = 0;

  @override
  void initState() {
    super.initState();
    _calculatePerformanceMetrics();
  }

  @override
  void didUpdateWidget(covariant Dashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product_performance != widget.product_performance) {
      _calculatePerformanceMetrics();
    }
  }

  /// Aggregate performance statistics safely
  void _calculatePerformanceMetrics() {
    int v = 0, o = 0, w = 0, c = 0;

    for (var element in widget.product_performance) {
      v += int.tryParse("${element['visitor']}") ?? 0;
      o += int.tryParse("${element['phone_number']}") ?? 0;
      w += int.tryParse("${element['whatsapp']}") ?? 0;
      c += int.tryParse("${element['chat']}") ?? 0;
    }

    setState(() {
      vValue = v;
      oValue = o;
      wValue = w;
      cValue = c;
    });
  }

  String _formatCurrency(double amount) {
    return "GHS ${amount.toStringAsFixed(2)}";
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Executive Financial Summary Card
        _buildFinancialHeaderCard(),

        const SizedBox(height: 16),

        /// Store Performance Bar
        StatisticsBar(
          v_value: vValue,
          o_value: oValue,
          c_value: cValue,
          w_value: wValue,
        ),

        const SizedBox(height: 20),

        /// Order Fulfillment Pipeline
        Text(
          "Fulfillment Summary",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 10),
        _buildOrderFulfillmentGrid(),

        const SizedBox(height: 20),

        /// Inventory Overview
        Text(
          "Inventory Health",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 10),
        _buildInventoryGrid(),
      ],
    );
  }

  /// ---------------- UI SECTIONS ----------------

  Widget _buildFinancialHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepPurple, Color(0xFF7E57C2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'AVAILABLE BALANCE',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Verified Vendor',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _formatCurrency(widget.total_balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.white24, height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ESCROW FUNDS',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatCurrency(widget.total_asset),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 30, width: 1, color: Colors.white24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'STOCK VALUE',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatCurrency(widget.stock),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderFulfillmentGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double itemWidth = (constraints.maxWidth - 20) / 3;
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _modernStatTile(
                  title: 'Completed',
                  value: widget.delivery_completed.toString(),
                  accentColor: Colors.green,
                  icon: Icons.check_circle_outline,
                  width: itemWidth,
                ),
                _modernStatTile(
                  title: 'Accepted',
                  value: widget.total_orders.toString(),
                  accentColor: Colors.deepPurple,
                  icon: Icons.shopping_bag_outlined,
                  width: itemWidth,
                ),
                _modernStatTile(
                  title: 'Pending Delivery',
                  value: widget.wdelivery_products.toString(),
                  accentColor: Colors.orange,
                  icon: Icons.hourglass_empty_outlined,
                  width: itemWidth,
                ),
              ],
            ),
            _modernStatTile(
              title: 'Pending Order',
              value: widget.pending_order_wa.toString(),
              accentColor: Colors.orange,
              icon: Icons.hourglass_empty_outlined,
              width: itemWidth,
            ),
          ],
        );
      },
    );
  }

  Widget _buildInventoryGrid() {
    return Row(
      children: [
        Expanded(
          child: _metricCard(
            title: 'Delivering Now',
            value: widget.delivery_products.toString(),
            icon: Icons.local_shipping_outlined,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _metricCard(
            title: 'Total Active Products',
            value: widget.total_products.toString(),
            icon: Icons.inventory_2_outlined,
            color: Colors.teal,
          ),
        ),
      ],
    );
  }

  /// ---------------- REUSABLE COMPONENTS ----------------

  Widget _modernStatTile({
    required String title,
    required String value,
    required Color accentColor,
    required IconData icon,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 18, color: accentColor),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[850],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[850],
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
