import 'dart:convert';

import 'package:business/Home%20Screens/AflaosiPaymentScreen.dart';
import 'package:business/Home%20Screens/subscription_screen.dart';
import 'package:business/authentication/register.dart';
import 'package:business/models/user_merchart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/dashboard/home.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/Home%20Screens/forgot_password.dart';
import 'package:business/controller/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  static const String routeName = '/loginScreen';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const LoginScreen(),
    );
  }

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController merchant_email = TextEditingController();
  final TextEditingController merchant_password = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool loading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    getUser();
  }

  @override
  void dispose() {
    merchant_email.dispose();
    merchant_password.dispose();
    super.dispose();
  }

  Future<void> verifyAndNavigateUser(
    merchant_model vendor,
  ) async {
    final url = Uri.parse(
      'https://aflaosi.com/api/paystack/check-status/${vendor.merchant_uid}',
    );

    try {
      final res = await http.get(url);
      final data = json.decode(res.body);

      if (data['success'] == true) {
        bool hasPaymentSetup = data['hasPaymentMethod'];

        if (hasPaymentSetup) {
          Get.offAll(() => VendorHomePage(vendor: vendor));
        } else {
                  
                  
        customSnackBar(
          "Payout Details incomplete,",
          "Please configure your payout wallet settings to continue.",
          Palette.warning,
        );
          

          Get.offAll(() => AflaosiPaymentScreen(vendor: vendor));
        }
      } else {
       customSnackBar(
          "Error",
          "Authentication verification layer rejected the request.",
          Palette.error,
        );

      }
    } catch (e) {
        customSnackBar(
          "Network Error",
          "Network exception. Check your server connection status.",
          Palette.error,
        );

    }
  }

  void _showErrorAlert(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  getUser() async {
    call_api call_center = call_api();
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('user');
    if (jsonString != null) {
      Map<String, dynamic> user = jsonDecode(jsonString);
      bool status = await call_center.checkAccount(user['merchant_uid']);
       final agent2 = await call_center.getBusiness(user['merchant_uid']);
      merchant_model business = merchant_model.fromJson(agent2['data']);

      if (!status) {
        customSnackBar(
          "Hi ${business.business_name},",
          "Please your account has been suspended. Contact admin",
          Palette.success,
        );
      } else if (status) {
        customSnackBar(
          "Hi ${business.business_name},",
          "Welcome back",
          Palette.success,
        );
       // Provider.of<userProvider>(context, listen: false).updateUser(business);
        verifyAndNavigateUser(business);
      }
    }
  }

  sign_vendor(String email, String pass,BuildContext context) async {
    call_api call_center = call_api();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
    final value = await call_center.businessSigin(pass, email);
    final prefs = await SharedPreferences.getInstance();

    try {
      if (value['message'] == 'Login successful!') {
        merchant_model business = merchant_model.fromJson(value['data']);
        bool status = await call_center.checkAccount(business.merchant_uid);
        if (!status) {
          if (Navigator.canPop(context)) Navigator.of(context).pop();
          customSnackBar(
            "Hi ${business.business_name},",
            "Your account has been suspended. Contact admin for help",
            Palette.error,
          );
        } else if (status) {
          customSnackBar(
            "Hi ${business.business_name},",
            "Welcome back",
            Palette.success,
          );
          Map<String,dynamic> savedDb={
            'merchant_email':business.merchant_email,
            'merchant_uid': business.merchant_uid,
            'authorization': business.authorization,
            'token': business.token,
            'reference': business.reference,
            'referralCode': business.referralCode,
          };
          final usrStrData = jsonEncode(savedDb);
          prefs.setString("user", usrStrData);
          //Provider.of<userProvider>(context,listen: false,).updateUser(business);


          verifyAndNavigateUser( business);
                    if (Navigator.canPop(context)) Navigator.of(context).pop();

        }
      } else {
        if (Navigator.canPop(context)) Navigator.of(context).pop();
        customSnackBar("LogIn Error", value['message'], Palette.error);
      }
    } catch (e) {
      if (Navigator.canPop(context)) Navigator.of(context).pop();
      customSnackBar("Error", e.toString(), Palette.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- BRANDING / HEADER ---
                  Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      size: 36,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Welcome Back",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sign in to access your merchant dashboard",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 36),

                  // --- EMAIL FIELD ---
                  TextFormField(
                    controller: merchant_email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!GetUtils.isEmail(value.trim())) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'name@business.com',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Colors.deepPurple,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.deepPurple,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- PASSWORD FIELD ---
                  TextFormField(
                    controller: merchant_password,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Colors.deepPurple,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.deepPurple,
                          width: 2,
                        ),
                      ),
                    ),
                  ),

                  // --- FORGOT PASSWORD ---
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Get.to(() => ForgotPasswordPage()),
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- LOGIN BUTTON ---
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          sign_vendor(
                            merchant_email.text.trim(),
                            merchant_password.text.trim(),
                            context
                          );
                        }
                      },
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- REGISTER LINK ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.to(() => RegisterScreen()),
                        child: const Text(
                          "Register",
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
