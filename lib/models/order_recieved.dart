import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:business/models/r_item_model.dart';

class orderRecieved_model extends Equatable {
  final String orderID;
  final String merchant_uid;
  final int total_product_quantity;
  final double subTotal;
  final List<r_item_model> items;
  final String user_id;

  const orderRecieved_model({
    required this.merchant_uid,
    required this.orderID,
    required this.total_product_quantity,
    required this.subTotal,
    required this.items,
    required this.user_id,
  });

  orderRecieved_model copyWith({
    String? orderID,
    String? merchant_uid,
    int? total_product_quantity,
    double? subTotal,
    List<r_item_model>? items,
    String? user_id,
  }) {
    return orderRecieved_model(
      orderID: orderID ?? this.orderID,
      total_product_quantity:
          total_product_quantity ?? this.total_product_quantity,
      subTotal: subTotal ?? this.subTotal,
      items: items ?? this.items,
      user_id: user_id ?? this.user_id,
      merchant_uid: merchant_uid ?? this.merchant_uid,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderID': orderID,
      'total_product_quantity': total_product_quantity,
      'subTotal': subTotal,
      'items': items,
      'user_id': user_id,
      'merchant_uid': merchant_uid,
    };
  }

  factory orderRecieved_model.fromSnapshot(DocumentSnapshot snap) {
    return orderRecieved_model(
      merchant_uid: snap['merchant_uid'],
      orderID: snap['orderID'],
      total_product_quantity: snap['total_product_quantity'],
      subTotal: snap['subTotal'],
      items: snap['items'],
      user_id: snap['user_id'],
    );
  }

  factory orderRecieved_model.fromJson(Map<String, dynamic> snap) {
    return orderRecieved_model(
      merchant_uid: snap['merchant_uid'],
      orderID: snap['orderID'],
      total_product_quantity: snap['total_product_quantity'],
      subTotal: snap['subTotal'],
      items: snap['items'],
      user_id: snap['user_id'],
    );
  }

  String toJson() => json.encode(toMap());
  @override
  bool get stringify => true;
  List<Object?> get props {
    return [
      orderID,
      total_product_quantity,
      subTotal,
      items,
      user_id,
      merchant_uid,
    ];
  }
}
