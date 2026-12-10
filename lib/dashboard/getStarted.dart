import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/custom_button.dart';
import 'package:business/authentication/login.dart';
import 'package:business/authentication/register.dart';

class MerchantHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text('Merchant Hub')),
        backgroundColor: Colors.deepPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.2 : 0,
            right: kIsWeb ? size.width * 0.2 : 0,
          ),
          child: Container(
            width: size.width>1200 ? size.width * 0.6 : size.width,
            child: Column(
              children: [
                Text(
                  'Welcome to Aflaosi Business',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Manage your sales, products, and customers in one place.',
                  style: TextStyle(fontSize: 22, color: Colors.grey[800]),
                ),
                SizedBox(height: 20),
                Text(
                  'Join our community of successful merchants and discover a world of opportunities to grow your business.',
                  style: TextStyle(fontSize: 22, color: Colors.grey[800]),
                ),
                SizedBox(height: 40),
                Card(
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Text(
                          'Unbeatable Benefits for Merchants',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 10),
                        ListTile(
                          leading: Icon(
                            Icons.arrow_right,
                            color: Colors.deepPurple,
                          ),
                          title: Text(
                            'Maximize Your Revenue: Industry-leading commission rates to boost your earnings.',
                          ),
                        ),
                        ListTile(
                          leading: Icon(
                            Icons.arrow_right,
                            color: Colors.deepPurple,
                          ),
                          title: Text(
                            'Actionable Insights: Advanced analytics to optimize your sales and customer engagement.',
                          ),
                        ),
                        ListTile(
                          leading: Icon(
                            Icons.arrow_right,
                            color: Colors.deepPurple,
                          ),
                          title: Text(
                            'Expert Support: Dedicated team to ensure your success and resolve any issues.',
                          ),
                        ),

                        ListTile(
                          leading: Icon(
                            Icons.arrow_right,
                            color: Colors.deepPurple,
                          ),
                          title: Text(
                            'Secure and Reliable Payments: Timely and secure payments, every time.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 40),
                CustomButton(
                  text: 'Start Selling Today',
                  onTap: () {
                    Get.to(() => RegisterScreen());
                  },
                ),

                SizedBox(height: 20),
                Text(
                  'Already a merchant? Log in to access your account and start growing your business.',
                  style: TextStyle(fontSize: 20, color: Colors.grey[800]),
                ),
                SizedBox(height: 10),
                CustomButton(
                  text: 'Log In',
                  onTap: () {
                    Get.to(() => LoginScreen());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Copyright 2024 Your Aflaosi business',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              Text(
                'Terms of Service | Privacy Policy',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
