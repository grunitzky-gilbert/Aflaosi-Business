import 'package:business/Home%20Screens/subscription_success.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentPendingScreen extends StatefulWidget {
  final String referralCode;
  final merchant_model vendor;
  final String reference; // Paystack transaction reference
  final String amount;
  final String authorization_url;

  const PaymentPendingScreen({
    Key? key,
    required this.reference,
    required this.amount,
    required this.referralCode,
    required this.vendor,
    required this.authorization_url,
  }) : super(key: key);

  @override
  State<PaymentPendingScreen> createState() => _PaymentPendingScreenState();
}

class _PaymentPendingScreenState extends State<PaymentPendingScreen> {
  bool _isChecking = true;
  String _statusMessage = "Verifying your payment...";

  @override
  void initState() {
    super.initState();
    _checkPaymentStatus();
  }

  Future<void> _checkPaymentStatus() async {
    // Simulate waiting or call your backend /verify endpoint here
    call_api api_calls = call_api();
    final response = await api_calls.verifySubscription(
      widget.reference,
      widget.vendor.authorization,
    );
    bool paymentSuccess =
        response['message'] == 'Subscription verified successfully'
        ? true
        : false; // Replace with your API response check

    if (paymentSuccess) {
      setState(() {
        _statusMessage = "Payment confirmed successfully!";
        _isChecking = false;
      });
      // Navigate to success page after a short delay
      Get.offAll(
        () => SubscriptionSuccessScreen(
          vendor: widget.vendor,
          amount: double.parse(widget.amount),
        ),
      );
    } else {
      setState(() {
        _statusMessage = response['message'];
        _isChecking = false;
        Get.back();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.2 : 0,
            right: kIsWeb ? size.width * 0.2 : 0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _isChecking
                  ? const CircularProgressIndicator(
                      color: Colors.deepPurple,
                      strokeWidth: 4,
                    )
                  : const Icon(
                      Icons.hourglass_empty,
                      color: Colors.orange,
                      size: 60,
                    ),
              const SizedBox(height: 24),
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Reference: ${widget.reference}",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                "Amount: \$${widget.amount}",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 40),
              if (!_isChecking)
                ElevatedButton.icon(
                  onPressed: () => _checkPaymentStatus(),
                  icon: const Icon(Icons.refresh),
                  label: const Text("Recheck Status"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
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
