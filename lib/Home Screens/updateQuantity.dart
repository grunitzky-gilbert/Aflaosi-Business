import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';

class updateQuantityScreen extends StatefulWidget {
  merchant_model vendor;
  String product_key;
  Map<String, dynamic> item;
  updateQuantityScreen({
    required this.item,
    required this.product_key,
    required this.vendor,
  });

  @override
  State<updateQuantityScreen> createState() => _updateQuantityScreenState(
    item: this.item,
    vendor: this.vendor,
    product_key: this.product_key,
  );
}

class _updateQuantityScreenState extends State<updateQuantityScreen> {
  merchant_model vendor;
  String product_key;
  Map<String, dynamic> item;
  _updateQuantityScreenState({
    required this.item,
    required this.product_key,
    required this.vendor,
  });

  TextEditingController codeController = new TextEditingController();
  call_api callCenter = new call_api();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "QUANTITY UPDATE",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      //actions: <Widget>[buildPopupMenu()],

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: kIsWeb ? size.width * 0.1 : 0,
            right: kIsWeb ? size.width * 0.1 : 0,
          ),
          child: Container(
            width: size.width > 1200 ? size.width * 0.8 : size.width,
            child: Center(
              child: Column(
                children: [
                  TextFormField(
                    keyboardType: TextInputType.number,
                    controller: codeController,
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      prefixIcon: Icon(
                        Icons.production_quantity_limits,
                        color: Colors.deepPurple,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter quantity here';
                      }
                      return null;
                    },
                  ),

                  CartButtonAnn(
                    press: () {
                      if (codeController.text != null &&
                          codeController.text.length > 1) {
                        product_key == "vehicle"
                            ? callCenter
                                  .editVehicleQuantity(
                                    '${item['product_code']}',
                                    widget.vendor.merchant_uid,
                                    int.parse(codeController.text),
                                    vendor.authorization,
                                  )
                                  .then((value) {
                                    customSnackBar(
                                      "Quantity",
                                      "Update successful",
                                      Palette.success,
                                    );
                                  })
                            : null;
                        product_key == "phone"
                            ? callCenter.Update_PhoneQuantity(
                                '${item['product_code']}',
                                widget.vendor.merchant_uid,
                                int.parse(codeController.text),
                                vendor.authorization,
                              ).then((value) {
                                customSnackBar(
                                  "Quantity",
                                  "Update successful",
                                  Palette.success,
                                );
                              })
                            : null;

                        callCenter
                            .editProductQuantity(
                              '${item['product_code']}',
                              widget.vendor.merchant_uid,
                              int.parse(codeController.text),
                              vendor.authorization,
                            )
                            .then((value) {
                              customSnackBar(
                                "Quantity",
                                "Update successful",
                                Palette.success,
                              );
                            });
                        Get.back();
                      } else {
                        customSnackBar(
                          "Quantity error",
                          " Quantity field must not be null",
                          Palette.error,
                        );
                      }
                    },
                    title: "UPDATE",
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
