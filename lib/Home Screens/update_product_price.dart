import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/models/phone_and_tablet_model.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';

class updatePriceScreen extends StatefulWidget {
  merchant_model vendor;
  String product_key;
  Map<String,dynamic> item;

  updatePriceScreen({required this.item, required this.product_key,required this.vendor});

  @override
  State<updatePriceScreen> createState() => _updatePriceScreenState(item:this.item,vendor: this.vendor, product_key: this.product_key,);

}

class _updatePriceScreenState extends State<updatePriceScreen> {

  merchant_model vendor;
  String product_key;
  Map<String,dynamic> item;
  _updatePriceScreenState({required this.item, required this.product_key,required this.vendor});
  phone_and_tablet_model? phone_tablets;
  TextEditingController codeController =new TextEditingController();
  call_api callCenter=new call_api();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
    
        backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "PRICE UPDATE",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () =>  Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child:Padding(
          padding: EdgeInsets.only(left: kIsWeb? size.width*0.1 : 0,right: kIsWeb? size.width*0.1 : 0),
          child: Container(
              width:kIsWeb? size.width*0.8:size.width,
              child: Center(
                child: Column(
                children: [
                  TextFormField(
                    keyboardType: TextInputType.number,
                    controller: codeController,
                    decoration: InputDecoration(labelText: 'GHS', prefixIcon: Icon(Icons.price_change, color: Colors.deepPurple)),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter price here';
                      }
                      return null;
                    },
                    onSaved: (value) {},
                  ),

                  CartButtonAnn(
                    press: () {
                      if(codeController.text !=null){
                        product_key=="food"? callCenter.Update_food_price('${item['product_code']}',widget.vendor.merchant_uid,double.parse(codeController.text),vendor.authorization).then((value) {customSnackBar("Price","Update successful",Palette.success);}):null;
                        product_key=="land"? callCenter.Update_land_price('${item['product_code']}',widget.vendor.merchant_uid,double.parse(codeController.text),vendor.authorization).then((value) {customSnackBar("Price","Update successful",Palette.success);}):null;
                        product_key=="phone"? callCenter.Update_phone_price('${item['product_code']}',widget.vendor.merchant_uid,double.parse(codeController.text),vendor.authorization).then((value) {customSnackBar("Price","Update successful",Palette.success);}):null;
                        product_key=="room"? callCenter.Update_room_price('${item['product_code']}',widget.vendor.merchant_uid,double.parse(codeController.text),vendor.authorization).then((value) {customSnackBar("Price","Update successful",Palette.success);}):null;
                        product_key=="vehicle"? callCenter.Update_vehicle_price('${item['product_code']}',widget.vendor.merchant_uid,double.parse(codeController.text),vendor.authorization).then((value) {customSnackBar("Price","Update successful",Palette.success);}):null;
                        callCenter.Update_product_price(
                            "${item['product_code']}",
                            widget.vendor.merchant_uid,
                            double.parse(codeController.text),
                            vendor.authorization
                            ).then((value) {
                          customSnackBar("Price","Update successful",Palette.success);

                        });
                        Get.back();
                      }else{
                        customSnackBar("Price","Update error. Price number must be numbers only",Palette.error);
                      }
                    },
                    title:"UPDATE",
                  )

                ],
            ),
              ),
          ),
        ),
      ),
    );
  }
}
