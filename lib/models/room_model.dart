
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class room_model extends Equatable{


  final String room_location;
  final String merchant_uid;
  final String roomDescription;
  final String roomType;
  final double product_price;
  final String SproductCategory;
  final String product_code;
  final DateTime time;
  final dynamic produc_front_images;
  final dynamic produc_back_images;
  final dynamic produc_side_images;
  final String videoLink;

  const room_model({required this.room_location, required this.merchant_uid,required this.roomDescription,required this.roomType,required this.product_price,required this.SproductCategory,required this.product_code,required this.time,required this.produc_front_images,required this.produc_back_images,required this.produc_side_images,required this.videoLink});

  room_model copyWith({
    String? room_location,
    String? merchant_uid,
    String? roomDescription,
    String? roomType,
    double? product_price,
    String? SproductCategory,
    String? product_code,
    DateTime? time,
    dynamic? produc_front_images,
    dynamic? produc_back_images,
    dynamic? produc_side_images,
    String? videoLink,

  }){ return room_model(

    room_location: room_location?? this.room_location,
    merchant_uid: merchant_uid?? this.merchant_uid,
    roomDescription: roomDescription?? this.roomDescription,
    roomType: roomType?? this.roomType,
    product_price: product_price?? this.product_price,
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


      'room_location': room_location,
      'merchant_uid': merchant_uid,
      'roomDescription': roomDescription,
      'roomType': roomType,
      'product_price': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'time': time,
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,
      'videoLink':videoLink

    };
  }
  factory room_model.fromSnapshot(DocumentSnapshot snap){
    return room_model(room_location: snap['room_location'], merchant_uid: snap['merchant_uid'], roomDescription: snap['roomDescription'], roomType: snap['roomType'], product_price: snap['product_price'], SproductCategory: snap['SproductCategory'],  product_code: snap['product_code'], time:DateTime.parse(snap['time']),produc_front_images: snap['produc_front_images'], produc_back_images:snap['produc_back_images'], produc_side_images:snap['produc_side_images'],videoLink:snap['videoLink']);
  }

  factory room_model.fromJson(Map<String, dynamic> snap) {
    return room_model(
        room_location: snap['roomLocation'],
        merchant_uid: snap['merchant_uid'],
        roomDescription: snap['productDescription'],
        roomType: snap['roomType'],
        product_price: double.tryParse(snap['product_price'].toString()) ?? 0.0,
        SproductCategory: snap['SproductCategory'],
        product_code: snap['product_code'],
        time: DateTime.parse(snap['time']),
        produc_front_images: snap['produc_front_images'],
        produc_back_images: snap['produc_back_images'],
        produc_side_images: snap['produc_side_images'],
        videoLink:snap['videoLink']!=null?snap['videoLink']:''
        ); }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      room_location,
      merchant_uid,
      roomDescription,
      roomType,
      product_price,
      SproductCategory,
      product_code,
      time,produc_front_images,produc_back_images,produc_side_images,videoLink

    ];
  }
}