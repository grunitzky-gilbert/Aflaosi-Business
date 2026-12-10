import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/authentication/login.dart';
import 'package:business/dashboard/home.dart';
import 'package:business/models/user_merchart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubscriptionSuccessScreen extends StatelessWidget {
  final double amount;
  final merchant_model vendor;

  const SubscriptionSuccessScreen({
    required this.amount,
    required this.vendor,
  });

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text("Subscription Successful",style: TextStyle(color:Colors.white))),
        backgroundColor: Colors.deepPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.2 : 0,
            right: kIsWeb ? size.width * 0.2 : 0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 80),
              const SizedBox(height: 20),
              Text(
                "You’ve successfully paid our %6 service fee",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Amount:GHS${amount.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              CartButtonAnn(
                press: () {
                  Get.offAll(() => LoginScreen());
                },
                title: "Login",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
