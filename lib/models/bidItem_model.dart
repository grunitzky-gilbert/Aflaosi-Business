
class Item {
  final double  auctionPrice;
  final String product_name;
  final String description;
  final String auction_code;
  final String auctioner_id;
  final String color;
  final String size;
  final int active;
  final DateTime time;
  final dynamic produc_front_images;
  final dynamic produc_back_images;
  final dynamic produc_side_images;




  Item({
    required this.auctionPrice,
    required this.product_name,
    required this.description,
    required this.auction_code,
    required this.auctioner_id,
    required this.color,
    required this.size,
    required this.active,
    required this.time,
    required this.produc_front_images,
    required this.produc_back_images,
    required this.produc_side_images,

  });

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      auctionPrice: map['auctionPrice'],
      product_name: map['product_name'],
      description: map['description'],
      auction_code: map['auction_code'],
      auctioner_id: map['auctioner_id'],
      color: map['color'],
      size: map['size'],
      active: int.parse(map['active']),
      time: DateTime(map['time']),
      produc_front_images: map['produc_front_images'],
      produc_back_images: map['produc_back_images'],
      produc_side_images: map['produc_side_images'],
    );
  }
}