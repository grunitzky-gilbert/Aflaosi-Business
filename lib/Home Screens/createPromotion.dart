import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/models/product_model.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';

class CreatePromotionScreen extends StatefulWidget {
  merchant_model vendor;
  List<product_model> products;
  CreatePromotionScreen({required this.vendor,required this.products});

  @override
  _CreatePromotionScreenState createState() => _CreatePromotionScreenState(vendor:this.vendor,products: this.products);
}

class _CreatePromotionScreenState extends State<CreatePromotionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _promotionType = 'Discount';
  String _targetAudience = 'First-time buyers';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(Duration(days: 7));
  int _minPurchaseRequired = 0;
  int _maxDiscountLimit = 0;
  String _promotionCode = '';
  double _budget = 0.0;
  String _discountType="";
  double _percentageOff=0.0;
  double _fixedAmountOff=0.0;
  String _bogoType="";
  String _bundleDealType="";
  call_api call_center=new call_api();
  bool loading=false;
  merchant_model vendor;
  List<product_model> products;
  _CreatePromotionScreenState({required this.vendor,required this.products });

  //generate unique code for each product
  String _generateUniqueCode() {
    return Uuid().v4();
  }


  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
      return  Scaffold(
          appBar:AppBar(
            title: const Text('Create Promotion'),

            actions: [
              IconButton(
                icon: Icon(Icons.arrow_back,color:Colors.white),
                onPressed: () {
                  Get.back();
                },
              ),
            ],
            backgroundColor: Colors.deepPurple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(2)),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.only(left: kIsWeb? size.width*0.1 : 0,right: kIsWeb? size.width*0.1 : 0),
            child: Container(
                width:kIsWeb? size.width*0.8:size.width,
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                    children: [

                      // Promotion Type
                      DropdownButtonFormField(
                        value: _promotionType,
                        onChanged: (value) => setState(() => _promotionType = value!),
                        items: [
                          'Discount',
                          'BOGO',
                          'Bundle Deal',
                        ].map((e) => DropdownMenuItem(
                          child: Text(e),
                          value: e,
                        )).toList(),
                      ),

                      // Discount Type (if Discount is selected)
                      _promotionType == 'Discount' ? Column(
                        children: [
                          DropdownButtonFormField(
                            value: _discountType,
                            onChanged: (value) => setState(() => _discountType = value!),
                            items: [
                              'Percentage Off',
                              'Fixed Amount Off',
                            ].map((e) => DropdownMenuItem(
                              child: Text(e),
                              value: e,
                            )).toList(),
                          ),
                          _discountType == 'Percentage Off' ? TextFormField(
                            decoration: InputDecoration(labelText: 'Percentage Off'),
                            keyboardType: TextInputType.number,
                            onChanged: (value) => setState(() => _percentageOff = double.parse(value)),
                          ) : TextFormField(
                            decoration: InputDecoration(labelText: 'Fixed Amount Off'),
                            keyboardType: TextInputType.number,
                            onChanged: (value) => setState(() => _fixedAmountOff = double.parse(value)),
                          ),
                        ],
                      ) : SizedBox.shrink(),

                      // BOGO Type (if BOGO is selected)
                      _promotionType == 'BOGO' ? Column(
                        children: [
                          DropdownButtonFormField(
                            value: _bogoType,
                            onChanged: (value) => setState(() => _bogoType = value!),
                            items: [
                              'Buy One Get One Free',
                              'Buy One Get One 50% Off',
                            ].map((e) => DropdownMenuItem(
                              child: Text(e),
                              value: e,
                            )).toList(),
                          ),
                        ],
                      ) : SizedBox.shrink(),
                    // Bundle Deal Type (if Bundle Deal is selected)
                      _promotionType == 'Bundle Deal' ? Column(
                        children: [
                          DropdownButtonFormField(
                            value: _bundleDealType,
                            onChanged: (value) => setState(() => _bundleDealType = value!),
                            items: [
                              'Buy a Product and Get a Second Product for Free',
                              'Buy a Product and Get a Bundle of Accessories at a Discounted Price',
                            ].map((e) => DropdownMenuItem(
                              child: Text(e),
                              value: e,
                            )).toList(),
                          ),
                        ],
                      ) : Container(),

                      // Target Audience
                      DropdownButtonFormField(
                        value: _targetAudience,
                        onChanged: (value) => setState(() => _targetAudience = value!),
                        items: [
                        'First-time buyers',
                        'Loyalty program members',
                        ].map((e) => DropdownMenuItem(
                          child: Text(e),
                          value: e,
                        )).toList(),
                      ),
                      // Products
                      Wrap(
                        children: [
                          ...products.map((e) => Chip(
                          label: Text(e.productName),
                            deleteIcon: Icon(Icons.remove),
                            onDeleted: () => setState(() => products.remove(e)),

                          )),

                        ],
                      ),
                      // Start and End Dates
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(DateTime.now().year),
                                lastDate: DateTime(DateTime.now().year +20),
                              );
                              if (picked != null) {
                                setState(() {
                                  _startDate = picked;
                                });
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor:   Colors.deepPurple,
                              backgroundColor:  Colors.deepPurple,
                              shape: RoundedRectangleBorder(
                                  side: BorderSide(color: Palette.bg),
                                  borderRadius: const BorderRadius.all(Radius.circular(4))),
                            ),
                            child: Text('Start Date'),
                          ),

                          SizedBox(width: 16),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor:   Colors.deepPurple,
                              backgroundColor:  Colors.deepPurple,
                              shape: RoundedRectangleBorder(
                                  side: BorderSide(color: Palette.bg),
                                  borderRadius: const BorderRadius.all(Radius.circular(4))),
                            ),
                            onPressed: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(DateTime.now().year),
                                lastDate: DateTime(DateTime.now().year +20),
                              );
                              if (picked != null) {
                                setState(() {
                                  _endDate = picked;
                                });
                              }
                            },
                            child: Text('End Date'),
                          ),
                        ],
                      ),
                      // Min Purchase Required
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Min Purchase Required'),
                        keyboardType: TextInputType.number,
                        onChanged: (value) => setState(() => _minPurchaseRequired = int.parse(value)),
                      ),
                      // Max Discount Limit
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Max Discount Limit'),
                        keyboardType: TextInputType.number,
                        onChanged: (value) => setState(() => _maxDiscountLimit = int.parse(value)),
                      ),
                                // Budget
                      TextFormField(
                        decoration: InputDecoration(labelText: 'Budget'),
                        keyboardType: TextInputType.number,
                        onChanged: (value) => setState(() => _budget = double.parse(value)),
                      ),
                      CustomButton(text: 'Submit',onTap: (){
                        setState(() {
                          loading=true;
                        });
                        loading?_showAlertDialog():Navigator.of(context).pop();
                        if(_budget!=0.0 && _maxDiscountLimit !=0){


                        }else{
                          //input error occur
                          setState(() {
                            loading=false;
                          });
                          customSnackBar("Incomplete information","Please make you provide all information needed to create the promotion",Palette.error);
                        }

                      },),

              ]),
          ),
                    ),
              ),
    ));
  }

  Future<void> _showAlertDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    ).then((_) {
      if (loading==false) {
        Navigator.of(context).pop();
      }
    });
  }



}
