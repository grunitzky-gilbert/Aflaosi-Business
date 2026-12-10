class shop_performance_model {
  final String merchantName;
  final String merchant_uid;
  final int visitor;
  final int phone_number;
  final int whatsapp;
  final int chat;
  final DateTime date;

  shop_performance_model({required this.merchantName, required this.merchant_uid,required this.visitor,required this.phone_number,required this.chat,required this.whatsapp,required this.date});

  factory shop_performance_model.fromMap(Map<String, dynamic> map) {
    return shop_performance_model(
      merchantName: map['merchantName'],
      merchant_uid: map['merchant_uid'],
      visitor: map['visitor'],
      phone_number: map['phone_number'],
      whatsapp: map['whatsapp'],
      chat: map['chat'],
      date: map['date'],
    );
  }
}