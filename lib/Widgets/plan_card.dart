import 'package:flutter/material.dart';

class PlanCard extends StatelessWidget {
  final String name;
  final double price;
  final List<String> features;
  final bool isSelected;
  final VoidCallback onSelect;

  const PlanCard({
    required this.name,
    required this.price,
    required this.features,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
          width: 2,
        ),
      ),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$name Plan",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              price == 0 ? "Free" :  "${name}" == "Basic"?  "GHS ${price.toStringAsFixed(2)} / 2 months":"GHS ${price.toStringAsFixed(2)} / 3 months",
              style: const TextStyle(fontSize: 16, color: Colors.green),
            ),
               
            const SizedBox(height: 8),
            ...features.map((f) => Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 18),
                    const SizedBox(width: 6),
                    Text(f),
                  ],
                )),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onSelect,
              child: Text(isSelected ? "Selected" : "Select Plan"),
            ),
          ],
        ),
      ),
    );
  }
}
