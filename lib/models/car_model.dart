
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class car_model extends Equatable{


  final String merchant_uid;
  final String productDescription;
  final double product_price;
  final String SproductCategory;
  final String product_code;
  final int productQuantity;
  final String brand;
  final String model;
  final DateTime time;
  final int year_manufactured;
  final String color;
  final String Transmition;
  final String selectedfuel;
  final String selectedDriveTrain;
  final int Seat;
  final int Cylinders;
  final double Engine_size;
  final double Horsepower;
  final String status;
  final dynamic produc_front_images;
  final dynamic produc_back_images;
  final dynamic produc_side_images;
  final String videoLink;



  const car_model({required this.year_manufactured,required this.color,required this.Transmition,required this.selectedfuel,required this.selectedDriveTrain,required this.Seat,required this.Cylinders,required this.Engine_size,required this.Horsepower,required this.status,  required this.merchant_uid,required this.productDescription,required this.product_price,required this.SproductCategory,required this.product_code,required this.productQuantity,required this.time,required this.brand,required this.model,required this.produc_front_images,required this.produc_back_images,required this.produc_side_images, required this.videoLink});

  car_model copyWith({
    String? merchant_uid,
    String? productDescription,
    double? product_price,
    String? SproductCategory,
    String? product_code,
    int? productQuantity,
    DateTime? time,
    String? brand,
    String? model,
    int? year_manufactured,
    String? color,
    String? Transmition,
    String? selectedfuel,
    String? selectedDriveTrain,
    int? Seat,
    int? Cylinders,
    double? Engine_size,
    double? Horsepower,
    String? status,
    dynamic? produc_front_images,
    dynamic? produc_back_images,
    dynamic? produc_side_images,
    String? videoLink,

  }){ return car_model(

    merchant_uid: merchant_uid?? this.merchant_uid,
    productDescription: productDescription?? this.productDescription,
    product_price: product_price?? this.product_price,
    SproductCategory: SproductCategory?? this.SproductCategory,
    product_code: product_code?? this.product_code,
    productQuantity: productQuantity?? this.productQuantity,
    time: time?? this.time,
    brand:brand?? this.brand,
    model: model?? this.model,
    year_manufactured: year_manufactured?? this.year_manufactured,
    color: color?? this.color,
    Transmition: Transmition?? this.Transmition,
    selectedfuel: selectedfuel?? this.selectedfuel,
    selectedDriveTrain: selectedDriveTrain?? this.selectedDriveTrain,
    Seat: Seat?? this.Seat,
    Cylinders: Cylinders?? this.Cylinders,
    Engine_size: Engine_size?? this.Engine_size,
    Horsepower: Horsepower?? this.Horsepower,
    status: status?? this.status,
    produc_front_images: produc_front_images?? this.produc_front_images,
    produc_back_images: produc_back_images?? this.produc_back_images,
    produc_side_images: produc_side_images?? this.produc_side_images,
    videoLink:videoLink??this.videoLink,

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
      'year_manufactured': year_manufactured,
      'color': color,
      'Transmition': Transmition,
      'selectedfuel': selectedfuel,
      'selectedDriveTrain': selectedDriveTrain,
      'Seat': Seat,
      'Cylinders': Cylinders,
      'Engine_size': Engine_size,
      'Horsepower': Horsepower,
      'status': status,
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,
      'videoLink':videoLink
    };
  }
  factory car_model.fromSnapshot(DocumentSnapshot snap){

    return car_model(status: snap['status'],Horsepower: snap['Horsepower'],Engine_size: snap['Engine_size'],Cylinders: snap['Cylinders'],Seat: snap['Seat'],selectedDriveTrain: snap['selectedDriveTrain'],selectedfuel: snap['selectedfuel'],Transmition: snap['Transmition'],color: snap['color'],year_manufactured: snap['year_manufactured'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: snap['product_price'], SproductCategory: snap['SproductCategory'], product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],model: snap['model'],produc_front_images: snap['produc_front_images'], produc_back_images: snap['produc_back_images'], produc_side_images: snap['produc_side_images'],videoLink:snap['videoLink']);
  }

  factory car_model.fromJson(Map<String, dynamic> snap) {

    return car_model(status: snap['status'],Horsepower: snap['Horsepower'],Engine_size: snap['Engine_size'],Cylinders: snap['Cylinders'],Seat: snap['Seat'],selectedDriveTrain: snap['selectedDriveTrain'],selectedfuel: snap['selectedfuel'],Transmition: snap['Transmition'],color: snap['color'],year_manufactured: snap['year_manufactured'], merchant_uid: snap['merchant_uid'], productDescription: snap['productDescription'], product_price: double.tryParse(snap['product_price'].toString()) ?? 0.0, SproductCategory: snap['SproductCategory'], product_code: snap['product_code'], productQuantity: snap['productQuantity'], time:DateTime.parse(snap['time']),brand: snap['brand'],model: snap['model'],produc_front_images: snap['produc_front_images'], produc_back_images: snap['produc_back_images'], produc_side_images: snap['produc_side_images'],videoLink:snap['videoLink']!=null?snap['videoLink']:'');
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
      year_manufactured,
      color,
      Transmition,
      selectedfuel,
      selectedDriveTrain,
      Seat,
      Cylinders,
      Engine_size,
      Horsepower,
      status, produc_front_images,produc_back_images,produc_side_images,videoLink

    ];
  }
}

