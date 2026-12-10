import 'dart:convert';
import 'package:business/Home%20Screens/landingFooter.dart';
import 'package:business/Home%20Screens/subscription_screen.dart';
import 'package:business/Widgets/PlanCard.dart';
import 'package:business/controller/user_provider.dart';
import 'package:business/dashboard/home.dart';
import 'package:business/doc/FAQPage.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:business/theme/palette.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/authentication/login.dart';
import 'package:business/authentication/register.dart';
import 'package:provider/provider.dart';

class LandingPage extends StatefulWidget {
  static const String routeName = '/';
  static Route route() {
    return MaterialPageRoute(
      settings: RouteSettings(name: routeName),
      builder: (_) => LandingPage(),
    );
  }

  const LandingPage({super.key});

  @override
  _LandingPageState createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with TickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _fadeController;

  // State variable for the Interactive Payout Calculator
  double _calculatorItemPrice = 500.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeController.forward();
    getUser();
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    final Uri whatsappUri = Uri.parse(
      'https://wa.me/233546343566?text=Hello%20Aflaosi%20Support,%20I%20need%20some%20help.',
    );

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch WhatsApp';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to open WhatsApp. Please ensure the app is installed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> checkSharedPreferencesSize() async {
  final prefs = await SharedPreferences.getInstance();
  final keys = prefs.getKeys();
  
  int totalBytes = 0;
  Map<String, dynamic> summary = {};

  for (String key in keys) {
    final value = prefs.get(key);
    // Convert each entry to JSON string to measure its approximate byte length
    final entrySize = utf8.encode(jsonEncode({key: value})).length;
    totalBytes += entrySize;
    
    if (entrySize > 1024 * 1024) {
      print('Large key detected: $key (~${(entrySize / (1024 * 1024)).toStringAsFixed(2)} MB)');
    }
  }

