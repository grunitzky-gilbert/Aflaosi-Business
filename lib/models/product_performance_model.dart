class product_performance_model {
  final String merchantName;
  final String merchant_uid;
  final String product_code;
  final int visitor;
  final int ordered;
  final int whatsapp;
  final int chat;
  final DateTime date;
  final int id;

  product_performance_model({required this.id,required this.product_code,required this.merchantName, required this.merchant_uid,required this.visitor,required this.ordered,required this.chat,required this.whatsapp,required this.date});

  factory product_performance_model.fromMap(Map<String, dynamic> map) {
    return product_performance_model(
      merchantName: map['merchantName'],
      merchant_uid: map['merchant_uid'],
      product_code: map['product_code'],
      visitor: map['visitor'],
      ordered: map['ordered'],
      whatsapp: map['whatsapp'],
      chat: map['chat'],
      id: map['id'],
      date: DateTime.parse(map['date']),
    );
  }
}
