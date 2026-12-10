import 'package:flutter/material.dart';
import 'package:business/Widgets/ProductAvailabilityTag.dart';

class ProductInfo extends StatelessWidget {
  const ProductInfo({
    super.key,
    required this.title,
    required this.auctionPrice,
    required this.description,
    required this.size,
    required this.rating,
    required this.quantity,
    required this.numOfReviews,
    required this.isAvailable,
    required this.color,
  });

  final String title, description, color, size;
  final double rating, auctionPrice;
  final int numOfReviews, quantity;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ProductAvailabilityTag(
                    isAvailable: quantity < 1 ? false : true,
                  ),
                  const SizedBox(width: 12 / 4),
                  quantity != 0
                      ? Text(
                          " ${quantity}".toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                          ),
                        )
                      : SizedBox.shrink(),
                ],
              ),
              const Spacer(),
              Icon(Icons.star, size: 20, color: Colors.amber),
              const SizedBox(width: 12 / 4),
              Text("$rating ", style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
          const SizedBox(height: 12 / 2),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "${title.trim()}",
              maxLines: 2,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "GHS${auctionPrice}",
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 12),
          color != ""
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.color_lens, size: 20, color: Colors.deepPurple),
                    Text(
                      color.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                )
              : SizedBox.shrink(),
          const SizedBox(height: 12),
          size != ""
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.photo_size_select_large_outlined,
                      size: 20,
                      color: Colors.deepPurple,
                    ),
                    Text(
                      size.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                )
              : SizedBox.shrink(),

          SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "DESCRIPTION",
              style: TextStyle(
                fontSize: 18,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 12 / 2),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              description,
              style: const TextStyle(fontSize: 14, color: Colors.black),
            ),
          ),
          const SizedBox(height: 12 / 2),
        ],
      ),
    );
  }
}
