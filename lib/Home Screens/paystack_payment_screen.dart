import 'dart:convert';

import 'package:business/Home%20Screens/PaymentPendingScreen.dart';
import 'package:business/Home%20Screens/PaystackWebViewScreen.dart';
import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'subscription_success.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

class PaystackPaymentScreen extends StatelessWidget {
  final String seller_uid;
  final String seller_name;
  final String agent_name;
  final String agent_uid;
  final double serviceFee;
  final String booking_id;
  final merchant_model merchant;

  const PaystackPaymentScreen({
    required this.seller_uid,
    required this.seller_name,
    required this.agent_name,
    required this.agent_uid,
    required this.serviceFee,
    required this.booking_id,
    required this.merchant
  });

  void _startVerificationPolling(String reference, BuildContext context) async {
    bool paymentVerified = false;
    int attempts = 0;
    int maxAttempts = 15;

    call_api api_calls = call_api();

    while (!paymentVerified && attempts < maxAttempts) {
      await Future.delayed(const Duration(seconds: 2));

      try {
        final response = await api_calls.verifySubscription(
          reference,
          merchant.authorization,
        );

        bool success =
            response['message'] == 'Service fee verified successfully';

        if (success) {
          paymentVerified = true;

          if (!context.mounted) return;

          // Go to success screen
          Get.offAll(
            () => SubscriptionSuccessScreen(
              vendor: merchant,
              amount: serviceFee,
            ),
          );
          return;
        }
      } catch (e) {
        print("Polling error: $e");
      }

      attempts++;
    }

    // Only run AFTER polling is totally done
    if (context.mounted && !paymentVerified) {
      customSnackBar("Payment", "Payment not completed", Palette.warning);
      if (context.mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _checkPaymentStatus(String reference) async {
    // Simulate waiting or call your backend /verify endpoint here
    call_api api_calls = call_api();
    final response = await api_calls.verifySubscription(
      reference,
      merchant.authorization,
    );
    bool paymentSuccess =
        response['message'] == 'Service fee verified successfully'
        ? true
        : false; // Replace with your API response check

    if (paymentSuccess) {
      // Navigate to success page after a short delay
      Get.offAll(
        () => SubscriptionSuccessScreen(
          vendor: merchant,
          amount: serviceFee,
        ),
      );
    } else {
      customSnackBar(
        "Info",
        "Payment not yet confirmed. Please wait or try again.",
        Palette.warning,
      );
      Get.back();
    }
  }

  Future<void> processPayment(BuildContext context) async {
    // Show loader dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
    call_api call_api_instance = call_api();
       
    Map<String, dynamic> mapResponse = await call_api_instance.addSubscriber(
      merchant.merchant_uid,
      merchant.merchant_email,
      agent_uid,
      serviceFee,
      merchant.authorization,
      booking_id,
    );
    if (mapResponse['message'] == true) {
      if (Navigator.canPop(context)) Navigator.of(context).pop();
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        Get.to(
          () => PaystackWebViewScreen(
            referralCode: agent_uid,
            vendor: merchant,
            merchantId: merchant.merchant_uid,
            reference:
                mapResponse['reference'], // Paystack transaction reference
            amount: "${serviceFee}",
            checkoutUrl: mapResponse['authorization_url'],
          ),
        );
      } else if (kIsWeb) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          // Launch Paystack payment window
          await launchUrl(
            Uri.parse(mapResponse['authorization_url']),
            mode: LaunchMode.externalApplication,
          );

          // Start monitoring payment
          _startVerificationPolling(mapResponse['reference'], context);
        });
      } else if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await launchUrl(
            Uri.parse(mapResponse['authorization_url']),
            mode: LaunchMode.externalApplication,
          );
          _startVerificationPolling(mapResponse['reference'], context);
          Navigator.pop(context, true);
        });
      } else {
        customSnackBar("Error!", "Unsupported platform", Palette.error);
        if (Navigator.canPop(context)) Navigator.of(context).pop();
      }
    } else {

      customSnackBar(
        "Error!!",
        "Failed to initialize payment. Try again after new hours",
        Palette.error,
      );
      if (Navigator.canPop(context)) Navigator.of(context).pop();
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
         title: const Text(
          "ORDER SERVICE FEE PAYMENT",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.1 : 0,
          right: kIsWeb ? size.width * 0.1 : 0,
        ),
        child: Column(
          children: [

               
            Text("Offline Order Id:${booking_id}", style: const TextStyle(fontSize: 20)),
            Text("Fee Payable: GHS${serviceFee.toStringAsFixed(2)}"),
            const SizedBox(height: 20),
            CartButtonAnn(
              press: () => processPayment(context),
              title: "Pay Now",
            ),
          ],
        ),
      ),
    );
  }
}
