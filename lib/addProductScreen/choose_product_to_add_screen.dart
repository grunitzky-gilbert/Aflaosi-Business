import "package:business/addProductScreen/phone_and_tablet.dart";
import "package:flutter/material.dart";
import "package:get/get.dart";

import "package:business/models/user_merchart.dart";
import "package:business/addProductScreen/add_Art_Handmade_to_stock.dart";
import "package:business/addProductScreen/add_Sports_Outdoors_to_stock.dart";
import "package:business/addProductScreen/add_car_to_stock.dart";
import "package:business/addProductScreen/add_electronic_to_stock.dart";
import "package:business/addProductScreen/add_food_to_stock.dart";
import "package:business/addProductScreen/add_land_to_stock.dart";
import "package:business/addProductScreen/add_musical_instrument_to_stock.dart";
import "package:business/addProductScreen/add_room_to_stock.dart";
import "package:business/addProductScreen/add_to_stock_screen.dart";
import "package:business/addProductScreen/bueaty_health.dart";
import "package:business/addProductScreen/home_and_garden.dart";

class add_cattegory_screen extends StatefulWidget {
  final merchant_model vendor;

  const add_cattegory_screen({super.key, required this.vendor});

  @override
  State<add_cattegory_screen> createState() =>
      _AddCategoryScreenState(vendor: vendor);
}

class _AddCategoryScreenState extends State<add_cattegory_screen> {
  final merchant_model vendor;

  _AddCategoryScreenState({required this.vendor});

  String? _selectedCategory;

  final List<Map<String, dynamic>> categories = const [
    {"name": "Fashion", "icon": Icons.shopping_bag},
    {"name": "Phone", "icon": Icons.phone_android},
    {"name": "Food & Beverages", "icon": Icons.fastfood},
    {"name": "Electronics", "icon": Icons.devices},
    {"name": "Sport & Outdoor", "icon": Icons.sports_soccer},
    {"name": "Rooms", "icon": Icons.meeting_room},
    {"name": "Vehicle", "icon": Icons.directions_car},
    {"name": "Real Estate", "icon": Icons.house},
    {"name": "Home & Garden", "icon": Icons.chair},
    {"name": "Beauty & Health", "icon": Icons.health_and_safety},
    {"name": "Musical Instrument", "icon": Icons.music_note},
    {"name": "Arts", "icon": Icons.palette},
  ];

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "CHOOSE ITEM CATEGORY",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
     
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: size.width > 600 ? 4 : 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final category = categories[index];
            final bool isSelected = _selectedCategory == category["name"];

            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                setState(() {
                  _selectedCategory = category["name"];
                });

                switch (category["name"]) {
                  case "Fashion":
                    Get.to(() => addtoStock(vendor: vendor));
                    break;
                  case "Phone":
                    Get.to(() => phone_and_tablet(vendor: vendor));
                    break;
                  case "Food & Beverages":
                    Get.to(() => addFoodtoStock(vendor: vendor));
                    break;
                  case "Electronics":
                    Get.to(
                      () => addElectronic_Products_toStock(vendor: vendor),
                    );
                    break;
                  case "Sport & Outdoor":
                    Get.to(() => add_sport_outdoor_toStock(vendor: vendor));
                    break;
                  case "Rooms":
                    Get.to(() => addRoomtoStock(vendor: vendor));
                    break;
                  case "Vehicle":
                    Get.to(() => addcartoStock(vendor: vendor));
                    break;
                  case "Real Estate":
                    Get.to(() => addLandtoStock(vendor: vendor));
                    break;
                  case "Home & Garden":
                    Get.to(() => addhome_and_garden_toStock(vendor: vendor));
                    break;
                  case "Beauty & Health":
                    Get.to(() => addBeautyAndHealthtoStock(vendor: vendor));
                    break;
                  case "Musical Instrument":
                    Get.to(
                      () => add_musical_instrument_toStock(vendor: vendor),
                    );
                    break;
                  case "Arts":
                    Get.to(() => add_Art_Handmade_toStock(vendor: vendor));
                    break;
                }
              },
              child: AnimatedScale(
                duration: const Duration(milliseconds: 180),
                scale: isSelected ? 0.97 : 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.deepPurple : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? Colors.deepPurple.withOpacity(0.35)
                            : Colors.black12,
                        blurRadius: isSelected ? 14 : 8,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category["icon"],
                        size: 44,
                        color: isSelected ? Colors.white : Colors.deepPurple,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        category["name"],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
