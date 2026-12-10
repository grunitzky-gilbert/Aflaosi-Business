class AnalyticsEvent {
  final String eventName;
  final String itemId;
  final String itemName;
  final String itemCategory;
  final String itemBrand;
  final String itemVariant;
  final double price;
  final int quantity;
  final String currency;

  AnalyticsEvent( {
    required this.eventName,
    required this.itemId,
    required this.itemBrand,
    required this.price,
    required this.quantity,
    required this.itemName,
    required this.itemCategory,
    required this.itemVariant,
    required this.currency,
  });

  factory AnalyticsEvent.fromJson(Map<String, dynamic> json) {
    return AnalyticsEvent(
      eventName: json['eventName'],
      itemId: json['itemId'],
      itemBrand: json['itemBrand'],
      price: json['price'],
      quantity: json['quantity'],
      itemName: json['itemName'],
      itemCategory: json['itemCategory'],
      itemVariant: json['itemVariant'],
      currency: json['currency'],
    );
  }
}
