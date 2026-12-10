


class Bid {
  final double price;
  final String bidder_name;
  final String bidder_uid;
  final String auction_code;
  final dynamic store_image;
  final bool approved;
  final DateTime time;


  Bid( {required this.bidder_name, required this.bidder_uid, required this.store_image,required this.price , required this.auction_code,required this.approved,required this.time,});

  factory Bid.fromMap(Map<String, dynamic> map) {
    return Bid(
        bidder_name: map['bidder_name'],
        bidder_uid: map['bidder_uid'],
        store_image: map['store_image'],
        auction_code: map['auction_code'],
        approved: map['approved'],
        time: DateTime.parse(map['time']),
        price: map['price']
    );
  }
}
