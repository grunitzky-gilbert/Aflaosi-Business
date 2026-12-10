import "package:flutter/material.dart";
import "package:get/get.dart";
import "package:business/Home%20Screens/OrderManagement.dart";
import "package:business/followerAndChat/follower_list.dart";
import "package:business/models/user_merchart.dart";
import 'package:url_launcher/url_launcher.dart';

class MenuItems extends StatelessWidget {
  final merchant_model vendor;
  final List<Map<String, dynamic>> product_ordered;

  const MenuItems({
    Key? key,
    required this.vendor,
    required this.product_ordered,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Make Money
        _buildMenuItem(
          icon: Icons.monetization_on,
          text: 'Make Money',
          onTap: () async {
            // Handle "Make Money" tap action here
            await launchUrl(Uri.parse("https://partners.aflaosi.com"));
          },
        ),

        // Followers
        _buildMenuItem(
          icon: Icons.group,
          text: 'Followers',
          onTap: () {
            Get.to(() => followers(vendor: vendor));
          },
        ),

        // Product Management
        _buildMenuItem(
          icon: Icons.shopping_bag,
          text: 'Orders',
          onTap: () {
            Get.to(
              () => OrderManagement(orders: product_ordered, vendor: vendor),
            );
          },
        ),

        // FAQ
      ],
    );
  }

  /// 🔧 Helper method to build a menu item
  Widget _buildMenuItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        child: Row(
          children: [
            Icon(icon, color: Colors.deepPurple),
            const SizedBox(width: 12),
            Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
