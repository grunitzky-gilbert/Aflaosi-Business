import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

//i will have to app this packages later
class notification_model extends Equatable{
  //define the variables needed for the order

  //user defined data
  final String message;
  final DateTime time;
  final bool status;
  final String id;


  notification_model({required this.message,required this.time, required this.status,required this.id});

  notification_model copyWith({
    String? message,
    DateTime? time,
    bool? status,
    String? id

  }){
    return notification_model(
      message:message??this.message,
      time:time??this.time,
      status:status??this.status,
      id:id??this.id,

    ) ;
  }
  Map<String,dynamic> toMap() {
    return {
      'message': message,
      'time': time,
      'status': status,
      'id': id,

    };
  }
  factory notification_model.fromSnapshot(DocumentSnapshot snap){

    return notification_model(message:snap['message'],time: snap['time'].toDate(), status: snap['status'],id:snap['id']);
  }

  factory notification_model.fromJson(Map<String, dynamic> snap) {
    return notification_model(message:snap['message'],time: snap['time'].toDate(), status: snap['status'],id:snap['id']);
  }
  String  toJson()=>json.encode(toMap());

  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      message,
      time,
      status,id

    ];
  }



}
