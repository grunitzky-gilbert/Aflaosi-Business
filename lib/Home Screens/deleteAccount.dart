import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/theme/palette.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Home%20Screens/landing_page.dart';

class deleteAccount extends StatefulWidget {
  static const String routeName = '/deleteAccount';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const deleteAccount(),
    );
  }

  const deleteAccount({super.key});

  @override
  State<deleteAccount> createState() => _deleteAccount();
}

class _deleteAccount extends State<deleteAccount> {
  final TextEditingController merchant_email = TextEditingController();
  final TextEditingController merchant_password = TextEditingController();
  bool loading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final merchantEmailEditfield = TextFormField(
      autofocus: false,
      controller: merchant_email,
      keyboardType: TextInputType.emailAddress,
      /*validator: (){},*/ onSaved: (value) {
        merchant_email.text = value!;
      },
      textInputAction: TextInputAction.next,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        return null;
      },
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.email, color: Colors.deepPurple),
        labelText: 'Email',
        contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
        hintText: "Email",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    final merchantPasswordEditfield = TextFormField(
      autofocus: false,
      controller: merchant_password,
      obscureText: true,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        // You can add more email validation logic if needed.
        return null;
      },
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.vpn_key, color: Colors.deepPurple),
        labelText: 'Password',
        contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
        hintText: "Password",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    return Scaffold(
       backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "REQUEST TO DELETE ACCOUNT",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      
    
     
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.1 : 0,
            right: kIsWeb ? size.width * 0.1 : 0,
          ),
          child: SizedBox(
            width: size.width > 1200 ? size.width * 0.6 : size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 25),
                merchantEmailEditfield,
                const SizedBox(height: 25),
                merchantPasswordEditfield,
                const SizedBox(height: 25),
                CartButtonAnn(
                  title: 'DELETE ACCOUNT',
                  press: () {
                    sign_vendor_(merchant_email.text, merchant_password.text);
                  },
                ),
              ],
            ),
          ),
        ),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }

  Future<void> _showAlertDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  void loader(BuildContext context) async {
    setState(() {
      loading = true;
    });

    await _showAlertDialog(context);

    // Simulate authentication
    await Future.delayed(const Duration(seconds: 20));

    setState(() {
      loading = false;
    });
  }

  sign_vendor_(String email, String pass) async {
    call_api call_center = call_api();
    final prefs = await SharedPreferences.getInstance();

    // Show loader dialog         

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );

    try {
      final value = await call_center.businessSigin(pass, email);

      if (value['message'] == 'Login successful!') {
        final prefs = await SharedPreferences.getInstance();
        call_center
            .deleteBusiness(
              value['data']['merchant_uid'],
              value['data']['authorization'],
            )
            .then((value) {
              prefs.remove("user");
              customSnackBar(
                "Business account",
                "Deleted successfully",
                Palette.success,
              );
            });
        Get.offAll(() => LandingPage());
      } else {
        customSnackBar("LogIn Error", value['message'], Palette.error);
        if (Navigator.canPop(context)) Navigator.of(context).pop();
      }
    } catch (e) {
      customSnackBar("Error", e.toString(), Palette.error);
      if (Navigator.canPop(context)) Navigator.of(context).pop();
    }
  }
}
