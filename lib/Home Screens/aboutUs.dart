import 'package:business/authentication/register.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/widgets/video_preview_widget.dart';

class AflaosiBusinessAboutPage extends StatelessWidget {
  static const String routeName = '/AflaosiBusinessAboutPage';
  static Route route() {
    return MaterialPageRoute(
      settings: RouteSettings(name: routeName),
      builder: (_) => AflaosiBusinessAboutPage(),
    );
  }

  const AflaosiBusinessAboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color aflaosiPurple = Colors.deepPurple;
    const Color aflaosiGreen = Color(0xFF00E676);

    // Using IconTheme to force all icons to be White by default
    return IconTheme(
      data: const IconThemeData(color: Colors.white, size: 28),
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F12),
        body: CustomScrollView(
          slivers: [
            // 1. Professional Header
            SliverAppBar(
              expandedHeight: 240.0,
              pinned: true,
              backgroundColor: aflaosiPurple,
              iconTheme: const IconThemeData(
                color: Colors.white,
              ), // Ensures back button is white
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  "AFLAOSI BUSINESS",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF311B92), aflaosiPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.business_center_rounded,
                      size: 100,
                      color: Colors.white24,
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(22.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Scale Your Enterprise",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Join the marketplace where security meets rapid business growth.",
                      style: TextStyle(color: Colors.white60, fontSize: 16),
                    ),

                    const SizedBox(height: 40),

                    // 2. Business Tools Section
                    _buildFeature(
                      Icons.inventory_2_outlined,
                      "Smart Listing",
                      "List items and services instantly to a global audience.",
                    ),
                    _buildFeature(
                      Icons.analytics_outlined,
                      "Real-time Metrics",
                      "Monitor store performance and item conversion rates.",
                    ),
                    _buildFeature(
                      Icons.gavel_rounded,
                      "Auctions & Bidding",
                      "Start auctions or bid on 'Wanted' posts from active buyers.",
                    ),
                    _buildFeature(
                      Icons.forum_outlined,
                      "Buyer Engagement",
                      "Chat directly with customers to close deals faster.",
                    ),

                    const SizedBox(height: 40),

                    // 3. The Security & Payout Rule (Dark Themed)
                    _buildSecurePayoutCard(aflaosiPurple, aflaosiGreen),
                    const SizedBox(height: 40),

                    //video
                    VideoPreviewWidget(url:"https://youtu.be/MBhj3gkP_0E?si=5nVr_qfEK2PcYzun"),
                    const SizedBox(height: 40),

                    // 4. Main Call to Action
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: aflaosiPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () => Get.to(() => RegisterScreen()),
                        child: const Text(
                          "CREATE BUSINESS ACCOUNT",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon), // Inherits white color from IconTheme
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurePayoutCard(Color primary, Color accent) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Text(
                "Trust & Security",
                style: TextStyle(
                  color: accent,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "Security Policy: All orders must be delivered. Funds are credited to your balance once the buyer confirms receipt.",
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 20),
          Container(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  decoration: BoxDecoration(
    color: Colors.white10,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Row(
    children: const [
      Icon(Icons.payments_outlined, size: 20),
      SizedBox(width: 12),
      Expanded( // <-- Wrap the Text in Expanded here
        child: Text(
          "Payouts: Once the buyer confirms receipt, funds are instantly available for withdrawal.",
          maxLines: 4,
          overflow: TextOverflow.ellipsis, // Optional: handles text clipping nicely if it exceeds 4 lines
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    ],
  ),
),
        ],
      ),
    );
  }
}
