import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:business/models/product_model.dart';

class promo_model extends Equatable {
  final String promotionCode;
  final String store_name;
  final String store_photo;
  final String merchant_uid;
  final String promotionType;
  final String targetAudience;
  final List<product_model> products;
  final DateTime startDate;
  final DateTime endDate;
  final int minPurchaseRequired;
  final int maxDiscountLimit;
  final double budget;
  final String discountType;
  final double percentageOff;
  final double fixedAmountOff;
  final String bogoType;
  final String bundleDealType;
  const promo_model({
    required this.promotionCode,
    required this.store_name,
    required this.store_photo,
    required this.merchant_uid,
    required this.promotionType,
    required this.targetAudience,
    required this.products,
    required this.startDate,
    required this.endDate,
    required this.minPurchaseRequired,
    required this.maxDiscountLimit,
    required this.budget,
    required this.discountType,
    required this.percentageOff,
    required this.fixedAmountOff,
    required this.bogoType,
    required this.bundleDealType,
  });

  promo_model copyWith({
    String? promotionCode,
    String? store_name,
    String? store_photo,
    String? merchant_uid,
    String? promotionType,
    String? targetAudience,
    List<product_model>? products,
    DateTime? startDate,
    DateTime? endDate,
    int? minPurchaseRequired,
    int? maxDiscountLimit,
    double? budget,
    String? discountType,
    double? percentageOff,
    double? fixedAmountOff,
    String? bogoType,
    String? bundleDealType,
  }) {
    return promo_model(
      promotionCode: promotionCode ?? this.promotionCode,
      store_name: store_name ?? this.store_name,
      store_photo: store_photo ?? this.store_photo,
      merchant_uid: merchant_uid ?? this.merchant_uid,
      promotionType: promotionType ?? this.promotionType,
      targetAudience: targetAudience ?? this.targetAudience,
      products: products ?? this.products,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      minPurchaseRequired: minPurchaseRequired ?? this.minPurchaseRequired,
      maxDiscountLimit: maxDiscountLimit ?? this.maxDiscountLimit,
      budget: budget ?? this.budget,
      discountType: discountType ?? this.discountType,
      percentageOff: percentageOff ?? this.percentageOff,
      fixedAmountOff: fixedAmountOff ?? this.fixedAmountOff,
      bogoType: bogoType ?? this.bogoType,
      bundleDealType: bundleDealType ?? this.bundleDealType,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'promotionCode': promotionCode,
      'store_name': store_name,
      'store_photo': store_photo,
      'merchant_uid': merchant_uid,
      'promotionType': promotionType,
      'targetAudience': targetAudience,
      'products': products,
      'startDate': startDate,
      'endDate': endDate,
      'minPurchaseRequired': minPurchaseRequired,
      'maxDiscountLimit': maxDiscountLimit,
      'budget': budget,
      'discountType': discountType,
      'percentageOff': percentageOff,
      'fixedAmountOff': fixedAmountOff,
      'bogoType': bogoType,
      'bundleDealType': bundleDealType,
    };
  }

  factory promo_model.fromSnapshot(DocumentSnapshot snap) {
    return promo_model(
      promotionCode: snap['promotionCode'],
      store_name: snap['store_name'],
      store_photo: snap['store_photo'],
      merchant_uid: snap['merchant_uid'],
      promotionType: snap['promotionType'],
      targetAudience: snap['targetAudience'],
      products: snap['products'].toList(),
      startDate: snap['startDate'].toDate(),
      endDate: snap['endDate'].toDate(),
      minPurchaseRequired: snap['minPurchaseRequired'],
      maxDiscountLimit: snap['maxDiscountLimit'],
      budget: snap['budget'].toList(),
      discountType: snap['discountType'],
      percentageOff: snap['percentageOff'],
      fixedAmountOff: snap['fixedAmountOff'],
      bogoType: snap['bogoType'],
      bundleDealType: snap['bundleDealType'],
    );
  }
  factory promo_model.fromJson(Map<String, dynamic> snap) {
    return promo_model(
      promotionCode: snap['promotionCode'],
      store_name: snap['store_name'],
      store_photo: snap['store_photo'],
      merchant_uid: snap['merchant_uid'],
      promotionType: snap['promotionType'],
      targetAudience: snap['targetAudience'],
      products: snap['products'].toList(),
      startDate: snap['startDate'].toDate(),
      endDate: snap['endDate'].toDate(),
      minPurchaseRequired: snap['minPurchaseRequired'],
      maxDiscountLimit: snap['maxDiscountLimit'],
      budget: snap['budget'].toList(),
      discountType: snap['discountType'],
      percentageOff: snap['percentageOff'],
      fixedAmountOff: snap['fixedAmountOff'],
      bogoType: snap['bogoType'],
      bundleDealType: snap['bundleDealType'],
    );
  }

  String toJson() => json.encode(toMap());
  @override
  bool get stringify => true;
  List<Object?> get props {
    return [
      promotionCode,
      store_name,
      store_photo,
      merchant_uid,
      promotionType,
      targetAudience,
      products,
      startDate,
      endDate,
      minPurchaseRequired,
      maxDiscountLimit,
      budget,
      discountType,
      percentageOff,
      fixedAmountOff,
      bogoType,
      bundleDealType,
    ];
  }
}
