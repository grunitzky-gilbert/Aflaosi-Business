import 'package:business/Home%20Screens/subscription_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart' as nn;
import 'package:business/Home%20Screens/landing_page.dart' as ww;

import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/authentication/login.dart';
import 'package:business/settingSubScreen/changePass.dart';
import 'package:business/settingSubScreen/changePhone_number.dart';
import 'package:business/theme/palette.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  Widget screen = ChangePasswordScreen();

  @override
  Widget build(BuildContext context) {
    nn.Size size = MediaQuery.of(context).size;
    return Scaffold(
       backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "SETIINGS",
          style: TextStyle(color: Colors.black),
        ),
        
      ),
         drawer: Drawer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Account Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          screen = ChangePasswordScreen();
                        });
                        Navigator.pop(context);
                      },
                      child: Container(
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Change Password'),
                            Icon(Icons.chevron_right, color: Colors.deepPurple),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    //add new payment
                    /*GestureDetector(
                      onTap: () {
                        //new payment
                        //Get.to(() => SubscriptionScreen(vendor: vender,));
                        Navigator.pop(context);
                      },
                      child: Container(
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Upgrade'),
                            Icon(Icons.chevron_right, color: Colors.deepPurple),
                          ],
                        ),
                      ),
                    ),*/
                    SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          screen = UpdatePhoneNumberScreen();
                          Navigator.pop(context);
                        });
                      },
                      child: Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Change Phone Number'),
                            Icon(Icons.chevron_right, color: Colors.deepPurple),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),
            Text(
              'Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            CustomButton(
              text: "Invite Friends",
              onTap: () async {
                final playStoreUrl =
                    'https://play.google.com/store/apps/details?id=com.aflaosi.business';
                await Share.share(
                  "A friend invite you to merchant hub from google play! $playStoreUrl",
                );
                Navigator.pop(context);
              },
            ),

            CustomButton(
              text: "Logout",
              onTap: () {
                FirebaseAuth.instance.signOut().then((value) {
                  customSnackBar(
                    "User Sign Out",
                    "Successful",
                    Palette.success,
                  );
                  Get.offAll(() => LoginScreen());
                  Navigator.pop(context);
                });
              },
            ),
            CustomButton(
              text: "Delete Account",
              onTap: () {
                FirebaseAuth.instance.currentUser?.delete().then((value) {
                  customSnackBar(
                    "User account",
                    "Deleted successful",
                    Palette.success,
                  );
                  Get.offAll(() => ww.LandingPage());
                  Navigator.pop(context);
                });
              },
            ),
          ],
        ),
      ),
  
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width! * 0.1 : 0,
            right: kIsWeb ? size.width! * 0.1 : 0,
          ),
          child: Container(
            width: kIsWeb ? size.width! * 0.8 : size.width,
            child: screen,
          ),
        ),
      ),
    );
  }
}
