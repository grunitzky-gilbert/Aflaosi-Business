
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';


class follower_model extends Equatable{
  final String buyer_name;
  final String buyer_uid;
  final dynamic buy_photo;
  final String buyer_contact;
  final String merchant_name;
  final String merchant_uid;
  final dynamic merchant_photo;
  final String merchant_contact;
  final DateTime time;

  const follower_model({required this.buyer_name, required this.buyer_uid,required this.buy_photo,required this.buyer_contact,required this.merchant_name,required this.merchant_uid,required this.merchant_photo,required this.merchant_contact,required this.time});

  follower_model copyWith({
    String? buyer_name,
    String? buyer_uid,
    dynamic buy_photo,
    String? buyer_contact,
    String? merchant_name,
    String? merchant_uid,
    dynamic merchant_photo,
    String? merchant_contact,
    DateTime? time,

  }){ return follower_model(

    buyer_name: buyer_name?? this.buyer_name,
    buyer_uid: buyer_uid?? this.buyer_uid,
    buy_photo: buy_photo?? this.buy_photo,
    buyer_contact: buyer_contact?? this.buyer_contact,
    merchant_name: merchant_name?? this.merchant_name,
    merchant_uid: merchant_uid?? this.merchant_uid,
    merchant_photo: merchant_photo?? this.merchant_photo,
    merchant_contact: merchant_contact?? this.merchant_contact,
    time: time?? this.time,

  );}
  Map<String,dynamic> toMap() {
    return {


      'buyer_name': buyer_name,
      'buyer_uid': buyer_uid,
      'buy_photo': buy_photo,
      'buyer_contact': buyer_contact,
      'merchant_name': merchant_name,
      'merchant_uid': merchant_uid,
      'merchant_photo': merchant_photo,
      'merchant_contact': merchant_contact,
      'time': time,

    };
  }
  factory follower_model.fromSnapshot(DocumentSnapshot snap){
    return follower_model(buyer_name: snap['buyer_name'], buyer_uid: snap['buyer_uid'], buy_photo: snap['buy_photo'], buyer_contact: snap['buyer_contact'], merchant_name: snap['merchant_name'], merchant_uid: snap['merchant_uid'], merchant_photo: snap['merchant_photo'], merchant_contact: snap['merchant_contact'], time:DateTime.parse(snap['time']));
  }

  factory follower_model.fromJson(Map<String, dynamic> snap) {
    return follower_model(buyer_name: snap['buyer_name'], buyer_uid: snap['buyer_uid'], buy_photo: snap['buy_photo'], buyer_contact: snap['buyer_contact'], merchant_name: snap['merchant_name'], merchant_uid: snap['merchant_uid'], merchant_photo: snap['merchant_photo'], merchant_contact: snap['merchant_contact'], time:DateTime.parse(snap['time']));
  }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      buyer_name,
      buyer_uid,
      buy_photo,
      buyer_contact,
      merchant_name,
      merchant_uid,
      merchant_photo,
      merchant_contact,
      time

    ];
  }
}