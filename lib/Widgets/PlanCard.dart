import 'package:flutter/material.dart';

class PlanCard_s extends StatelessWidget {
  final String name;
  final double price;
  final List<String> features;
  final bool isPopular;

  const PlanCard_s({
    Key? key,
    required this.name,
    required this.price,
    required this.features,
    this.isPopular = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isPro = name.toLowerCase() == 'pro';

    return Card(
      elevation: isPopular ? 6 : 2,
      shadowColor: isPopular ? Colors.deepPurple : Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Plan title and tag ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isPro ? Colors.deepPurple : Colors.black,
                    ),
                  ),
                  if (isPopular)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'POPULAR',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),

              // --- Price ---
              Text(
               isPro? 'GHS${price.toStringAsFixed(0)} / 3 months' :'GHS${price.toStringAsFixed(0)} / 2 months',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isPro ? Colors.deepPurple : Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              // --- Features list ---
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: features.map((feature) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle,
                            color: Colors.green, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            feature,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
