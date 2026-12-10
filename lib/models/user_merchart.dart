import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class merchant_model extends Equatable {
  final String business_owner_name;
  final String business_phone_number;
  final String business_name;
  final String business_country;
  final String business_city;
  final String merchant_email;
  final String merchant_password;
  final dynamic business_owner_photo;
  final dynamic business_photo;
  final double balance;
  final double assets;
  final String merchant_uid;
  final int review;
  final String authorization;
  final String paymentOption;
  final String token;
  final DateTime date;
  final String registered;
  final String businessCate;
  final String planId;
  final String reference;
  final String referralCode;
  final String status;
  final DateTime endDate;
  final String paymentAuthorizationUrl;
  final double latitude;
  final double longitude;

  const merchant_model({
    required this.businessCate,
    required this.business_owner_name,
    required this.business_phone_number,
    required this.business_name,
    required this.business_country,
    required this.business_city,
    required this.merchant_email,
    required this.merchant_password,
    required this.business_owner_photo,
    required this.business_photo,
    required this.assets,
    required this.balance,
    required this.merchant_uid,
    required this.review,
    required this.authorization,
    required this.paymentOption,
    required this.token,
    required this.date,
    required this.registered,
    required this.planId,
    required this.reference,
    required this.referralCode,
    required this.status,
    required this.endDate,
    required this.paymentAuthorizationUrl,
    required this.latitude,
    required this.longitude,
  });

  merchant_model copyWith({
    String? business_owner_name,
    String? business_phone_number,
    String? business_name,
    String? business_country,
    String? business_city,
    String? merchant_email,
    String? merchant_password,
    dynamic business_owner_photo,
    dynamic business_photo,
    double? assets,
    double? balance,
    String? merchant_uid,
    int? review,
    String? authorization,
    String? paymentOption,
    String? token,
    DateTime? date,
    String? registered,
    String? businessCate,
    String? planId,
    String? reference,
    String? referralCode,
    String? status,
    DateTime? endDate,
    String? paymentAuthorizationUrl,
    double? latitude,
    double? longitude,
  }) {
    return merchant_model(
      business_owner_name: business_owner_name ?? this.business_owner_name,
      business_phone_number:
          business_phone_number ?? this.business_phone_number,
      business_name: business_name ?? this.business_name,
      business_country: business_country ?? this.business_country,
      business_city: business_city ?? this.business_city,
      merchant_email: merchant_email ?? this.merchant_email,
      merchant_password: merchant_password ?? this.merchant_password,
      business_owner_photo: business_owner_photo ?? this.business_owner_photo,
      business_photo: business_photo ?? this.business_photo,
      assets: assets ?? this.assets,
      balance: balance ?? this.balance,
      merchant_uid: merchant_uid ?? this.merchant_uid,
      review: review ?? this.review,
      authorization: authorization ?? this.authorization,
      paymentOption: paymentOption ?? this.paymentOption,
      token: token ?? this.token,
      date: date ?? this.date,
      registered: registered ?? this.registered,
      businessCate: businessCate ?? this.businessCate,
      planId: planId ?? this.planId,
      reference: reference ?? this.reference,
      referralCode: referralCode ?? this.referralCode,
      status: status ?? this.status,
      endDate: endDate ?? this.endDate,
      paymentAuthorizationUrl:
          paymentAuthorizationUrl ?? this.paymentAuthorizationUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'business_owner_name': business_owner_name,
      'business_phone_number': business_phone_number,
      'business_name': business_name,
      'business_country': business_country,
      'business_city': business_city,
      'merchant_email': merchant_email,
      'merchant_password': merchant_password,
      'business_owner_photo': business_owner_photo,
      'business_photo': business_photo,
      'balance': balance,
      'assets': assets,
      'merchant_uid': merchant_uid,
      'review': review,
      'authorization': authorization,
      'paymentOption': paymentOption,
      'token': token,
      'date': date.toIso8601String(),
      'registered': registered,
      'businessCate': businessCate,
      'planId': planId,
      'reference': reference,
      'referralCode': referralCode,
      'status': status,
      'endDate': endDate.toIso8601String(),
      'paymentAuthorizationUrl': paymentAuthorizationUrl,
      'longitude': longitude,
      'latitude': latitude,
    };
  }

  factory merchant_model.fromSnapshot(DocumentSnapshot snap) {
    return merchant_model(
      business_owner_name: snap['business_owner_name'],
      business_phone_number: snap['business_phone_number'],
      business_name: snap['business_name'],
      business_country: snap['business_country'],
      business_city: snap['business_city'],
      merchant_email: snap['merchant_email'],
      merchant_password: snap['merchant_password'],
      business_owner_photo: snap['business_owner_photo'],
      business_photo: snap['business_photo'],
      assets: (snap['assets'] as num).toDouble(),
      balance: (snap['balance'] as num).toDouble(),
      merchant_uid: snap['merchant_uid'],
      review: snap['review'],
      authorization: snap['authorization'],
      paymentOption: snap['paymentOption'],
      token: snap['token'],
      date: DateTime.parse(snap['date']),
      registered: snap['registered'],
      businessCate: snap['businessCate'],
      planId: snap['planId'],
      reference: snap['reference'],
      referralCode: snap['referralCode'],
      status: snap['status'],
      endDate: DateTime.parse(snap['endDate']),
      paymentAuthorizationUrl: snap['paymentAuthorizationUrl'],
      longitude:snap['longitude']==null?0.0: snap['longitude'] is num?(snap['longitude'] as num).toDouble():double.tryParse(snap['longitude'])??0.0,
      latitude:snap['latitude']==null?0.0: snap['latitude'] is num?(snap['latitude'] as num).toDouble():double.tryParse(snap['latitude'])??0.0 ,
    );
  }

  factory merchant_model.fromJson(Map<String, dynamic> snap) {
    return merchant_model(
      business_owner_name: snap['business_owner_name'],
      business_phone_number: snap['business_phone_number'],
      business_name: snap['business_name'],
      business_country: snap['business_country'],
      business_city: snap['business_city'],
      merchant_email: snap['merchant_email'],
      merchant_password: snap['merchant_password'],
      business_owner_photo: snap['business_owner_photo'],
      business_photo: snap['business_photo'],
      assets: (snap['assets'] as num).toDouble(),
      balance: (snap['balance'] as num).toDouble(),
      merchant_uid: snap['merchant_uid'],
      review: snap['review'],
      authorization: snap['authorization'],
      paymentOption: snap['paymentOption'],
      token: snap['token'],
      date: DateTime.parse(snap['date']),
      registered: snap['registered'],
      businessCate: snap['businessCate'],
      planId: snap['planId'],
      reference: snap['reference'],
      referralCode: snap['referralCode'],
      status: snap['status'],
      endDate: DateTime.parse(snap['endDate']),
      paymentAuthorizationUrl: snap['paymentAuthorizationUrl'],
      longitude:snap['longitude']==null?0.0: snap['longitude'] is num?(snap['longitude'] as num).toDouble():double.tryParse(snap['longitude'])??0.0,
      latitude:snap['latitude']==null?0.0: snap['latitude'] is num?(snap['latitude'] as num).toDouble():double.tryParse(snap['latitude'])??0.0 ,
    );
  }

  String toJson() => json.encode(toMap());
  @override
  bool get stringify => true;
  List<Object?> get props {
    return [
      business_owner_name,
      business_phone_number,
      business_name,
      business_country,
      business_city,
      merchant_email,
      merchant_password,
      business_owner_photo,
      business_owner_photo,
      assets,
      balance,
      merchant_uid,
      review,
      authorization,
      paymentOption,
      token,
      date,
      registered,
      businessCate,
      planId,
      reference,
      referralCode,
      status,
      endDate,
      paymentAuthorizationUrl,
      longitude,
      latitude,
    ];
  }

}
