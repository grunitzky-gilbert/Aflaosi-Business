import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/models/user_merchart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/plan_card.dart';
import 'package:business/Home Screens/paystack_payment_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  final merchant_model vendor;
  SubscriptionScreen({Key? key, required this.vendor}) : super(key: key);

  @override
  _SubscriptionScreenState createState() =>
      _SubscriptionScreenState(vendor: this.vendor);
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final merchant_model vendor;
  _SubscriptionScreenState({required this.vendor});
  String? selectedPlan;
  TextEditingController referralController = TextEditingController();

  final List<Map<String, dynamic>> plans = [
    {
      'name': 'Basic',
      'price': 60.0,
      'features': [
        'Listing',
        'Dashboard',
        'Sales Report',
        'Inventory Management',
        'Order Management',
        'Listing Performance',
        'Chat',
        'No Auction Dashboard',
        'Limited Advertisement',
      ],
    },
    {
      'name': 'Pro',
      'price': 140.0,
      'features': [
        'Listing',
        'Dashboard',
        'Sales Report',
        'Inventory Management',
        'Order Management',
        'Listing Performance',
        'Chat',
        'Auction Dashboard',
        'Unlimited Advertisement',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(
            "Choose Your Subscription Plan",
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: Colors.deepPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: Column(
          children: [
            const Text(
              "Select a plan to continue",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            // Subscription Plan Cards
            Expanded(
              child: ListView.builder(
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  final plan = plans[index];
                  return PlanCard(
                    name: plan['name'],
                    price: plan['price'],
                    features: plan['features'],
                    isSelected: selectedPlan == plan['name'],
                    onSelect: () {
                      setState(() {
                        selectedPlan = plan['name'];
                      });
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 16),
            CartButtonAnn(
              title: selectedPlan == null
                  ? "Select a Plan"
                  : "Proceed to Payment",
              press: () {
                /* Get.offAll(
                  () => PaystackPaymentScreen(
                    vendor: vendor,
                    planName: selectedPlan!,
                    amount: plans.firstWhere(
                      (p) => p['name'] == selectedPlan,
                    )['price'],
                    referralCode: vendor.referralCode,
                  ),
                );*/
              },
            ),
          ],
        ),
      ),
    );
  }
}
