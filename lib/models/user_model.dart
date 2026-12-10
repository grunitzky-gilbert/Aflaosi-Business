import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class user_model extends Equatable{
  final String user_name;
  final String user_phone_number;
  final String user_country;
  final String user_city;
  final String user_email;
  final String user_password;
  final dynamic user_photo;
  final String user_uid;
  final String authorization;
  final String token;

  const user_model({required this.user_name, required this.user_phone_number,required this.user_country,required this.user_city,required this.user_email,required this.user_password,required this.user_photo,required this.user_uid,required this.authorization,required this.token});

  user_model copyWith({
    String? user_name,
    String? user_phone_number,
    String? user_country,
    String? user_city,
    String? user_email,
    String? user_password,
    dynamic user_photo,
    String? user_uid,
    String? authorization,
    String? token

  }){ return user_model(
    user_name: user_name?? this.user_name,
    user_phone_number: user_phone_number?? this.user_phone_number,
    user_country: user_country?? this.user_country,
    user_city: user_city?? this.user_city,
    user_email: user_email?? this.user_email,
    user_password: user_password?? this.user_password,
    user_photo: user_photo?? this.user_photo,
    user_uid: user_uid?? this.user_uid,
    authorization: authorization?? this.authorization,
    token: token?? this.token,

  );}
  Map<String,dynamic> toMap() {
    return {
      'user_name': user_name,
      'user_phone_number': user_phone_number,
      'user_country': user_country,
      'user_city': user_city,
      'user_email': user_email,
      'user_password': user_password,
      'user_photo': user_photo,
      'user_uid': user_uid,
      'authorization': authorization,
      'token': token,
    };
  }
  factory user_model.fromSnapshot(DocumentSnapshot snap){
    return user_model(
        user_name: snap['user_name'],
        user_phone_number: snap['user_phone_number'],
        user_country: snap['user_country'],
        user_city: snap['user_city'],
        user_email: snap['user_email'],
        user_password: snap['user_password'],
        user_photo:snap['user_photo'],
        user_uid: snap['user_uid'],
        authorization: snap['authorization'],
        token:snap['token']);
  }
  factory user_model.fromJson(Map<String, dynamic> snap) {
    return user_model(user_name: snap['user_name'], user_phone_number: snap['user_phone_number'], user_country: snap['user_country'], user_city: snap['user_city'], user_email: snap['user_email'], user_password: snap['user_password'], user_photo:snap['user_photo'], user_uid: snap['user_uid'],authorization: snap['authorization'],token:snap['token']);

  }
  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  @override
  List<Object?> get props {
    return[
      user_name,
      user_phone_number,
      user_country,
      user_city,
      user_email,
      user_password,
      user_photo,
      user_uid,
      authorization,token
    ];
  }
}