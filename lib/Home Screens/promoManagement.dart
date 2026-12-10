import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/promoCard.dart';
import 'package:business/models/promo_model.dart';
import 'package:business/models/user_merchart.dart';


class PromoManagement extends StatelessWidget {
  final List<promo_model> promo;
  final String AuthToken;
  final merchant_model vendor;

  PromoManagement({required this.promo ,required this.AuthToken,required this.vendor});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title:const Text('Promotion management'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(Icons.arrow_back,color:Colors.white),
            onPressed: () {
              // notification functionality
              Get.back();
            },
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
        ),
      ) ,
      body:  Padding(
        padding: EdgeInsets.only(left: kIsWeb? size.width*0.1 : 0,right: kIsWeb? size.width*0.1 : 0),
        child: Container(
          width:kIsWeb? size.width*0.8:size.width,
          child:GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: size.width > 1500
                                  ? 4
                                  : size.width <= 1500 && size.width > 1000
                                      ? 3
                                      : 2,
                              childAspectRatio: 0.2, // Adjust this magic number
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              mainAxisExtent: size.width > 1500
                                  ? 580
                                  : size.width <= 1500 && size.width > 1000
                                      ? 580
                                      : 580,            ),
            itemCount: promo.length,
            itemBuilder: (context, index) {
              return PromoCard(promo: promo[index],AuthToken:AuthToken);
            },
          ),
        ),
      ),
    );
  }
}