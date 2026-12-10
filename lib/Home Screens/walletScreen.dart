import 'dart:convert';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/controller/user_provider.dart';
import 'package:business/dashboard/home.dart';
import 'package:business/theme/palette.dart';
import 'package:http/http.dart' as http;
import 'package:business/Widgets/loading_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';

class walletScreen extends StatefulWidget {
  final merchant_model vendor;
  walletScreen({required this.vendor});

  @override
  State<walletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<walletScreen>
    with SingleTickerProviderStateMixin {
  final call_api callCenter = call_api();
  List<dynamic> transactions = [];
  bool _isLoading = false;
  DateTime? previousPaymentDate;
  DateTime? nextPaymentDate;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  requestMerchantWithdrawal({
    required String merchantUid,
    required double amount,
  }) async {
    final Uri url = Uri.parse('https://aflaosi.com/api/merchant/withdrawal');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'authorization': "Bearer ${widget.vendor.authorization}",
        },
        body: jsonEncode({
          'merchant_uid': merchantUid,
          'amount': amount
              .toString(), // The backend parses it from string safely
        }),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString('user');
      if (jsonString != null) {
        Map<String, dynamic> business = widget.vendor.toMap();
        if (responseData['success'] == true && business != null) {
          business['balance'] = 0.0;
          //final usr_str_data = jsonEncode(business);
          merchant_model buz = merchant_model.fromJson(business);
          // prefs.setString("user", usr_str_data);
          //Provider.of<userProvider>(context, listen: false).updateUser(buz);
          customSnackBar(
            "Response",
            responseData['success'] == true
                ? "Withdrawal initiated. Your money will be available in your account within the next 48hrs"
                : "Error initiating withdrawal. Please try again",
            responseData['success'] == true ? Palette.success : Palette.error,
          );
          Get.offAll(() => VendorHomePage(vendor: buz));
        } else {
          customSnackBar(
            "Response",
            responseData['success'] == true
                ? "Withdrawal initiated. Your money will be available in your account within the next 48hrs"
                : "Error initiating withdrawal. Please try again",
            responseData['success'] == true ? Palette.success : Palette.error,
          );
        }
      }

      //return responseData;
    } catch (error) {
      customSnackBar(
        "Response",
        'Network connection failed: ${error.toString()}',
        Palette.error,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    setDate();
    _loadBusiness();

    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _slideAnimation =
        Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: const Offset(0, 0),
        ).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void setDate() {
    DateTime now = DateTime.now();
    if (now.day == 1) {
      previousPaymentDate = DateTime(now.year, now.month - 1, 1);
      nextPaymentDate = DateTime(now.year, now.month + 1, 1);
    } else {
      previousPaymentDate = DateTime(now.year, now.month, 1);
      nextPaymentDate = DateTime(now.year, now.month + 1, 1);
    }
  }

  String formatDate(DateTime date) {
    return "${date.day} ${_monthName(date.month)} ${date.year}";
  }

  String _monthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month];
  }

  Future<void> _loadBusiness() async {
    setState(() => _isLoading = true);
    try {
      Map<String, dynamic> valueNx = await callCenter.getBusinessTransaction(
        widget.vendor.merchant_uid,
        widget.vendor.authorization,
      );

      if (valueNx['message'] == "Transaction Retrieved") {
        setState(() {
          transactions.addAll(valueNx['data'] ?? []);
        });
      } else {
        transactions = [];
      }
    } catch (e) {
      print("Error loading data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text("WALLET", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _loadBusiness,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: size.width > 1200 ? size.width * 0.2 : 16,
              vertical: 16,
            ),
            child: Column(
              children: [
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: _buildSummaryRow(),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Transactions",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(thickness: 1.5),
                const SizedBox(height: 8),
                _isLoading
                    ? LoadingView()
                    : transactions.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              size: 60,
                              color: Colors.deepPurple,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "No transactions yet",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        // Try to remove shrinkWrap/physics by giving this a fixed height parent,
                        // or migrate the page to a CustomScrollView + SliverList for peak performance.
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final tx = transactions[index];

                          // 1. Extract state values early to maximize readability
                          final String txType =
                              tx['transaction_type']?.toString() ?? '';
                          final bool isCredit = txType.toLowerCase() == "order";
                          final String status =
                              tx['status']?.toString() ?? 'escrow';

                          return MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: isCredit
                                    ? Colors.green.shade50
                                    : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.15),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: isCredit
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,
                                  child: Icon(
                                    isCredit
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    color: isCredit
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                  ),
                                ),
                                title: Text(
                                  txType.toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                subtitle: Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: status.toLowerCase() == 'paid'
                                        ? Colors.green.shade700
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                trailing: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "GHS ${tx['amount']}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: isCredit
                                            ? Colors.green.shade700
                                            : Colors.red.shade700,
                                      ),
                                    ),

                                    const SizedBox(height: 4),
                                    Text(
                                      DateFormat('MMM dd, yyyy').format(
                                        DateTime.parse(tx['date'].toString()),
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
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

  Widget _buildSummaryRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildInfoCard(
          icon: Icons.arrow_upward,
          iconColor: Colors.green,
          title: "Earnings",
          value: "GHS${widget.vendor.balance}",
        ),
        const SizedBox(width: 10),
        _buildInfoCard(
          icon: Icons.remove,
          iconColor: Colors.red,
          title: "Liability",
          value: "GHS0.00",
        ),
        const SizedBox(width: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount Payable',
                  style: TextStyle(
                    color: const Color.fromARGB(255, 70, 68, 68),
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "GHS${widget.vendor.balance}",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () {
                // TODO: withdraw flow
                if (widget.vendor.balance > 50) {
                  requestMerchantWithdrawal(
                    amount: widget.vendor.balance,
                    merchantUid: widget.vendor.merchant_uid,
                  );
                } else {
                  customSnackBar(
                    "Hi ${widget.vendor.business_name},",
                    "Minimum withdrawal is GHS50",
                    Palette.error,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Withdraw', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    bool isHighlight = false,
  }) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        shadowColor: Colors.deepPurple.withOpacity(0.2),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, color: iconColor, size: 36),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  color: isHighlight ? Colors.deepPurple : Colors.black87,
                  fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateAndType() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Expanded(
          child: Text(
            "Transaction type",
            style: TextStyle(
              fontSize: 12,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Text(
            "Amount (GHS)",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Text(
            "Date",
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Text(
            "Status",
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
