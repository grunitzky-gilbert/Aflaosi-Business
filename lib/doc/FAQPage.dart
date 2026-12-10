import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'FAQItem.dart';

class FAQPage extends StatefulWidget {
  static const String routeName = '/questions';
  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const FAQPage(),
    );
  }

  const FAQPage({Key? key}) : super(key: key);

  @override
  State<FAQPage> createState() => _FAQPageState();
}

class _FAQPageState extends State<FAQPage> {
  String query = '';

  final List<Map<String, String>> faqs = [
    {
      'q': 'What is Aflaosi Business?',
      'a':
          'Aflaosi Business is a secure digital platform and mobile app that enables sellers to list, auction, and sell their inventory in a collaborative, fraud-free ecosystem.',
    },
    {
      'q': 'How do I get started on Aflaosi Business?',
      'a':
          'Simply download the app from the Google Play Store or visit https://business.aflaosi.com, complete your business registration, and start listing your products immediately.',
    },
    {
      'q': 'What are the fees to use Aflaosi Business?',
      'a':
          'It is 100% free to register, open your storefront, and list unlimited products. We do not charge upfront subscription fees. We only charge a flat 6% secure escrow fee per successful transaction. If you do not make a sale, you pay nothing.',
    },
    {
      'q': 'How does the Aflaosi Escrow system protect me?',
      'a':
          'The escrow system eliminates payment anxiety. When a buyer places an order, their money is securely collected and held by our payment infrastructure first. This guarantees that the buyer has the funds. Once delivery is confirmed, the money is instantly unlocked for you.',
    },
    {
      'q': 'How and when do I receive payouts for my sales?',
      'a':
          'No more waiting until the end of the month! The exact second a delivery rider or tracking system confirms the buyer has received the item, the funds are immediately processed. You can withdraw your earnings instantly straight into your Mobile Money (MoMo) wallet or Bank account via your Payout Settings.',
    },
    {
      'q': 'Is there a limit to how many products I can upload?',
      'a':
          'No. There are absolutely no listing limits. You can upload your entire store inventory, add high-quality pictures, and write custom descriptions completely for free.',
    },
    {
      'q': 'How do I sell high-value assets like Cars, Rooms, or Land?',
      'a':
          'Because high-value items require physical inspections and legal searches, buyers do not pay through the app. Instead, they pay a secure Booking/Commitment Fee via Aflaosi to lock in an inspection. Once they inspect and approve the asset in person, they pay directly to you offline.',
    },
    {
      'q': 'What happens if a buyer flakes on a high-value asset inspection?',
      'a':
          'Our booking fee filters out time-wasters. If an investor or buyer books an inspection for your car, land, or rental unit and fails to show up without a valid reason, they forfeit their commitment deposit, which is split to compensate you for your transport costs and time.',
    },
    {
      'q': 'How do my items get shown to buyers?',
      'a':
          'All inventory and auction items you upload to Aflaosi Business (https://business.aflaosi.com) are instantly synchronized and showcased to active shoppers browsing the main consumer marketplace app, Aflaosi (https://aflaosi.com), both operated by CodeVista LTD.',
    },
    {
      'q': 'Can I run live auctions for my products?',
      'a':
          'Yes! Every verified business profile gets instant access to our interactive product auction tools. You can set a starting price and let buyers bid against each other, allowing you to clear stock quickly.',
    },
    {
      'q': 'Can I earn passive income by referring other businesses or agents?',
      'a':
          'Yes! Aflaosi features an Active Lifetime Referral program. If you refer another vendor to the platform using your unique agent  code, you will earn a 20% recurring slice of Aflaosi’s platform fee on every single successful transaction they make, as long as you maintain active status.',
    },
    {
      'q': 'What happens if a buyer disputes an order?',
      'a':
          'If a buyer claims an item is broken or incorrect, our dispute management framework steps in. If the claim is verified, the item is returned to you safely, and the buyer is refunded. Honest businesses are completely insulated from fraudulent chargebacks or delivery scams.',
    },
    {
      'q': 'Is Aflaosi Business legal and regulated?',
      'a':
          'Aflaosi Business is 100% legitimate. We are fully owned, operated, and backed by CodeVista LTD—a registered software corporation proudly regulated under the commercial laws of Ghana.',
    },
    {
      'q': 'What should I do if I have problems registering my payout details?',
      'a':
          'Please ensure that the "Account Name" you enter matches letter-for-letter with the legal name registered on your bank account or merchant MoMo wallet. If you still encounter problems, contact our developer support team immediately at support@aflaosi.com or via WhatsApp on +2330546343566.',
    },
    {
      'q': 'Where can I read the full terms of service?',
      'a':
          'Our transparent terms and conditions can be accessed anytime directly through the side drawer menu in this app or by visiting our website regulatory dashboard.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredFaqs = faqs
        .where((f) => f['q']!.toLowerCase().contains(query.toLowerCase()))
        .toList();

    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
               backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "FQA",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
     
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? size.width * 0.2 : 16,
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            TextField(
              onChanged: (val) => setState(() => query = val),
              decoration: InputDecoration(
                hintText: 'Search questions...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                filled: true,
                fillColor: isDark ? Colors.grey[900] : Colors.grey[100],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: filteredFaqs.isEmpty
                  ? Center(
                      child: Text(
                        'No results found.',
                        style: TextStyle(color: textColor, fontSize: 16),
                      ),
                    )
                  : ListView.separated(
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemCount: filteredFaqs.length,
                      itemBuilder: (context, index) {
                        final faq = filteredFaqs[index];
                        return FAQItem(question: faq['q']!, answer: faq['a']!);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
