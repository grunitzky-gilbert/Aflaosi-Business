import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:business/models/order_product_model.dart';

//i will have to app this packages later
class orders_model extends Equatable {
  //define the variables needed for the order
  final List<order_product_model> products_ordered;
  final DateTime date;
  final String merchant_uid;
  final String user_name;
  final String address;
  final String countryCode;
  final String phone;
  final String userId;
  final String status;
  final String orderID;
  final String country;
  final String city;

  orders_model({
    required this.products_ordered,
    required this.date,
    required this.merchant_uid,
    required this.user_name,
    required this.address,
    required this.countryCode,
    required this.phone,
    required this.userId,
    required this.status,
    required this.orderID,
    required this.country,
    required this.city,
  });

  orders_model copyWith({
    List<order_product_model>? products_ordered,
    DateTime? date,
    String? merchant_uid,
    String? user_name,
    String? address,
    String? countryCode,
    String? phone,
    String? userId,
    String? status,
    String? orderID,
    String? country,
    String? city,
  }) {
    return orders_model(
      products_ordered: products_ordered ?? this.products_ordered,
      date: date ?? this.date,
      merchant_uid: merchant_uid ?? this.merchant_uid,
      user_name: user_name ?? this.user_name,
      address: address ?? this.address,
      countryCode: countryCode ?? this.countryCode,
      phone: phone ?? this.phone,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      orderID: orderID ?? this.orderID,
      country: country ?? this.country,
      city: city ?? this.city,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'products_ordered': products_ordered,
      'date': date,
      'merchant_uid': merchant_uid,
      'user_name': user_name,
      'address': address,
      'countryCode': countryCode,
      'phone': phone,
      'userId': userId,
      'status': status,
      'orderID': orderID,
      'country': country,
      'city': city,
    };
  }

  factory orders_model.fromSnapshot(DocumentSnapshot snap) {
    return orders_model(
      products_ordered: snap['products_ordered'],
      date: snap['date'].toDate(),
      merchant_uid: snap['merchant_uid'],
      user_name: snap['user_name'],
      address: snap['address'],
      countryCode: snap['countryCode'],
      phone: snap['phone'],
      userId: snap['userId'],
      status: snap['status'],
      orderID: snap['orderID'],
      country: snap['country'],
      city: snap['city'],
    );
  }

  factory orders_model.fromJson(Map<String, dynamic> snap) {
    return orders_model(
      products_ordered: snap['products_ordered'],
      date: snap['date'].toDate(),
      merchant_uid: snap['merchant_uid'],
      user_name: snap['user_name'],
      address: snap['address'],
      countryCode: snap['countryCode'],
      phone: snap['phone'],
      userId: snap['userId'],
      status: snap['status'],
      orderID: snap['orderID'],
      country: snap['country'],
      city: snap['city'],
    );
  }
  String toJson() => json.encode(toMap());

  @override
  bool get stringify => true;
  List<Object?> get props {
    return [
      products_ordered,
      date,
      merchant_uid,
      user_name,
      address,
      countryCode,
      phone,
      userId,
      status,
      orderID,
      country,
      city,
    ];
  }
}
