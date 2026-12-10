import 'package:business/Home%20Screens/PaymentPendingScreen.dart';
import 'package:business/models/user_merchart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaystackWebViewScreen extends StatefulWidget {
  final String checkoutUrl;
  final String merchantId;
  final String referralCode;
  final merchant_model vendor;
  final String reference; // Paystack transaction reference
  final String amount;

  const PaystackWebViewScreen({
    Key? key,
    required this.checkoutUrl,
    required this.merchantId,
    required this.referralCode,
    required this.vendor,
    required this.reference,
    required this.amount,
  }) : super(key: key);

  @override
  State<PaystackWebViewScreen> createState() => _PaystackWebViewScreenState();
}

class _PaystackWebViewScreenState extends State<PaystackWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasNavigatedToVerify = false;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;

            //  Handle successful payment verification redirect
            if (url.contains('/subscription/verify')) {
              final uri = Uri.parse(url);
              final reference2 = uri.queryParameters['reference'];
              //final merchantId = uri.queryParameters['merchantId'];
              _hasNavigatedToVerify = true;
              Get.to(
                () => PaymentPendingScreen(
                  referralCode: widget.referralCode,
                  vendor: widget.vendor,
                  reference: reference2!, // Paystack transaction reference
                  amount: "${widget.amount}",
                  authorization_url: "",
                ),
              );

              return NavigationDecision.prevent;
            }

            // Handle Paystack redirect on failure or cancellation
            if (url.contains('status=failed') ||
                url.contains('status=cancelled')) {
              Navigator.pop(context, {"status": "failed"});
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  @override
  void dispose() {
    //  Detect if user closed before finishing
    if (!_hasNavigatedToVerify) {
      Navigator.pop(context, {"status": "cancelled"});
    }
    super.dispose();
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
          "COMPLETE PAYMENT",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () =>  Navigator.pop(context, {"status": "cancelled"}),
        ),
      ),

      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.2 : 0,
          right: kIsWeb ? size.width * 0.2 : 0,
        ),
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.deepPurple),
              ),
          ],
        ),
      ),
    );
  }
}
