import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:business/services/getBase.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;
import 'dart:typed_data' as ty;

class call_api {
  //all endpoints

  //hase url for the api
  String? base_url = "https://aflaosi.com/api";
  // String? base_url;

  Future<String> getBaseUrl() async {
    base_url ??= await BaseUrlManager().getBaseUrl();
    return base_url!;
  }

  // Synchronous getter (only works after async fetch)
  String get baseUrl {
    if (base_url == null) {
      throw Exception('https://aflaosi.com/api');
    }
    return base_url!;
  }

  //get business token
  Future<Map<String, dynamic>> getStock(
    String business_id,
    String authorization,
  ) async {
    //first of all, i have to generate token for a business
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getStock/:${business_id}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
      // body:b_getToken message: "Retrieved",
    );

    return convert.jsonDecode(responsew.body);
  }

  //check account status
  Future<bool> checkAccount(String business_id) async {
    //first of all, i have to generate token for a business
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getSuspended/:${business_id}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
      // body:b_getToken
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    bool message = data3['status'];
    return message;
  }

  //get business token

  Future<String> getToken(String business_id) async {
    //first of all, i have to generate token for a business

    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getBusinessToken/:${business_id}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
      // body:b_getToken
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    var message = data3['tokenw'];
    return message;
  }

  Future<Map<String, dynamic>> getAgent(
    String agentCode,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getAgent");
    Map notification_data = {"agentCode": agentCode};
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //forgot password
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final authTokenEndPoint = Uri.parse("$base_url/business-forgot-password");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };

    Map notificationData = {"email": email};

    final addProduct = jsonEncode(notificationData);
    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //reset-password
  Future<Map<String, dynamic>> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    final authTokenEndPoint = Uri.parse("$base_url/business-reset-password',");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };

    Map notificationData = {
      "email": email,
      "otp": otp,
      "newPassword": newPassword,
    };

    final addProduct = jsonEncode(notificationData);
    http.Response responsew = await http.post(
      authTokenEndPoint,
      headers: headers_,
      body: addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get agent commission
  Future<Map<String, dynamic>> getAgentCommissionAnnex(
    String product_code,
    String transaction_id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getAgentCommissionAnnex",
    );
    Map notification_data = {
      "product_code": product_code,
      "transaction_id": transaction_id,
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //reward agents commission
  Future<Map<String, dynamic>> rewardComission(
    String transaction_id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/rewardComission");
    Map notification_data = {"transaction_id": transaction_id};
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //cancel commission
  Future<Map<String, dynamic>> CancellComission(
    String transaction_id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/CancelComission");
    Map notification_data = {"transaction_id": transaction_id};
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  Future<String> shortenUrl(String longUrl) async {
    //first of all, i have to generate token for a business

    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse("${base_url}/shorten");
    Map notification_data = {'longUrl': longUrl};
    final b_addBusiness = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: b_addBusiness,
    );
    return convert.jsonDecode(responsew.body)['shortUrl'];
  }

  //add business
  Future<Map<String, dynamic>> addBusiness(
    String business_owner_name,
    String business_phone_number,
    String business_name,
    String business_country,
    String business_city,
    String merchant_email,
    String merchant_password,
    ty.Uint8List business_owner_photo,
    ty.Uint8List business_photo,
    double balance,
    double assets,
    String merchant_uid,
    int review,
    String authorization,
    String paymentOption,
    String token,
    DateTime date,
    String registered,
    String businessCate,
    String planId,
    String reference,
    String referralCode,
    String status,
    DateTime endDate,
    String paymentAuthorizationUrl,
    double longitude,
    double latitude,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addBusiness");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };

    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'business_owner_name': business_owner_name,
      'business_phone_number': business_phone_number,
      'business_name': business_name,
      'business_country': business_country,
      'business_city': business_city,
      'merchant_email': merchant_email,
      'merchant_password': merchant_password,
      'business_owner_photo': base64Encode(business_owner_photo),
      'business_photo': base64Encode(business_photo),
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

    final b_addBusiness = jsonEncode(notification_data);
    final payloadSizeInBytes = utf8.encode(b_addBusiness).length;
    //print('Payload size: $payloadSizeInBytes bytes');
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: b_addBusiness,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add buyer
  Future<Map<String, dynamic>> addBuyer(
    String user_name,
    String user_phone_number,
    String user_country,
    String user_city,
    String user_email,
    String user_password,
    ty.Uint8List user_photo,
    String user_uid,
    String authorization,
    String token,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addBuyer");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };

    Map notification_data = {
      'user_name': user_name,
      'user_phone_number': user_phone_number,
      'user_country': user_country,
      'user_city': user_city,
      'user_email': user_email,
      'user_password': user_password,
      'user_uid': user_uid,
      'user_photo': base64Encode(user_photo),
      'authorization': authorization,
      'token': token,
    };

    final userData = jsonEncode(notification_data);
    final payloadSizeInBytes = utf8.encode(convert.jsonEncode(userData)).length;
    //print('Payload size: $payloadSizeInBytes bytes');
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: userData,
    );

    return convert.jsonDecode(responsew.body);
  }

  //send push push notification

  Future<Map<String, dynamic>> notify(
    String recipientToken,
    String type,
    Map<String, dynamic> metadata,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/note");
    Map notification_data = {
      'recipientToken': recipientToken,
      'type': type,
      'metadata': metadata,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };

    final b_addRegisteredBusiness = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: b_addRegisteredBusiness,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add registered Businesses
  Future<Map<String, dynamic>> addRegisteredBusiness(
    String merchant_uid,
    String business_type,
    String business_certificate_number,
    ty.Uint8List business_certificate_image,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addRegisterBusiness");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'merchant_uid': merchant_uid,
      'business_type': business_type,
      'business_certificate_number': business_certificate_number,
      'business_certificate_image': base64Encode(business_certificate_image),
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final b_addRegisteredBusiness = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: b_addRegisteredBusiness,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add unregistered Businesses
  Future<Map<String, dynamic>> addUnRegisteredBusiness(
    String merchant_uid,
    String business_owner_id_type,
    String business_owner_id_number,
    ty.Uint8List business_owner_id_image,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addUnRegisterBusiness");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'merchant_uid': merchant_uid,
      'business_owner_id_type': business_owner_id_type,
      'business_owner_id_number': business_owner_id_number,
      'business_owner_id_image': base64Encode(business_owner_id_image),
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final b_addRegisteredBusiness = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: b_addRegisteredBusiness,
    );

    return convert.jsonDecode(responsew.body);
  }

  //convert buffer to Unit8List
  Uint8List convertBufferToUint8List(dynamic bufferData) {
    if (bufferData is Map && bufferData['type'] == 'Buffer') {
      return Uint8List.fromList(List<int>.from(bufferData['data']));
    } else if (bufferData is List<int>) {
      return Uint8List.fromList(bufferData);
    }
    throw Exception('Invalid buffer format');
  }

  //login api
  Future<Map<String, dynamic>> businessSigin(
    String password,
    String email,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/businessLogin");
    Map notification_data = {'merchant_email': email, 'password': password};
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final BusinessLogin_data = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: BusinessLogin_data,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> buyerSigin(
    String user_email,
    String user_password,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/buyerSigin");
    Map notification_data = {
      'user_email': user_email,
      'user_password': user_password,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final BusinessLogin_data = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: BusinessLogin_data,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add product
  Future<Map<String, dynamic>> addProduct(
    String productName,
    String merchant_uid,
    String productDescription,
    double product_price,
    String SproductCategory,
    String product_code,
    int productQuantity,
    String brand,
    String status,
    DateTime time,
    String authorization,
    String color,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String? gender,
    String videoLink,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addProducts");
    Map notification_data = {
      'productName': productName,
      'merchant_uid': merchant_uid,
      'productDescription': productDescription,
      'product_price': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'productQuantity': productQuantity,
      'brand': brand,
      'status': status,
      'time': time.toIso8601String(),
      'color': color,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      'gender': gender,
      'videoLink': videoLink,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    //final Map data3=convert.jsonDecode(responsew.body);
    // var message=data3['message'];

    return convert.jsonDecode(responsew.body);
  }

  //get products
  Future<Map<String, dynamic>> getBusinessY(
    String business_name,
    String authorization,
    int page,
    int limit,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/getBusinessY/:${business_name}&page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get products
  Future<Map<String, dynamic>> getProduct(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
    List<String> categories,
  ) async {
    final categoriesParam = categories.join(",");
    final auth_token_end_point = Uri.parse(
      "${base_url}/getProduct/:${merchant_uid}?page=${page}&limit=${limit}&categories=${categoriesParam}",
    );
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getProductx() async {
    final auth_token_end_point = Uri.parse("${base_url}/getProductX");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add product image
  Future<Map<String, dynamic>> addProductImage(
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String product_code,
    String merchant_uid_ID,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addProducts_image");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      'product_code': product_code,
      'merchant_uid_ID': merchant_uid_ID,
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //create ads
  Future<Map<String, dynamic>> addAds(
    String advertisementType,
    String product_code,
    double pricePerUnit,
    double commissionPerUnit,
    String itemName,
    String authorization,
    int total_quantity_to_be_sold,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String merchant_uid,
    String business_name,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addAds");
    Map notification_data = {
      "advertisementType": advertisementType,
      "product_code": product_code,
      "pricePerUnit": pricePerUnit,
      "commissionPerUnit": commissionPerUnit,
      "itemName": itemName,
      "total_quantity_to_be_sold": total_quantity_to_be_sold,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      "merchant_uid": merchant_uid,
      "business_name": business_name,
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add auction

  Future<Map<String, dynamic>> addAuction(
    double auctionPrice,
    String item_name,
    String description,
    String auction_code,
    String auctioner_id,
    String color,
    String size,
    String authorization,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    DateTime started_at,
    DateTime ended_at,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addAuction_r");
    Map notification_data = {
      "auctionPrice": auctionPrice,
      "item_name": item_name,
      "description": description,
      "auction_code": auction_code,
      "auctioner_id": auctioner_id,
      "color": color,
      "size": size,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      "started_at": started_at.toIso8601String(),
      "ended_at": ended_at.toIso8601String(),
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add bid
  Future<Map<String, dynamic>> addBid(
    double price,
    String bidder_name,
    String bidder_uid,
    String auction_code,
    ty.Uint8List store_image,
    bool approved,
    DateTime time,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addBid");
    Map notification_data = {
      "price": price,
      "bidder_name": bidder_name,
      "bidder_uid": bidder_uid,
      "auction_code": auction_code,
      "approved": approved,
      "store_image": base64Encode(store_image),
      "time": time.toIso8601String(),
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get bids
  Future<Map<String, dynamic>> getBid(
    String auction_code,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/getBid/:${auction_code}",
    );
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add to cart
  Future<Map<String, dynamic>> addToCart(
    double price,
    String product_code,
    String user_id,
    int quantity,
    String productName,
    String itemColor,
    String itemSize,
    String status,
    String merchant_uid,
    Uint8List produc_front_images,
    Uint8List produc_back_images,
    Uint8List produc_side_images,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/addCartItem");
    Map notification_data = {
      "price": price,
      "product_code": product_code,
      "user_id": user_id,
      "quantity": quantity,
      "productName": productName,
      "itemColor": itemColor,
      "itemSize": itemSize,
      "merchant_uid": merchant_uid,
      "status": status,
      "produc_front_images": base64Encode(produc_front_images),
      "produc_back_images": base64Encode(produc_back_images),
      "produc_side_images": base64Encode(produc_side_images),
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add Store performance

  Future<Map<String, dynamic>> storePeformance(
    String merchantName,
    String merchant_uid,
    int visitor,
    int phone_number,
    int whatsapp,
    int chat,
    DateTime date,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/addStorePerfomance_first_time",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "merchantName": merchantName,
      "merchant_uid": merchant_uid,
      "visitor": visitor,
      "phone_number": phone_number,
      "whatsapp": whatsapp,
      "chat": chat,
      "date": date.toIso8601String(),
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get store performance
  Future<Map<String, dynamic>> getReview(String productId) async {
    final auth_token_end_point = Uri.parse("${base_url}/review/:${productId}");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get store performance
  Future<Map<String, dynamic>> getStorePerformance(
    String merchant_uid,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/getStorePeformance");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    Map notification_data = {"merchant_uid": merchant_uid};
    final _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get store performance
  Future<Map<String, dynamic>> getProductMerhcnatUis(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/getProduct/:${merchant_uid}&page=${page}&limit=${limit}",
    );
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get followers
  Future<Map<String, dynamic>> getFollowers(
    String merchant_uid,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/getFollowers/:${merchant_uid}",
    );
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //search followers on buyer name
  Future<Map<String, dynamic>> getFollowersTxt(
    String buyer_name,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getFollowersTxt/:${buyer_name}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getFollowersTxtBuy(
    String merchant_name,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getFollowersTxtBuy/:${merchant_name}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getFollowersXX(
    String buyer_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getFollowersXX/:${buyer_uid}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get ads
  Future<Map<String, dynamic>> getAds(
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getAds?page=${page}&limit=${limit}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get auctions using auctioner_id
  Future<Map<String, dynamic>> getBAuctions(
    String authorization,
    String merchant_uid,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getAllAuctionByMerchantID/:${merchant_uid}?page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get all auction
  Future<Map<String, dynamic>> getAllAuctions(
    String authorization,
    int page,
    int limit,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/getAllAuction?page=${page}&limit=${limit}",
    );
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getAllReverseAuction(
    String authorization,
    int page,
    int limit,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/getAllReverseAuction?page=${page}&limit=${limit}",
    );
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //update booking
  Future<Map<String, dynamic>> updateBooking(
    String id,
    String agentCode,
    String agent_engaged_name,
    String agent_engaged_phone,
    String status_,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/bookingUpdate");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    Map notification_data = {
      "id": id,
      "agentCode": agentCode,
      "agent_engaged_name": agent_engaged_name,
      "agent_engaged_phone": agent_engaged_phone,
      "status_": status_,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //decide on the booking
  Future<Map<String, dynamic>> decide(
    String id,
    DateTime bookedDate,
    String statusa,
    String comment,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/decideBooking");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    Map notification_data = {
      "id": id,
      "bookedDate": bookedDate,
      "statusa": statusa,
      "comment": comment,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //update auction Status decideBooking
  Future<Map<String, dynamic>> updateAuctionState(
    String auction_code,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/updateAuctionStattus");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    Map notification_data = {auction_code: auction_code};
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //update bid Status
  Future<Map<String, dynamic>> updateBidStattus(
    String auction_code,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/updateBidStattus");
    Map notification_data = {"auction_code": auction_code};
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get products image
  Future<Map<String, dynamic>> getProductImage(
    String product_code,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getProductImage/:${product_code}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body)!;
  }

  //get order id
  Future<Map<String, dynamic>> getOrderStatus(
    String orderID,
    String merchant_uid,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/getOrderStatus");
    Map notification_data = {"orderID": orderID, "merchant_uid": merchant_uid};
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getOrderStatusPending(
    String status,
    String merchant_uid,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/getOrderStatusPending");
    Map notification_data = {"status": status, "merchant_uid": merchant_uid};
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //update order status
  Future<Map<String, dynamic>> updateOrderStatus(
    String orderID,
    String merchant_uid,
    String status,
    String authorization,
    String merchant_order_id,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/updateOrderStatus");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'orderID': orderID,
      'merchant_uid': merchant_uid,
      'status': status,
      'merchant_order_id': merchant_order_id,
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add follower
  Future<Map<String, dynamic>> addFollower(
    String buyer_name,
    String buyer_uid,
    Uint8List buy_photo,
    String buyer_contact,
    String merchant_name,
    String merchant_uid,
    Uint8List merchant_photo,
    String merchant_contact,
    DateTime time,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addFollower");
    Map notification_data = {
      'buyer_name': buyer_name,
      'buyer_uid': buyer_uid,
      'buy_photo': base64Encode(buy_photo),
      'buyer_contact': buyer_contact,
      'merchant_name': merchant_name,
      'merchant_uid': merchant_uid,
      'merchant_photo': base64Encode(merchant_photo),
      'merchant_contact': merchant_contact,
      'time': time.toIso8601String(),
    };
    String _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }
  //add order

  Future<Map<String, dynamic>> addOrder(
    String product_code,
    String orderID,
    String product_name,
    double product_price,
    int product_quantity,
    double product_delivery_fee,
    String product_ordered_category,
    String product_ordered_color,
    String product_ordered_sizes,
    String merchant_uid,
    String status,
    String user_id,
    Uint8List produc_front_images,
    Uint8List produc_back_images,
    Uint8List produc_side_images,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addOrders");
    Map notification_data = {
      'orderID': orderID,
      'product_code': product_code,
      'product_name': product_name,
      'product_price': product_price,
      'product_quantity': product_quantity,
      'product_delivery_fee': product_delivery_fee,
      'product_ordered_category': product_ordered_category,
      'product_ordered_color': product_ordered_color,
      'product_ordered_sizes': product_ordered_sizes,
      'merchant_uid': merchant_uid,
      'status': status,
      'user_id': user_id,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add delivery address

  Future<Map<String, dynamic>> addOrderAddress(
    DateTime date,
    String user_name,
    String address,
    String countryCode,
    String phone,
    String userId,
    String orderID,
    String country,
    String city,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addOrdersAddress");
    Map notification_data = {
      'date': date.toIso8601String(),
      'user_name': user_name,
      'address': address,
      'countryCode': countryCode,
      'phone': phone,
      'userId': userId,
      'orderID': orderID,
      'country': country,
      'city': city,
    };
    String _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get business
  //get buyer
  Future<Map<String, dynamic>> getBusiness(String merchant_uid) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/businessB/:${merchant_uid}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get buyer
  Future<Map<String, dynamic>> getBuyer(
    String buyer_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getBuyer/:${buyer_uid}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get orders base on the business id
  Future<Map<String, dynamic>> getOrder(
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getOrder/:${merchant_uid}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //business search
  Future<Map<String, dynamic>> businessSearch(
    String merchant_uid,
    String authorization,
    String search,
    int Limit,
    int page,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/businessSearch/:${search}?merchantUid=${merchant_uid}&Limit=10&page=1",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body)!;
  }

  Future<Map<String, dynamic>> getOrderX(
    String userId,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getOrderX/:${userId}");
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body)!;
  }

  Future<Map<String, dynamic>> getCart(String user_id) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getCart/:${user_id}");
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body)!;
  }

  Future<Map<String, dynamic>> addOrderStatus(
    String orderID,
    String merchant_uid,
    String status,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addOrderStatus");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'orderID': orderID,
      'merchant_uid': merchant_uid,
      'status': status,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }
  //check for pending service fee

  Future<Map<String, dynamic>> getPendingPayments(
    String authorizationToken,
    String seller_uid,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          "https://aflaosi.com/api/offlineFeePay",
        ), // Matches your router mount path
        headers: {
          "Authorization": "Bearer $authorizationToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "seller_uid":
              seller_uid, // Sent in the body as expected by your endpoint
        }),
      );

      if (response.statusCode == 200) {
        return convert.jsonDecode(response.body);
      } else {
        return {"message": "Server Error", "data": []};
      }
    } catch (e) {
      return {"message": "Connection Error", "data": []};
    }
  }

  //add a subscriber
  Future<Map<String, dynamic>> addSubscriber(
    String merchantId,
    String email,
    String agent_uid,
    double amount,
    String authorization,
    String booking_id,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/subscription/initialize",
    );
    Map notification_data = {
      'merchantId': merchantId,
      'email': email,
      'agent_uid': agent_uid,
      'amount': amount,
      'booking_id': booking_id,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //verify subscription
  Future<Map<String, dynamic>> verifySubscription(
    String reference,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/bookings/verify?reference=$reference",
    );
    Map notification_data = {'reference': reference};
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get bookings
  Future<Map<String, dynamic>> getAllBooking(
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getAllBooking?page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get booking by merchants uid getBookingByMerchantUid getBookingByMerchantUid_TWO
  Future<Map<String, dynamic>> getBookingByMerchantUid_TWO(
    String merchant_uid,
    String authorization,
    int limit,
    int page,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    Map notification_data = {'merchant_uid': merchant_uid};
    final _addProduct = jsonEncode(notification_data);

    final auth_token_end_point = Uri.parse(
      "${base_url}/getBookingByMerchantUid_TWO?limit=${limit}&page=${page}",
    );
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getBookingByMerchantUid(
    String merchant_uid,
    String authorization,
    int limit,
    int page,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    Map notification_data = {'merchant_uid': merchant_uid};
    final _addProduct = jsonEncode(notification_data);

    final auth_token_end_point = Uri.parse(
      "${base_url}/getBookingByMerchantUid?limit=${limit}&page=${page}",
    );
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get order statistic using busines id
  Future<Map<String, dynamic>> getOrderStats(
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getOrderStat/:${merchant_uid}",
    );

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get delivery details base on the the order id
  Future<Map<String, dynamic>> getOrderDeliveryAddress(
    String orerID,
    String authorization,
  ) async {
    Map notification_data = {"orerID": orerID};
    String _addProduct = jsonEncode(notification_data);

    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getOrderDelivery");

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    //print("token ${data3}");
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getOrderDeliveryUserrr(
    String userId,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getOrderDeliveryUser/:${userId}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add food
  Future<Map<String, dynamic>> addFood(
    String productName,
    String merchant_uid,
    String productDescription,
    double product_price,
    String SproductCategory,
    String product_code,
    DateTime time,
    String authorization,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String videoLink,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addFood");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'productName': productName,
      'merchant_uid': merchant_uid,
      'productDescription': productDescription,
      'product_price': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'time': time.toIso8601String(),
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      'videoLink': videoLink,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getProductAds(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getProductAds/:${merchant_uid}?page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get food
  Future<Map<String, dynamic>> getFood(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getFood/:${merchant_uid}?page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get food
  Future<Map<String, dynamic>> getFoodX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getFoodX&page=${page}&limit=${limit}",
    );

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add food image
  Future<Map<String, dynamic>> updateCartQuantity(
    String user_id,
    String product_code,
    int quantity,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/updateCartItemQuantity",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'user_id': user_id,
      'product_code': product_code,
      'quantity': quantity,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add delete cart
  Future<Map<String, dynamic>> deleteCartItem(
    String user_id,
    String product_code,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteCartItem");
    Map notification_data = {'user_id': user_id, 'product_code': product_code};
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add to inbox
  Future<String> addToInbox(
    String peerId,
    String peerName,
    String message_a,
    DateTime time,
    String status,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addToInbox");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "peerId": peerId,
      "peerName": peerName,
      "message": message_a,
      "time": time.toIso8601String(),
      "status": status,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //get inbox
  Future<Map<String, dynamic>> getInbox(
    String peerId,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getInbox");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {"peerId": peerId};
    final _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> updateInbox(
    String peerId,
    String id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/updateInbox");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {"peerId": peerId, "id": id};
    final _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  // delete ads
  Future<Map<String, dynamic>> deleteAds(
    int id,
    String product_code,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteAds");
    Map notification_data = {'id': id, 'product_code': product_code};
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    // print("${responsew.body}");
    return convert.jsonDecode(responsew.body);
  }

  //add vehicle
  Future<Map<String, dynamic>> addVehicle(
    String merchant_uid,
    String productDescription,
    double product_price,
    String SproductCategory,
    String product_code,
    int productQuantity,
    String brand,
    String model,
    String selectedCat,
    int year_manufactured,
    String color,
    String Transmition,
    String selectedfuel,
    String selectedDriveTrain,
    int Seat,
    int Cylinders,
    double Engine_size,
    double Horsepower,
    String Condition,
    DateTime time,
    String authorization,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String videoLink,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addVehicle");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'merchant_uid': merchant_uid,
      'productDescription': productDescription,
      'product_price': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'productQuantity': productQuantity,
      'time': time.toIso8601String(),
      'model': model,
      'brand': brand,
      'selectedCat': selectedCat,
      'year_manufactured': year_manufactured,
      'color': color,
      'Transmition': Transmition,
      'selectedfuel': selectedfuel,
      'selectedDriveTrain': selectedDriveTrain,
      'Seat': Seat,
      'Cylinders': Cylinders,
      'Engine_size': Engine_size,
      'Horsepower': Horsepower,
      'Condition': Condition,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      'videoLink': videoLink,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //get vehicles
  Future<Map<String, dynamic>> getVehicle(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getVehicle/:${merchant_uid}?page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getVehicleX() async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getVehicleX");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //update business eraning
  Future<Map<String, dynamic>> businessUpdate(
    String merchant_uid,
    double balance,
    double assets,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/businessUpdate");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    Map notification_data = {
      'merchant_uid': merchant_uid,
      'balance': balance,
      'assets': assets,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> businessTransaction(
    String merchant_uid,
    String merchantName,
    String merchantEmail,
    String accountNumber,
    String country,
    String phone,
    double amount,
    String transaction_type,
    String authorization,
    String recipient_Id,
    String status,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addTransaction");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    Map notification_data = {
      'merchant_uid': merchant_uid,
      'merchantName': merchantName,
      'merchantEmail': merchantEmail,
      'accountNumber': accountNumber,
      'country': country,
      'phone': phone,
      'amount': amount,
      'transaction_type': transaction_type,
      'recipient_Id': recipient_Id,
      'status': status,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getBusinessTransaction(
    String recipient_Id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getTransactions");
    Map notification_data = {'recipient_Id': recipient_Id};
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add phones
  Future<Map<String, dynamic>> addPhones(
    String merchant_uid_ID,
    String productDescription,
    double product_price,
    String SproductCategory,
    String product_code,
    int productQuantity,
    String brand,
    String model,
    DateTime time,
    String selectedCat,
    String color,
    String Screen_size,
    String RAM,
    String internal_Storage,
    String os,
    String Resolution,
    String SIM,
    String card_Slot,
    String selfie_camera,
    String main_camera,
    String Battery,
    String Features,
    String Condition,
    String authorization,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String videoLink,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addPhones");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    Map notification_data = {
      'merchant_uid_ID': merchant_uid_ID,
      'productDescription': productDescription,
      'product_price': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'productQuantity': productQuantity,
      'time': time.toIso8601String(),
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
      'status': Condition,
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      'videoLink': videoLink,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get phone
  Future<Map<String, dynamic>> getPhone(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getPhone/:${merchant_uid}?page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    //print("token ${data3}");
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getPhoneX() async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getPhoneX");

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  //add land
  Future<Map<String, dynamic>> addLand(
    String land_size,
    String land_location,
    String merchant_uid,
    String landDescription,
    double landPrice,
    String SproductCategory,
    String product_code,
    DateTime time,
    String authorization,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String videoLink,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addLand");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'land_size': land_size,
      'land_location': land_location,
      'merchant_uid': merchant_uid,
      'landDescription': landDescription,
      'landPrice': landPrice,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'time': time.toIso8601String(),
      'produc_front_images': produc_front_images,
      'produc_back_images': produc_back_images,
      'produc_side_images': produc_side_images,
      'videoLink': videoLink,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //get land
  Future<Map<String, dynamic>> getLand(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getLand/:${merchant_uid}?page=${page}&limit=${limit}",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getLandX() async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getLandX");

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add room
  Future<Map<String, dynamic>> addRoom(
    String roomLocation,
    String merchant_uid,
    String productDescription,
    double product_price,
    String SproductCategory,
    String product_code,
    String roomType,
    DateTime time,
    String authorization,
    ty.Uint8List produc_front_images,
    ty.Uint8List produc_back_images,
    ty.Uint8List produc_side_images,
    String videoLink,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/addRoom");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      'room_location': roomLocation,
      'merchant_uid': merchant_uid,
      'roomDescription': productDescription,
      'roomType': roomType,
      'roomPrice': product_price,
      'SproductCategory': SproductCategory,
      'product_code': product_code,
      'time': time.toIso8601String(),
      'produc_front_images': base64Encode(produc_front_images),
      'produc_back_images': base64Encode(produc_back_images),
      'produc_side_images': base64Encode(produc_side_images),
      'videoLink': videoLink,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get room
  Future<Map<String, dynamic>> getRoom(
    String merchant_uid,
    String authorization,
    int page,
    int limit,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getRoom/:${merchant_uid}?page=${page}&limit=${limit}",
    );

    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getBusinessX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getBusinessX&page=${page}&limit=${limit}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );
    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> getRoomX(int page, int limit) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/getRoomX&page=${page}&limit=${limit}",
    );
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  //add initial product into the product performance table

  Future<Map<String, dynamic>> updateProductPerformance(
    String product_code,
    int visitor,
    int ordered,
    int whatsapp,
    int chat,
    int id,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/updateProductPerformance",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "visitor": visitor,
      "ordered": ordered,
      "whatsapp": whatsapp,
      "chat": chat,
      "id": id,
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> updateStorePerformance(
    int id,
    int visitor,
    int phone_number,
    int whatsapp,
    int chat,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/updateStorePerformance",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "id": id,
      "visitor": visitor,
      "phone_number": phone_number,
      "whatsapp": whatsapp,
      "whatsapp": whatsapp,
      "chat": chat,
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> addProductPerfomance_first_time(
    String merchant_uid,
    String product_code,
    String merchantName,
    int visitor,
    int ordered,
    int whatsapp,
    int chat,
    DateTime date,
    String authorization,
    String product_name,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/addProductPerfomance_first_time",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "merchant_uid": merchant_uid,
      "product_code": product_code,
      "merchantName": merchantName,
      "product_name": product_name,
      "visitor": visitor,
      "ordered": ordered,
      "whatsapp": whatsapp,
      "chat": chat,
      "date": date.toIso8601String(),
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> addStorePerfomance_first_time(
    String merchant_uid,
    String merchantName,
    int visitor,
    int phone_number,
    int whatsapp,
    int chat,
    DateTime date,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/addStorePerfomance_first_time",
    );
    Map notification_data = {
      "merchant_uid": merchant_uid,
      "merchantName": merchantName,
      "visitor": visitor,
      "phone_number": phone_number,
      "whatsapp": whatsapp,
      "chat": chat,
      "date": date.toIso8601String(),
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    //print("token ${data3}");

    return convert.jsonDecode(responsew.body);
  }

  //merchant account edit endpoint

  Future<Map<String, dynamic>> Update_Business_owner(
    String merchant_uid,
    String merchantName,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/Update_Business_owner");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "merchant_uid": merchant_uid,
      "business_owner_name": merchantName,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> Update_user_name(
    String user_uid,
    String user_name,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/Update_user_name");
    Map notification_data = {"user_uid": user_uid, "user_name": user_name};
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> Update_user_phone(
    String user_uid,
    String user_phone_number,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/Update_user_phone");
    Map notification_data = {
      "user_uid": user_uid,
      "user_name": user_phone_number,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //update business phone
  Future<Map<String, dynamic>> Update_Business_phone(
    String merchant_uid,
    String business_phone_number,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/Update_Business_phone");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "merchant_uid": merchant_uid,
      "business_phone_number": business_phone_number,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //update business password
  Future<Map<String, dynamic>> Update_Business_password(
    String merchant_email,
    String merchant_uid,
    String oldpassword,
    String newPassword,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse(
      "${base_url}/changeBusinessPassword",
    );
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "merchant_email": merchant_email,
      "merchant_uid": merchant_uid,
      "oldpassword": oldpassword,
      "newPassword": newPassword,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //delete

  Future<Map<String, dynamic>> deleteBusiness(
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteBusiness");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {"merchant_uid": merchant_uid};
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  Future<Map<String, dynamic>> deleteBuyer(
    String user_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteBuyer");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {"user_uid": user_uid};
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //product management endpoint
  //edit food price
  Future<String> Update_food_price(
    String product_code,
    String merchant_uid,
    double newPrice,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/editFoodPrice");
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "product_price": newPrice,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //edit land price
  Future<String> Update_land_price(
    String product_code,
    String merchant_uid,
    double newPrice,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editLandPrice");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "product_price": newPrice,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //edit phone price
  Future<String> Update_phone_price(
    String product_code,
    String merchant_uid,
    double newPrice,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editPhonePrice");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "product_price": newPrice,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //edit phone price
  Future<String> Update_room_price(
    String product_code,
    String merchant_uid,
    double newPrice,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editRoomPrice");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "product_price": newPrice,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //edit vehicle price
  Future<String> Update_vehicle_price(
    String product_code,
    String merchant_uid,
    double newPrice,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editVehiclePrice");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "product_price": newPrice,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //edit product price
  Future<String> Update_product_price(
    String product_code,
    String merchant_uid,
    double newPrice,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editProductPrice");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "product_price": newPrice,
    };
    String _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //edit phone quantity
  Future<String> Update_PhoneQuantity(
    String product_code,
    String merchant_uid,
    int productQuantity,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editPhoneQuantity");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "productQuantity": productQuantity,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //edit vehicle quantity
  Future<String> editVehicleQuantity(
    String product_code,
    String merchant_uid,
    int productQuantity,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editVehicleQuantity");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "productQuantity": productQuantity,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //edit product quantity
  Future<String> editProductQuantity(
    String product_code,
    String merchant_uid,
    int productQuantity,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/editProductQuantity");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
      "productQuantity": productQuantity,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }
  //DELETE PRODUCT ENDPOINTS

  //delete food
  Future<String> deleteFood(
    String product_code,
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteFood");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //delete land
  Future<String> deleteLand(
    String product_code,
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteLand");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //delete phone
  Future<String> deletePhone(
    String product_code,
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deletePhone");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //delete product
  Future<String> deleteProduct(
    String product_code,
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteProduct");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //delete room
  Future<String> deleteRoom(
    String product_code,
    String merchant_uid,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse("${base_url}/deleteRoom");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
    };
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //delete vehicle
  Future<String> deleteVehicle(
    String product_code,
    String merchant_uid,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/deleteVehicle");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      "product_code": product_code,
      "merchant_uid": merchant_uid,
    };
    String _addProduct = convert.json.encode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");
    var message = data3['message'];

    return message;
  }

  //chatting endpoints
  //send message
  Future<Map<String, dynamic>> sendMessage(
    String sender,
    String receiver,
    String messagew,
    String name,
    ty.Uint8List image,
    DateTime timestamp,
    String authorization,
    String who,
    int type,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/sendMessage");
    Map notification_data = {
      "sender": sender,
      "messagew": messagew,
      "name": name,
      "image": base64Encode(image),
      "receiver": receiver,
      "who": who,
      "type": type,
      "timestamp": timestamp.toIso8601String(),
    };
    final _addProduct = jsonEncode(notification_data);
    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    return convert.jsonDecode(responsew.body);
  }

  //get messages
  Future<Map<String, dynamic>> getMessages(
    String sender,
    String receiver,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/getMessage");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {"sender": sender, "receiver": receiver};
    final _addProduct = jsonEncode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );

    return convert.jsonDecode(responsew.body);
  }

  //send notification
  Future<String> getNotification(
    String title,
    String body,
    String tokens,
    DateTime datae,
    String authorization,
  ) async {
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    final auth_token_end_point = Uri.parse("${base_url}/send-notification");
    //Map<String,String>notification_headers={'Authorization':'Bearer pk_prod_RR47K40C9E4JXQK3BBNV3QFVVND5'};
    Map notification_data = {
      title: title,
      body: body,
      tokens: tokens,
      datae: datae.toIso8601String(),
    };
    final _addProduct = convert.json.encode(notification_data);

    http.Response responsew = await http.post(
      auth_token_end_point,
      headers: headers_,
      body: _addProduct,
    );
    final Map data3 = convert.jsonDecode(responsew.body);
    //print("token ${data3}");

    return data3['message'];
  }

  //get product performance
  Future<Map<String, dynamic>> getProductPerformance(
    String product_code,
    String authorization,
  ) async {
    final auth_token_end_point = Uri.parse(
      "${base_url}/getProductPerformance/:${product_code}",
    );
    Map<String, String> headers_ = {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      'authorization': 'Bearer ${authorization}',
    };
    http.Response responsew = await http.get(
      auth_token_end_point,
      headers: headers_,
    );

    return convert.jsonDecode(responsew.body);
  }

  /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
}
