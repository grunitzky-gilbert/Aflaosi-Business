
import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class r_item_model extends Equatable{
  final String size;
  final String color;
  final String merchant_uid;
  final String product_code;
  final String product_name;
  final double product_price;
  final int product_quantity;
  final Uint8List produc_front_images;
  final Uint8List produc_back_images;
  final Uint8List produc_side_images;

  const r_item_model({required this.size, required this.color,required this.merchant_uid,required this.product_code,required this.product_name,required this.product_price,required this.product_quantity,required this.produc_front_images,required this.produc_back_images,required this.produc_side_images});

  r_item_model copyWith({
    String? size,
    String? color,
    String? merchant_uid,
    String? product_code,
    String? product_name,
    double? product_price,
    int? product_quantity,
    Uint8List? produc_front_images,
    Uint8List? produc_back_images,
    Uint8List? produc_side_images,

  }){ return r_item_model(

    size: size?? this.size,
    color: color?? this.color,
    merchant_uid: merchant_uid?? this.merchant_uid,
    product_code: product_code?? this.product_code,
    product_name: product_name?? this.product_name,
    product_price: product_price?? this.product_price,
    product_quantity: product_quantity?? this.product_quantity,
    produc_front_images: produc_front_images?? this.produc_front_images,
    produc_back_images: produc_back_images?? this.produc_back_images,
    produc_side_images: produc_side_images?? this.produc_side_images,

  );}
  Map<String,dynamic> toMap() {
    return {

      'size': size,
      'color': color,
      'merchant_uid': merchant_uid,
      'product_code': product_code,
      'product_name': product_name,
      'product_price': product_price,
      'product_quantity': product_quantity,
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,

    };
  }
  factory r_item_model.fromSnapshot(DocumentSnapshot snap){

    return r_item_model(size: snap['size'],color: snap['color'],merchant_uid: snap['merchant_uid'], product_code: snap['product_code'], product_name: snap['product_name'], product_price: snap['product_price'], product_quantity: snap['product_quantity'],produc_front_images: snap['produc_front_images'], produc_back_images: snap['produc_back_images'], produc_side_images: snap['produc_side_images']);
  }

  factory r_item_model.fromJson(Map<String, dynamic> snap) {
    Uint8List a=base64Decode(snap['produc_front_images']);
    Uint8List b=base64Decode(snap['produc_back_images']);
    Uint8List c=base64Decode(snap['produc_side_images']);
    return r_item_model(
        size: snap['size'],
        color: snap['color'],
        merchant_uid: snap['merchant_uid'],
        product_code: snap['product_code'],
        product_name: snap['product_name'],
        product_price: snap['product_price'],
        product_quantity: snap['product_quantity'],
        produc_front_images: a,
        produc_back_images: b,
        produc_side_images: c
    );
  }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      size,
      color,
      merchant_uid,
      product_code,
      product_name,
      product_price,
      product_quantity,
      produc_front_images,produc_back_images,produc_side_images


    ];
  }
}