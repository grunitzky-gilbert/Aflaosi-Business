import 'package:business/controller/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:badges/badges.dart' as badge;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:business/Widgets/PendingPaymentsSection.dart';
import 'package:business/Home%20Screens/notification_inbox.dart';
import 'package:business/Home Screens/walletScreen.dart';
import 'package:business/bookings/PendingBookingsScreen.dart';
import 'package:business/models/user_merchart.dart';

import 'package:business/Home Screens/Dashboard.dart';
import 'package:business/Home Screens/HeroSection.dart';
import 'package:business/Home Screens/OrderManagement.dart';
import 'package:business/Home Screens/ProductManagement.dart';
import 'package:business/Home Screens/auctionHome.dart';
import 'package:business/Home Screens/merchant_settings.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/addProductScreen/choose_product_to_add_screen.dart';
import 'package:business/followerAndChat/follower_list.dart';
import 'package:business/models/order_chart_data.dart';
import 'package:business/performance/storePerformance.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:flutter/services.dart'; // Required for Clipboard.setData

class VendorHomePage extends StatefulWidget {
  final merchant_model vendor;

  const VendorHomePage({Key? key, required this.vendor}) : super(key: key);

  @override
  State<VendorHomePage> createState() => _VendorHomePageState();
}

class _VendorHomePageState extends State<VendorHomePage> {
  late final merchant_model vendor;
  final call_api callCenter = call_api();

  /// State Flags
  bool _isLoading = true;
  int _selectedIndex = 0;

  /// Dashboard Metrics
  int totalProducts = 0;
  int totalOrders = 0;
  double totalStock = 0.0;
  double escrowValue = 0.0;

  int wdeliveryProducts = 0;
  int deliveryProducts = 0;
  int deliveryCompleted = 0;
  int pendingOrder_wa = 0;

  /// Data Containers
  final List<Map<String, dynamic>> productOrdered = [];
  final List<order_chart_model> orderStat = [];
  final List<Map<String, dynamic>> storeStat = [];
  final List<Map<String, dynamic>> inboxMessage = [];
  final List<dynamic> pendingOrders = [];

  @override
  void initState() {
    super.initState();
    vendor = widget.vendor;
    _loadAllData();
  }

  String _getStoreFrontUrl() {
    // Replace with your actual domain and vendor property (e.g., merchant_uid or store_slug)
    // Convert business name to lower case and replace spaces with hyphens
    final rawName = (vendor.business_name ?? 'shop')
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '-');

    // URL encode in case there are special characters
    final formattedName = Uri.encodeComponent(rawName);
    final storeId = vendor.merchant_uid;

