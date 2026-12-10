import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';


class phone_and_tablet_model extends Equatable{


  final String merchant_uid;
  final String productDescription;
  final double product_price;
  final String SproductCategory;
  final String product_code;
  final int productQuantity;
  final String brand;
  final String model;
  final DateTime time;
  final String selectedCat;
  final String color;
  final String Screen_size;
  final String RAM;
  final String internal_Storage;
  final String os;
  final String Resolution;
  final String SIM;
  final String card_Slot;
  final String selfie_camera;
  final String main_camera;
  final String Battery;
  final String Features;
  final String status;
  final dynamic produc_front_images;
  final dynamic produc_back_images;
  final dynamic produc_side_images;
  final String videoLink;


  const phone_and_tablet_model({required this.Screen_size,required this.RAM,required this.internal_Storage,required this.os,required this.Resolution,required this.SIM,required this.card_Slot,required this.selfie_camera,required this.main_camera,required this.Battery,required this.Features, required this.selectedCat,required this.color,required this.status,required this.merchant_uid,required this.productDescription,required this.product_price,required this.SproductCategory,required this.product_code,required this.productQuantity,required this.time,required this.brand,required this.model,required this.produc_front_images,required this.produc_back_images,required this.produc_side_images,required this.videoLink});

  phone_and_tablet_model copyWith({

    String? merchant_uid,
    String? productDescription,
    double? product_price,
    String? SproductCategory,
    String? product_code,
    int? productQuantity,
    String? brand,
    String? model,
    DateTime? time,
    String? selectedCat,
    String? color,
    String? Screen_size,
    String? RAM,
    String? internal_Storage,
    String? os,
    String? Resolution,
    String? SIM,
    String? card_Slot,
    String? selfie_camera,
    String? main_camera,
    String? Battery,
    String? Features,
    String? status,
    dynamic? produc_front_images,
    dynamic? produc_back_images,
    dynamic? produc_side_images,
    String? videoLink

  }){ return phone_and_tablet_model(

    merchant_uid: merchant_uid?? this.merchant_uid,
    productDescription: productDescription?? this.productDescription,
    product_price: product_price?? this.product_price,
    SproductCategory: SproductCategory?? this.SproductCategory,
    product_code: product_code?? this.product_code,
    productQuantity: productQuantity?? this.productQuantity,
    time: time?? this.time,
    brand:brand?? this.brand,
    model: model?? this.model,
    selectedCat: selectedCat?? this.selectedCat,
    color: color?? this.color,
    Screen_size: Screen_size?? this.Screen_size,
    RAM: RAM?? this.RAM,
    internal_Storage: internal_Storage?? this.internal_Storage,
    os: os?? this.os,
    Resolution: Resolution?? this.Resolution,
    SIM: SIM?? this.SIM,
    card_Slot: card_Slot?? this.card_Slot,
    selfie_camera: selfie_camera?? this.selfie_camera,
    main_camera: main_camera?? this.main_camera,
    Battery: Battery?? this.Battery,
    Features: Features?? this.Features,
    status: status?? this.status,
    produc_front_images: produc_front_images?? this.produc_front_images,
    produc_back_images: produc_back_images?? this.produc_back_images,
    produc_side_images: produc_side_images?? this.produc_side_images,
    videoLink:videoLink?? this.videoLink,

  );}
  Map<String,dynamic> toMap() {
    return {
      'merchant_uid': merchant_uid,
      'productDescription': productDescription,
      'product_price': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'productQuantity': productQuantity,
      'time': time,
      'model': model,
      'brand': brand,
      'selectedCat': selectedCat,
      'Screen_size': Screen_size,
      'color': color,
      'RAM': RAM,
      'internal_Storage': internal_Storage,
      'os': os,
      'Resolution': Resolution,
      'SIM': SIM,
      'card_Slot': card_Slot,
      'selfie_camera': selfie_camera,
      'main_camera': main_camera,
      'Battery': Battery,
      'Features': Features,
      'status': status,
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,
      'videoLink':videoLink

    };
  }
  factory phone_and_tablet_model.fromSnapshot(DocumentSnapshot snap){
    return phone_and_tablet_model(status: snap['status'],color: snap['color'],selectedCat: snap['selectedCat'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: snap['product_price'], SproductCategory: snap['SproductCategory'],  product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],model: snap['model'], Screen_size: snap['Screen_size'], RAM: snap['RAM'], internal_Storage: snap['internal_Storage'], card_Slot: snap['card_Slot'], os: snap['os'], Resolution: snap['Resolution'], SIM: snap['SIM'], selfie_camera: snap['selfie_camera'], main_camera: snap['main_camera'], Battery:snap['Battery'], Features:snap['Features'],produc_front_images: snap['produc_front_images'], produc_back_images:snap['produc_back_images'], produc_side_images: snap['produc_side_images'],videoLink:snap['videoLink']);
    //return phone_and_tablet_model(status: snap['status'],color: snap['color'],selectedCat: snap['selectedCat'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: snap['product_price'], SproductCategory: snap['SproductCategory'],  product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],model: snap['model'], Screen_size: snap['Screen_size'], RAM: snap['RAM'], internal_Storage: snap['internal_Storage'], card_Slot: snap['card_Slot'], os: snap['os'], Resolution: snap['Resolution'], SIM: snap['SIM'], selfie_camera: snap['selfie_camera'], main_camera: snap['main_camera'], Battery:snap['Battery'], Features:snap['Features'],produc_front_images: callCenter.convertBufferToUint8List(snap['produc_front_images']), produc_back_images: callCenter.convertBufferToUint8List(snap['produc_back_images']), produc_side_images: callCenter.convertBufferToUint8List(snap['produc_side_images']));
  }

