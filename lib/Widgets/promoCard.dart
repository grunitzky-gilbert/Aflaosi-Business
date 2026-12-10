import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/images_widget.dart';
import 'package:business/models/promo_model.dart';
import 'package:business/services/api_calls.dart';

class PromoCard extends StatelessWidget {
  final promo_model promo;
  final String AuthToken;

  PromoCard({required this.promo, required this.AuthToken});
  call_api callCenter = new call_api();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.deepPurple,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ImageAnimation(imageUrls:[ ]),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  promo.promotionType,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  "Budget GHS${promo.budget}",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ],
            ),
            SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  'Start Date ${promo.startDate}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '-',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'End Date ${promo.endDate}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                //this button is to edit end date
                CustomButton(
                  text: "Edit End Date",
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(DateTime.now().year),
                      lastDate: DateTime(DateTime.now().year + 10),
                    );
                    if (picked != null) {
                      //update new enddate  here
                    }
                  },
                ),
                SizedBox(width: 8),

                //this button is to delete product from stock
              ],
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