  print('Total SharedPreferences Size: ${(totalBytes / (1024 * 1024)).toStringAsFixed(2)} MB');
}

  getUser() async {
   // final userProviderInstance = context.read<userProvider>();
    //if (userProviderInstance.currentUser != null) return;
    call_api call_center = call_api();

    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('user');

    if (jsonString != null) {
      Map<String, dynamic> user = jsonDecode(jsonString);

      bool status = await call_center.checkAccount(user['merchant_uid']);
      final agent2 = await call_center.getBusiness(user['merchant_uid']);
      if (status && agent2['message'] == 'Data retrieved') {
        
       merchant_model business = merchant_model.fromJson(agent2['data']);


        customSnackBar(
          "Hi ${business.business_name},",
          "Welcome back",
          Palette.success,
        );

        merchant_model initialUser2 = merchant_model.fromJson(agent2['data']);
       // userProviderInstance.updateUser(initialUser2);

        Get.offAll(() => VendorHomePage(vendor: initialUser2));
      } else if (!status) {
        customSnackBar(
          "Hi ${user['business_name']},",
          "Please your account has been suspended. Contact Admin",
          Palette.success,
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isDesktop = size.width > 900;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: kIsWeb ? size.width * 0.08 : 16,
            vertical: 16,
          ),
          child: Column(
            children: [
              _buildHeroSection(size, isDesktop),
              _buildStatsSection(),
              _buildBenefitsSection(isDesktop),
              _buildInteractiveCalculator(), // Interactive Calculator Section
              _buildHowItWorks(isDesktop),
              _buildInteractiveFAQs(), // New Interactive Expandable FAQ Section
              _buildCTASection(),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aflaosi Business Headquarters',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                        Text(
                          'Torgbui Sedro Avenue,',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                        Text(
                          'Viepe, Volta Region',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Contact Us',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                        Text(
                          'Email: support@aflaosi.com',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                        Text(
                          'Phone: +233 20 134 6402',
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildFooter(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _launchWhatsApp(context),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        tooltip: 'Chat on WhatsApp',
        child: const Icon(Icons.chat),
      ),
    );
  }

  Widget _buildHeroSection(Size size, bool isDesktop) {
    return Container(
      height: size.height * 0.45,
      width: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/home.gif"),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.85),
              Colors.black.withOpacity(0.5),
              Colors.white,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeTransition(
              opacity: _fadeController,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Sell Securely, Scale Beyond Borders',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isDesktop ? 48 : 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '0% subscription fees. Completely risk-free escrow protection for local merchants.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ),
            const SizedBox(height: 30),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                _heroButton(
                  "Start Selling Now",
                  Colors.deepPurpleAccent,
                  () => Get.to(() => RegisterScreen()),
                ),
                _heroButton(
                  "Merchant Login",
                  Colors.white.withOpacity(0.2),
                  () {
                    Get.to(() => LoginScreen());
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroButton(String text, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Wrap(
        spacing: 60,
        runSpacing: 30,
        alignment: WrapAlignment.center,
        children: [
          _statItem("0% Monthly", "Subscription Cost"),
          _statItem("6% Flat", "Service Fee Per Sale"),
          _statItem("+8% Paid", "Delivery Support Bonus"),
        ],
      ),
    );
  }

  Widget _statItem(String title, String sub) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(height: 4),
        Text(sub, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      ],
    );
  }

  Widget _buildBenefitsSection(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 10),
      child: Column(
        children: [
          const Text(
            "Why Partner With Aflaosi Business?",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isDesktop ? 2 : 1,
            childAspectRatio: isDesktop ? 1.6 : 2.0,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            children: [
              _benefitCard(
                Icons.money_off,
                "No Upfront Subscriptions",
                "Completely free to register, list items, and manage your inventory. No recurring monthly or yearly hidden subscription plans.",
              ),
              _benefitCard(
                Icons.local_shipping_outlined,
                "8% Delivery Cost Coverage",
                "Never pay out of pocket for shipping logistics. For every order you receive, Aflaosi awards you an extra 8% of the subtotal explicitly to cover your item delivery costs.",
              ),
              _benefitCard(
                Icons.gpp_good_outlined,
                "Bulletproof Escrow Protection",
                "Once an order occurs, our secure escrow is activated . Seller is rest assured that funds are collected immediately, locked safely, and released the moment delivery is confirmed by the buyer .",
              ),
              _benefitCard(
                Icons.payments_outlined,
                "Flexible Withdrawals",
                "Once the buyer confirms receipt, the sale revenue is instantly released into your merchant wallet balance, ready to be withdrawn at any time .",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _benefitCard(IconData icon, String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.deepPurple.withOpacity(0.08),
                child: Icon(icon, color: Colors.deepPurple, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Text(
              desc,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // NEW INTERACTIVE CALCULATOR SECTION
  Widget _buildInteractiveCalculator() {
    double deliveryAllowance = _calculatorItemPrice * 0.08;
    double total = deliveryAllowance + _calculatorItemPrice;
    double platformFee = total * 0.06;

    double netPayout = total - platformFee;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 30),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade900, Colors.indigo.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text(
            "Interactive Payout Calculator",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Drag the slider to calculate exactly how much you take home on a sale.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 30),

          // Sliding Controller
          Text(
            "Your Listing Price: GHS ${_calculatorItemPrice.toStringAsFixed(2)}",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Slider(
            value: _calculatorItemPrice,
            min: 50.0,
            max: 5000.0,
            divisions: 99,
            activeColor: Colors.greenAccent,
            inactiveColor: Colors.white24,
            label: "GHS ${_calculatorItemPrice.toStringAsFixed(0)}",
            onChanged: (double val) {
              setState(() {
                _calculatorItemPrice = val;
              });
            },
          ),
          const SizedBox(height: 20),

          // Math Breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _calculatorRow(
                  "Item Subtotal",
                  "GHS ${_calculatorItemPrice.toStringAsFixed(2)}",
                  Colors.white,
                ),
                const Divider(color: Colors.white12),
                _calculatorRow(
                  "Delivery Fee Allowance (+8%)",
                  "+ GHS ${deliveryAllowance.toStringAsFixed(2)}",
                  Colors.greenAccent,
                ),
                const Divider(color: Colors.white12),
                _calculatorRow(
                  "Platform Service Fee (6%)",
                  "- GHS ${platformFee.toStringAsFixed(2)}",
                  Colors.redAccent,
                ),

                const Divider(color: Colors.white12),
                _calculatorRow(
                  "Your Net Payout (Escrow)",
                  "GHS ${netPayout.toStringAsFixed(2)}",
                  Colors.greenAccent,
                  isBold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: Colors.greenAccent, size: 14),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  "Notice: The 8% allowance directly neutralizes our 6% fee and funds your delivery!",
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calculatorRow(
    String title,
    String value,
    Color valueColor, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorks(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: Colors.grey[50],
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          const Text(
            "How Aflaosi Business Works For You",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          Wrap(
            spacing: 20,
            runSpacing: 25,
            alignment: WrapAlignment.center,
            children: [
              _stepItem(
                "01",
                "Register Store",
                "Sign up in 3 minutes. Zero setup cost.",
              ),
              _stepItem(
                "02",
                "Deliver Items",
                "Get 8% extra on top of your orders to fully cover logistics and distribution expenses.",
              ),
              _stepItem(
                "03",
                "Withdraw Instantly",
                "Buyer confirms item delivery, and funds enter your wallet immediately .",
              ),
            ],
          ),
          const SizedBox(height: 40),
          const Text(
            'Simple, Transparent Platform Fees',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'We win only when you win. No monthly bills.',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),

          // Central Pricing & Fair Play Card
          Card(
            elevation: 0,
            color: Colors.deepPurple.withOpacity(0.03),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.deepPurple.withOpacity(0.12)),
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 650),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Ecosystem Transaction Fee',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '6% Per Sale',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),

                  _buildFeatureItem(
                    Icons.check_circle_outline,
                    '6% Flat Fee applies to BOTH online direct checkouts & verified offline transactions.',
                  ),
                  _buildFeatureItem(
                    Icons.local_shipping_outlined,
                    'Earn 8% Delivery Allowance: For every order successfully made, you automatically receive an additional 8% of the subtotal to manage physical dispatch operations seamlessly.',
                  ),
                  _buildFeatureItem(
                    Icons.lock_outline,
                    'Full Escrow security protection is automatically active for all customer transactions .',
                  ),
                  _buildFeatureItem(
                    Icons.wallet,
                    'Earnings go straight to your balance with 24/7 instant withdrawal availability .',
                  ),

                  const SizedBox(height: 20),
                  // Strict Policy Callout Container to warn users legally
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.withOpacity(0.15)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.gavel, color: Colors.red, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(
                                  text: "Compliance Policy: ",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      "To ensure ecosystem integrity, failure to pay our platform service fee on direct or offline sales will result in the immediate and permanent suspension of your merchant account . Suspended users are restricted from creating accounts or using Aflaosi services ever again .",
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // NEW INTERACTIVE ACCORDION FAQS
  Widget _buildInteractiveFAQs() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 700),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 8),
      child: Column(
        children: [
          const Text(
            "Frequently Asked Questions",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _faqTile(
            "How does the Escrow mechanism protect me?",
            "Once an order is created, the system locks the buyer's funds securely . You dispatch the item knowing payment is completely guaranteed. Once the buyer receives and confirms the item, funds are immediately released to your withdrawable balance .",
          ),
          _faqTile(
            "Why is there a 6% fee for offline sales?",
            "Whether a sale occurs directly online or offline via visual partner coordination, you are utilizing the platform's escrow services, inspection networks, and transaction security models. Both pathways attract a flat 6% platform service fee .",
          ),
          _faqTile(
            "What happens if I fail to pay the service fee?",
            "Platform circumvention is a direct policy violation. Failure to clear service fees results in instantaneous merchant account suspension . Suspended merchants are barred from registering new accounts or accessing any Aflaosi digital tools permanently .",
          ),
          _faqTile(
            "Do I really get 8% extra for delivery?",
            "Yes! To prevent delivery expenses from eating into your retail margins, Aflaosi automatically calculates 8% of the transaction subtotal and deposits it to your wallet payout specifically to cover logistics.",
          ),
        ],
      ),
    );
  }

  Widget _faqTile(String question, String answer) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13.5,
            color: Colors.black87,
          ),
        ),
        iconColor: Colors.deepPurple,
        collapsedIconColor: Colors.grey,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Text(
              answer,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.deepPurple, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepItem(String num, String title, String desc) {
    return Container(
      width: 240,
      child: Column(
        children: [
          Text(
            num,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple.withOpacity(0.15),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12.5,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCTASection() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 30, horizontal: 10),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepPurple, Colors.indigo],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            "Scale Your Business Safely Today",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Set up your catalog, unlock escrow verification, and protect your margins .",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepPurple,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: () => Get.to(() => RegisterScreen()),
            child: const Text(
              "Register Free Store",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 15),
          const Text(
            "© 2026 Aflaosi Business. Proudly African.",
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 10),
          MenuItems(),
        ],
      ),
    );
  }
}

class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;

  const ResponsiveRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