  factory phone_and_tablet_model.fromJson(Map<String, dynamic> snap) {
    return phone_and_tablet_model(status: snap['status'],color: snap['color'],selectedCat: snap['selectedCat'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: double.tryParse(snap['product_price'].toString()) ?? 0.0,SproductCategory: snap['SproductCategory'],  product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],model: snap['model'], Screen_size: snap['Screen_size'], RAM: snap['RAM'], internal_Storage: snap['internal_Storage'], card_Slot: snap['card_Slot'], os: snap['os'], Resolution: snap['Resolution'], SIM: snap['SIM'], selfie_camera: snap['selfie_camera'], main_camera: snap['main_camera'], Battery:snap['Battery'], Features:snap['Features'],produc_front_images: snap['produc_front_images'], produc_back_images:snap['produc_back_images'], produc_side_images: snap['produc_side_images'],videoLink:snap['videoLink'] !=null?snap['videoLink']:'');

    //return phone_and_tablet_model(status: snap['status'],color: snap['color'],selectedCat: snap['selectedCat'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: snap['product_price'], SproductCategory: snap['SproductCategory'],  product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],model: snap['model'], Screen_size: snap['Screen_size'], RAM: snap['RAM'], internal_Storage: snap['internal_Storage'], card_Slot: snap['card_Slot'], os: snap['os'], Resolution: snap['Resolution'], SIM: snap['SIM'], selfie_camera: snap['selfie_camera'], main_camera: snap['main_camera'], Battery:snap['Battery'], Features:snap['Features'],produc_front_images: callCenter.convertBufferToUint8List(snap['produc_front_images']), produc_back_images: callCenter.convertBufferToUint8List(snap['produc_back_images']), produc_side_images: callCenter.convertBufferToUint8List(snap['produc_side_images']));
  }

  String  toJson()=>json.encode(toMap());
  @override
  bool get stringify=>true;
  List<Object?> get props {
    return[
      merchant_uid,
      productDescription,
      product_price,
      SproductCategory,
      product_code,
      productQuantity,
      time,
      brand,
      model,
      selectedCat,
      Screen_size,
      color,
      RAM,
      internal_Storage,
      os,
      Resolution,
      SIM,
      card_Slot,
      selfie_camera,
      main_camera,
      Battery,
      Features,
      status, produc_front_images,produc_back_images,produc_side_images,videoLink

    ];
  }
}