    return "https://aflaosi.com/storesHomePage/$formattedName/$storeId";
  }

  /// Consolidated Data Fetching
  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);

    try {
      await Future.wait([
        _fetchStock(),
        _fetchOrders(),
        _fetchOrderStats(),
        _fetchStoreStats(),
        _fetchInbox(),
        _fetchPendingPayments(),
      ]);
    } catch (e) {
      debugPrint("Dashboard load error: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchPendingPayments() async {
    final res = await callCenter.getPendingPayments(
      vendor.authorization,
      vendor.authorization,
    );
    if (res['message'] == "Retrieved" && res['data'] != null) {
      setState(() {
        pendingOrders.addAll(List.from(res['data']));
      });
    }
  }

  Future<void> _fetchOrders() async {
    final res = await callCenter.getOrder(
      vendor.merchant_uid,
      vendor.authorization,
    );
    if (res['message'] == "order retrieved successfully" &&
        res['data'] != null) {
      productOrdered.clear();
      for (var element in res['data']) {
        productOrdered.add(element);
      }
      _calculateOrderMetrics();
    }
  }

  Future<void> _fetchStoreStats() async {
    final res = await callCenter.getStorePerformance(
      vendor.merchant_uid,
      vendor.authorization,
    );
    if (res['message'] == 'Product performance retrieved' &&
        res['data'] != null) {
      storeStat.clear();
      storeStat.addAll(List<Map<String, dynamic>>.from(res['data']));
    }
  }

  Future<void> _fetchStock() async {
    final res = await callCenter.getStock(
      vendor.merchant_uid,
      vendor.authorization,
    );
    if (res['message'] == 'Retrieved' && res['data'] != null) {
      setState(() {
        totalProducts =
            int.tryParse(res['data']['grand_total_items']?.toString() ?? "0") ??
            0;
        totalStock =
            double.tryParse(
              res['data']['grand_total_value']?.toString() ?? "0",
            ) ??
            0.0;
      });
    }
  }

  Future<void> _fetchOrderStats() async {
    final res = await callCenter.getOrderStats(
      vendor.merchant_uid,
      vendor.authorization,
    );
    if (res["message"] == "Data retrieved" && res['data'] != null) {
      orderStat.clear();
      for (var element in res['data']) {
        orderStat.add(order_chart_model.fromJson(element));
      }
    }
  }

  Future<void> _fetchInbox() async {
    final res = await callCenter.getInbox(
      vendor.merchant_uid,
      vendor.authorization,
    );
    if (res['message'] == "Inbox retrieved" && res['data'] != null) {
      inboxMessage.clear();
      inboxMessage.addAll(List<Map<String, dynamic>>.from(res['data']));
    }
  }

  void _calculateOrderMetrics() {
    if (productOrdered.isEmpty || productOrdered[0]['items'] == null) return;

    final List items = productOrdered[0]['items'];

    setState(() {
      escrowValue = items
          .where((e) => e['status'] != "delivered")
          .fold(
            0.0,
            (sum, e) =>
                sum +
                ((e['product_price'] ?? 0) * (e['product_quantity'] ?? 0)),
          );

      wdeliveryProducts = items.where((e) => e['status'] == "accepted").length;
      deliveryProducts = items.where((e) => e['status'] == "delivering").length;
      deliveryCompleted = items.where((e) => e['status'] == "delivered").length;
      pendingOrder_wa = items.where((e) => e['status'] == "pending").length;
      totalOrders = items.length;
    });
  }

  Future<void> _launchWhatsApp() async {
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/233546343566?text=Hello%20Aflaosi%20Support,%20I%20need%20assistance.',
    );

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        throw 'WhatsApp not installed';
      }
    } catch (e) {
      if (mounted) {
        customSnackBar("Error", "Unable to open WhatsApp.", Palette.error);
      }
    }
  }

  Widget _buildStoreFrontBanner() {
    final String storeUrl = _getStoreFrontUrl();

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade700, Colors.indigo.shade600],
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
            children: [
              const Icon(Icons.storefront, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              const Text(
                "Your Storefront Link",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.shade400.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.greenAccent.shade400,
                    width: 0.8,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Colors.greenAccent, size: 8),
                    SizedBox(width: 4),
                    Text(
                      "Live",
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    storeUrl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: storeUrl));
                    customSnackBar(
                      "Copied",
                      "Store link copied to clipboard!",
                      Palette.success,
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(4.0),
                    child: Icon(Icons.copy, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final Uri url = Uri.parse(storeUrl);
                    if (await canLaunchUrl(url)) {
                      await launchUrl(
                        url,
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      customSnackBar(
                        "Error",
                        "Could not open store link.",
                        Palette.error,
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text("Preview Store"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProviderInstance = context.watch<userProvider>();
    //vendor = userProviderInstance.currentUser!;

    if (_isLoading) {
      return Scaffold(body: Center(child: LoadingView()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _loadAllData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Main Metric Overview
                  Dashboard(
                    total_products: totalProducts,
                    total_orders: totalOrders,
                    total_asset: escrowValue,
                    total_balance: vendor.balance,
                    stock: totalStock,
                    vendor: vendor,
                    product_performance: storeStat,
                    wdelivery_products: wdeliveryProducts,
                    delivery_products: deliveryProducts,
                    delivery_completed: deliveryCompleted,
                    pending_order_wa: pendingOrder_wa,
                  ),

                  /// Pending Alerts Section
                  if (pendingOrders.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    PendingPaymentsSection(
                      pendingOrders: pendingOrders,
                      authorizationToken: vendor.authorization,
                      user: vendor,
                    ),
                  ],
                  const SizedBox(height: 10),

                  /// NEW: Storefront Banner
                  _buildStoreFrontBanner(),
                  const SizedBox(height: 20),

                  /// Quick Management Hub
                  Text(
                    "Quick Actions",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildQuickActionGrid(),

                  const SizedBox(height: 24),

                  /// Analytics & Charts
                  Text(
                    "Analytics & Reports",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 12),
                  HeroSection(order_chart_data: orderStat),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _launchWhatsApp,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.support_agent),
        label: const Text("Support"),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.deepPurple,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MERCHANT PORTAL',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white70,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            vendor.business_name ?? 'Dashboard',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        badge.Badge(
          position: badge.BadgePosition.topEnd(top: 8, end: 8),
          badgeContent: Text(
            '${inboxMessage.length}',
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {
              Get.to(() => NotificationInbox(notifications: inboxMessage));
            },
          ),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
          onPressed: () {
            Get.to(() => ProfileSettingsScreen(vender: vendor));
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildQuickActionGrid() {
    final actions = [
      {
        'title': 'Add Stock',
        'icon': Icons.add_business_outlined,
        'color': Colors.blue,
        'onTap': () {
          Get.to(() => add_cattegory_screen(vendor: vendor));
        },
      },
      {
        'title': 'Products',
        'icon': Icons.inventory_2_outlined,
        'color': Colors.orange,
        'onTap': () {
          Get.to(() => ProductManagement(vendor: vendor));
        },
      },
      {
        'title': 'Orders',
        'icon': Icons.local_shipping_outlined,
        'color': Colors.green,
        'onTap': () {
          Get.to(() => OrderManagement(orders: productOrdered, vendor: vendor));
        },
      },
      {
        'title': 'Auctions',
        'icon': Icons.gavel_outlined,
        'color': Colors.purple,
        'onTap': () {
          Get.to(() => auctionHome(vendor: vendor));
        },
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final item = actions[index];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          elevation: 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: item['onTap'] as VoidCallback,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: (item['color'] as Color).withOpacity(0.1),
                    child: Icon(
                      item['icon'] as IconData,
                      color: item['color'] as Color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item['title'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: Colors.deepPurple,
      unselectedItemColor: Colors.grey,
      currentIndex: _selectedIndex,
      onTap: _onBottomNavTap,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.analytics_outlined),
          activeIcon: Icon(Icons.analytics),
          label: "Performance",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          activeIcon: Icon(Icons.shopping_bag),
          label: "Orders",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          activeIcon: Icon(Icons.people),
          label: "Followers",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet_outlined),
          activeIcon: Icon(Icons.account_balance_wallet),
          label: "Wallet",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_outlined),
          activeIcon: Icon(Icons.assignment),
          label: "Inspections",
        ),
      ],
    );
  }

  void _onBottomNavTap(int index) async {
    setState(() => _selectedIndex = index);

    switch (index) {
      case 0:
        final value = await callCenter.getStorePerformance(
          vendor.merchant_uid,
          vendor.authorization,
        );
        if (value['message'] == 'Product performance retrieved') {
          Get.to(
            () => PerformanceDashboard(
              vender: vendor,
              product_performance: value['data'],
            ),
          );
        } else {
          customSnackBar("Error", value['message'], Palette.error);
        }
        break;
      case 1:
        Get.to(() => OrderManagement(orders: productOrdered, vendor: vendor));
        break;
      case 2:
        Get.to(() => followers(vendor: vendor));
        break;
      case 3:
        Get.to(() => walletScreen(vendor: vendor));
        break;
      case 4:
        Get.to(() => PendingBookingsScreen(vender: vendor));
        break;
    }
  }
}
