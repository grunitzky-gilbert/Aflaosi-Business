import "package:business/Home%20Screens/aboutUs.dart";
import "package:business/doc/FAQPage.dart";
import "package:flutter/material.dart";
import "package:get/get.dart";
import 'package:url_launcher/url_launcher.dart';
import "package:business/Home%20Screens/contactUs.dart";




class MenuItems extends StatelessWidget {

  const MenuItems({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Make Money
            _buildMenuItem(
              icon: Icons.monetization_on,
              text: 'EARN MONEY',
              onTap: ()async {
                // Handle "Make Money" tap action here
                await launchUrl(Uri.parse("https://partners.aflaosi.com"));
              },
            ),
        
            // Followers
            _buildMenuItem(
              icon: Icons.group,
              text: 'BUY',
              onTap: () async{
                await launchUrl(Uri.parse("https://aflaosi.com"));
              },
            ),
        
            // Followers
            _buildMenuItem(
              icon: Icons.group,
              text: 'PRIVACY POLICY',
              onTap: () async{
                await launchUrl(Uri.parse("https://business.aflaosi.com/AflaosiBusinessAboutPage"));
              },
            ),
        

               // Product Management
    
        
            // FAQ
          ],
        ),
         Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [        
            // Product Management
            _buildMenuItem(
              icon: Icons.question_answer,
              text: 'FQA',
              onTap: () {
                Get.to(
                  () => FAQPage(),
                );
              },
            ),
        
               // Product Management
            _buildMenuItem(
              icon: Icons.info,
              text: 'ABOUT US',
              onTap: () {
                Get.to(
                  () => AflaosiBusinessAboutPage(),
                );
              },
            ),
          _buildMenuItem(
              icon: Icons.info,
              text: 'Contact US',
              onTap: () {
                Get.to(
                  () => contact(),
                );
              },
            ),
        
        
            // FAQ
          ],
        ),
      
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
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
