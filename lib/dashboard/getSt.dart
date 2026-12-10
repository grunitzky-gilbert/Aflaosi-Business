import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/custom_button.dart';
import 'package:business/authentication/login.dart';
import 'package:business/authentication/register.dart';

class GetstPage extends StatefulWidget {
  static const String routeName = '/x';
  static Route route() {
    return MaterialPageRoute(
      settings: RouteSettings(name: routeName),
      builder: (_) => GetstPage(),
    );
  }

  @override
  _GetstPageState createState() => _GetstPageState();
}

class _GetstPageState extends State<GetstPage> with TickerProviderStateMixin {
  late AnimationController _headerAnimationController;
  late AnimationController _featuresAnimationController;
  late AnimationController _ctaAnimationController;

  @override
  void initState() {
    super.initState();
    _headerAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    );
    _featuresAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200),
    );
    _ctaAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: kIsWeb ? size.width * 0.2 : 0,
          right: kIsWeb ? size.width * 0.2 : 0,
        ),
        child: Container(
          width: kIsWeb ? size.width * 0.6 : size.width,
          child: Column(
            children: [
              // Header Section
              AnimatedBuilder(
                animation: _headerAnimationController,
                builder: (context, child) {
                  return Container(
                    height: 300 * _headerAnimationController.value,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage('https://picsum.photos/200/300'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Merchant Hub',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30 * _headerAnimationController.value,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
              // Features Section
              AnimatedBuilder(
                animation: _featuresAnimationController,
                builder: (context, child) {
                  return Container(
                    padding: EdgeInsets.all(
                      20 * _featuresAnimationController.value,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Features',
                          style: TextStyle(
                            fontSize: 24 * _featuresAnimationController.value,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(
                          height: 20 * _featuresAnimationController.value,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            FeatureCard(
                              icon: Icons.shopping_cart,
                              title: 'Online Store',
                              description: 'Sell products online',
                              animationController: _featuresAnimationController,
                            ),
                            FeatureCard(
                              icon: Icons.money,
                              title: 'Payment Gateway',
                              description: 'Accept payments online',
                              animationController: _featuresAnimationController,
                            ),
                            FeatureCard(
                              icon: Icons.analytics,
                              title: 'Analytics',
                              description: 'Track sales and growth',
                              animationController: _featuresAnimationController,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              // Call to Action Section
              AnimatedBuilder(
                animation: _ctaAnimationController,
                builder: (context, child) {
                  return Container(
                    padding: EdgeInsets.all(20 * _ctaAnimationController.value),
                    child: Column(
                      children: [
                        Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 24 * _ctaAnimationController.value,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 20 * _ctaAnimationController.value),
                        CustomButton(
                          text: 'Sign Up',
                          onTap: () {
                            Get.to(() => RegisterScreen());
                          },
                        ),
                        SizedBox(height: 10),

                        Text(
                          'Already a merchant? Log in to access your account and start growing your business.',
                          style: TextStyle(
                            fontSize: 24 * _ctaAnimationController.value,
                            fontWeight: FontWeight.bold,
                          ),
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
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _headerAnimationController.forward();
    _featuresAnimationController.forward();
    _ctaAnimationController.forward();
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final AnimationController animationController;

  FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: Colors.deepPurple,
                  size: 40 * animationController.value,
                ),
                SizedBox(height: 10 * animationController.value),
                Text(title),
                SizedBox(height: 10 * animationController.value),
                Text(description),
              ],
            ),
          ),
        );
      },
    );
  }
}
