
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class product_promotion_model extends Equatable{

  final String product_code;
  final String promotion_type;
  final DateTime time;

  const product_promotion_model({required this.product_code, required this.promotion_type,required this.time});

  product_promotion_model copyWith({
    String? product_code,
    String? promotion_type,
    DateTime? time,

  }){ return product_promotion_model(

    product_code: product_code?? this.product_code,
    promotion_type: promotion_type?? this.promotion_type,
    time: time?? this.time,

  );}
  Map<String,dynamic> toMap() {
    return {


      'product_code': product_code,
      'promotion_type': promotion_type,
      'time': time,

    };
  }
  factory product_promotion_model.fromSnapshot(DocumentSnapshot snap){
    return product_promotion_model(product_code: snap['product_code'], promotion_type: snap['promotion_type'], time:snap['time'].toDate());
  }

  factory product_promotion_model.fromJson(Map<String, dynamic> snap) {
    return product_promotion_model(product_code: snap['product_code'], promotion_type: snap['promotion_type'], time:snap['time'].toDate());
  }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      product_code,
      promotion_type,
      time

    ];
  }
}