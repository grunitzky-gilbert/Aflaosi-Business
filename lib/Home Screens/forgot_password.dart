import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/authentication/login.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordPage extends StatefulWidget {
      static const String routeName = '/ForgotPasswordPage';
  static Route route() {
    return MaterialPageRoute(
      settings: RouteSettings(name: routeName),
      builder: (_) => ForgotPasswordPage(),
    );
  }
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final PageController _pageController = PageController();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  int _currentStep = 0;

  void _nextStep() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentStep++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "RESET ACCESS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
     
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // Prevent manual swiping
        children: [_buildEmailStep(), _buildOTPStep(), _buildNewPasswordStep()],
      ),
    );
  }

  // STEP 1: Enter Email/Phone
  Widget _buildEmailStep() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Icon(Icons.lock_reset, size: 80, color: Colors.deepPurple),
          const SizedBox(height: 20),
          const Text(
            "Forgot Password?",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            "Enter your email to receive a 6-digit verification code.",
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _identifierController,
            decoration: const InputDecoration(
              labelText: "Email Address",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          _actionButton("Send Code", () async {
            call_api api = call_api();
            Map<String, dynamic> response = await api.forgotPassword(
              _identifierController.text,
            );
            if (response['message'] == "Code sent successfully") {
              _nextStep();
            } else {
              customSnackBar(
                "Error",
                "sending otp! Try it again after few seconds",
                Palette.error,
              );
            }
          }),
        ],
      ),
    );
  }

  // STEP 2: Enter OTP
  Widget _buildOTPStep() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Text(
            "Verify Identity",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text("We sent a code to ${_identifierController.text}"),
          const SizedBox(height: 30),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(letterSpacing: 20, fontSize: 24),
            decoration: const InputDecoration(hintText: "000000"),
          ),
          const SizedBox(height: 20),
          _actionButton("Verify Code", _nextStep),
        ],
      ),
    );
  }

  // STEP 3: New Password
  Widget _buildNewPasswordStep() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Text(
            "Create New Password",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _newPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "New Password",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          _actionButton("Update Password", () async {
            call_api api = call_api();
            Map<String, dynamic> response = await api.resetPassword(
              _identifierController.text,
              _otpController.text,
              _newPasswordController.text,
            );
            if (response['message'] ==
                "Password updated successfully! You can now log in.") {
              customSnackBar(
                "Password",
                "updated successfully! You can now log in",
                Palette.success,
              );
              Get.to(() => const LoginScreen());
            } else {
              customSnackBar(
                "Error",
                "sending otp! Try it again after few seconds",
                Palette.error,
              );
            }
            // Call your backend API here
            Navigator.pop(context);
          }),
        ],
      ),
    );
  }

  Widget _actionButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
        child: Text(label, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
