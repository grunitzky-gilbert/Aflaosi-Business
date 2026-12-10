
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class land_model extends Equatable{


  final String land_location;
  final String merchant_uid;
  final String landDescription;
  final double landPrice;
  final String SproductCategory;
  final String product_code;
  final String land_size;
  final DateTime time;
  final dynamic produc_front_images;
  final dynamic produc_back_images;
  final dynamic produc_side_images;
  final String videoLink;

  const land_model({required this.land_size,required this.land_location, required this.merchant_uid,required this.landDescription,required this.landPrice,required this.SproductCategory,required this.product_code,required this.time,required this.produc_front_images,required this.produc_back_images,required this.produc_side_images,required this.videoLink});

  land_model copyWith({
    String? land_size,
    String? land_location,
    String? merchant_uid,
    String? landDescription,
    double? landPrice,
    String? SproductCategory,
    String? product_code,
    DateTime? time,
    dynamic? produc_front_images,
    dynamic? produc_back_images,
    dynamic? produc_side_images,
    String? videoLink,

  }){ return land_model(

    land_size: land_size?? this.land_size,
    land_location: land_location?? this.land_location,
    merchant_uid: merchant_uid?? this.merchant_uid,
    landDescription: landDescription?? this.landDescription,
    landPrice: landPrice?? this.landPrice,
    SproductCategory: SproductCategory?? this.SproductCategory,
    product_code: product_code?? this.product_code,
    time: time?? this.time,
    produc_front_images: produc_front_images?? this.produc_front_images,
    produc_back_images: produc_back_images?? this.produc_back_images,
    produc_side_images: produc_side_images?? this.produc_side_images,
    videoLink:videoLink??this.videoLink,

  );}
  Map<String,dynamic> toMap() {
    return {


      'land_size': land_size,
      'land_location': land_location,
      'merchant_uid': merchant_uid,
      'landDescription': landDescription,
      'landPrice': landPrice,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'time': time,
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,
      'videoLink':videoLink

    };
  }
  factory land_model.fromSnapshot(DocumentSnapshot snap){
    return land_model(land_location: snap['land_location'], merchant_uid: snap['merchant_uid'], landDescription: snap['landDescription'], landPrice: snap['landPrice'], SproductCategory: snap['SproductCategory'],  product_code: snap['product_code'], time:DateTime.parse(snap['time']),produc_front_images: snap['produc_front_images'], produc_back_images: snap['produc_back_images'], produc_side_images: snap['produc_side_images'], land_size: snap['land_size'],videoLink:snap['videoLink']);
  }

  factory land_model.fromJson(Map<String, dynamic> snap) {
    return land_model(
      land_location: snap['land_location'], 
      merchant_uid: snap['merchant_uid'], 
      landDescription: snap['landDescription'],
       landPrice: double.tryParse(snap['landPrice'].toString()) ?? 0.0,
       SproductCategory: snap['SproductCategory'], 
        product_code: snap['product_code'], 
        time:DateTime.parse(snap['time']),
        produc_front_images: snap['produc_front_images'],
         produc_back_images: snap['produc_back_images'], 
         produc_side_images: snap['produc_side_images'],
          land_size: snap['land_size'],
          videoLink:snap['videoLink']!=null?snap['videoLink']:'');
  }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      land_location,
      merchant_uid,
      landDescription,
      landPrice,
      SproductCategory,
      product_code,
      time, produc_front_images,produc_back_images,produc_side_images,land_size,videoLink

    ];
  }
}