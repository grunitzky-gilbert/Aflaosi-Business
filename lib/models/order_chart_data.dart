import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class order_chart_model extends Equatable{
  final int id;
  final String orderID;
  final String merchant_uid;
  final String product_code;
  final String product_name;
  final double product_price;
  final int product_quantity;
  final DateTime time;

  order_chart_model({required this.id,required this.orderID,required this.merchant_uid, required this.product_code, required this.product_name,required this.product_price,required this.product_quantity, required this.time});

  order_chart_model copyWith({
    String? orderID,
    String? merchant_uid,
    String? product_code,
    String? product_name,
    double? product_price,
    int? product_quantity,
    DateTime? time,
    int? id
  }){
    return order_chart_model(
      orderID:orderID??this.orderID,
      merchant_uid:merchant_uid??this.merchant_uid,
      product_code:product_code??this.product_code,
      product_name:product_name??this.product_name,
      product_price:product_price??this.product_price,
      product_quantity:product_quantity??this.product_quantity,
      time:time??this.time,
      id:id??this.id,

    ) ;
  }
  Map<String,dynamic> toMap() {
    return {
      'orderID': orderID,
      'merchant_uid': merchant_uid,
      'product_code': product_code,
      'product_name': product_name,
      'product_price': product_price,
      'product_quantity': product_quantity,
      'time': time,
      'id': id
    };
  }
  factory order_chart_model.fromSnapshot(DocumentSnapshot snap){
    return order_chart_model(orderID:snap['orderID'],merchant_uid: snap['merchant_uid'], product_code: snap['product_code'], product_name: snap['product_name'], product_price: snap['product_price'], product_quantity: snap['product_quantity'], time: DateTime.parse(snap['time']),id:snap['id']);
  }

  factory order_chart_model.fromJson(Map<String, dynamic> snap) {
    return order_chart_model(orderID:snap['orderID'],merchant_uid: snap['merchant_uid'], product_code: snap['product_code'], product_name: snap['product_name'], product_price: (snap['product_price'].round()).toDouble(), product_quantity: snap['product_quantity'], time: DateTime.parse(snap['time']),id:snap['id']);

  }
  String  toJson()=>json.encode(toMap());

  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      orderID,
      merchant_uid,
      product_code,
      product_name,
      product_price,
      product_quantity,
      time,
      id

    ];
  }

}
