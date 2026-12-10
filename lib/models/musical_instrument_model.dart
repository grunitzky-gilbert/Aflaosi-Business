
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class musical_instrument_model extends Equatable{


  final String productName;
  final String merchant_uid;
  final String productDescription;
  final double product_price;
  final String SproductCategory;
  final String product_code;
  final int productQuantity;
  final String brand;
  final String status;
  final DateTime time;
  final String color;
  final dynamic produc_front_images;
  final dynamic produc_back_images;
  final dynamic produc_side_images;
  final String videoLink;
  const musical_instrument_model({required this.productName, required this.merchant_uid,required this.productDescription,required this.product_price,required this.SproductCategory,required this.product_code,required this.productQuantity,required this.time,required this.brand,required this.status,required this.color,required this.produc_front_images,required this.produc_back_images,required this.produc_side_images,required this.videoLink });

  musical_instrument_model copyWith({
    String? productName,
    String? merchant_uid,
    String? productDescription,
    double? product_price,
    String? SproductCategory,
    String? product_code,
    int? productQuantity,
    DateTime? time,
    String? brand,
    String? status,
    String? color,
    dynamic? produc_front_images,
    dynamic? produc_back_images,
    dynamic? produc_side_images,
    String? videoLink,

  }){ return musical_instrument_model(

    productName: productName?? this.productName,
    merchant_uid: merchant_uid?? this.merchant_uid,
    productDescription: productDescription?? this.productDescription,
    product_price: product_price?? this.product_price,
    SproductCategory: SproductCategory?? this.SproductCategory,
    product_code: product_code?? this.product_code,
    productQuantity: productQuantity?? this.productQuantity,
    time: time?? this.time,
    brand:brand?? this.brand,
    status: status?? this.status,
    color:color?? this.color,
    produc_front_images: produc_front_images?? this.produc_front_images,
    produc_back_images: produc_back_images?? this.produc_back_images,
    produc_side_images: produc_side_images?? this.produc_side_images,
    videoLink:videoLink?? this.videoLink,

  );}
  Map<String,dynamic> toMap() {
    return {


      'productName': productName,
      'merchant_uid': merchant_uid,
      'productDescription': productDescription,
      'product_price': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'productQuantity': productQuantity,
      'time': time,
      'model': status,
      'brand': brand,
      'color': color,
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,
      'videoLink':videoLink

    };
  }
  factory musical_instrument_model.fromSnapshot(DocumentSnapshot snap){

    return musical_instrument_model(productName: snap['productName'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: snap['product_price'], SproductCategory: snap['SproductCategory'], product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],status: snap['status'],color: snap['color'],produc_front_images: snap['produc_front_images'], produc_back_images: snap['produc_back_images'], produc_side_images: snap['produc_side_images'],videoLink:snap['videoLink']);
  }

  factory musical_instrument_model.fromJson(Map<String, dynamic> snap) {
    return musical_instrument_model(productName: snap['productName'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: double.tryParse(snap['product_price'].toString()) ?? 0.0, SproductCategory: snap['SproductCategory'], product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],status: snap['status'],color: snap['color'],produc_front_images: snap['produc_front_images'], produc_back_images: snap['produc_back_images'], produc_side_images: snap['produc_side_images'],videoLink:snap['videoLink']!=null?snap['videoLink']:'');
  }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      productName,
      merchant_uid,
      productDescription,
      product_price,
      SproductCategory,
      product_code,
      productQuantity,
      time,
      brand,
      status,
      color, produc_front_images,produc_back_images,produc_side_images,videoLink


    ];
  }
}