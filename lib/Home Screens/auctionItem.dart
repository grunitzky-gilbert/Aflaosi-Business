import 'dart:typed_data';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/constants/categories.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';

class AuctionItem extends StatefulWidget {
  final merchant_model vendor;
  final List<Map<String, dynamic>> product_stream;

  const AuctionItem({
    super.key,
    required this.product_stream,
    required this.vendor,
  });

  @override
  State<AuctionItem> createState() =>
      _AuctionItemState(product_stream: product_stream, vendor: vendor);
}

class _AuctionItemState extends State<AuctionItem> {
  final merchant_model vendor;
  final List<Map<String, dynamic>> product_stream;

  _AuctionItemState({required this.product_stream, required this.vendor});

  Map<String, dynamic>? selectedItem;
  String description = "";
  String auction_code = "";
  String? color = "";
  String? size = "";
  double price = 0.0;

  Uint8List? produc_front_images;
  Uint8List? produc_back_images;
  Uint8List? produc_side_images;

  String? xxName;
  bool loading = false;
  int _currentImageIndex = 0; // For carousel indicator

  final call_api callCenter = call_api();
  DateTime? _startDate;
  DateTime? _endDate;

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  Future<void> _pickStartDate() async {
    DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _startDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _pickEndDate() async {
    DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? (_startDate ?? now),
      firstDate: _startDate ?? now,
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _endDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Size sizex = MediaQuery.of(context).size;

    List<Uint8List?> imageList = [
      produc_front_images,
      produc_back_images,
      produc_side_images,
    ];

    return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "AUCTION ITEM",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
     
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? sizex.width * 0.1 : 16,
          vertical: 20,
        ),
        child: Container(
          width: sizex.width > 1200 ? sizex.width * 0.8 : sizex.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Dropdown
              const Text(
                "Select Product to Auction",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: DropdownButton<Map<String, dynamic>>(
                    value: selectedItem,
                    isExpanded: true,
                    underline: const SizedBox(),
                    hint: const Text("Select product"),
                    items: product_stream
                        .map<DropdownMenuItem<Map<String, dynamic>>>((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(
                              "${item['productName'] ?? (item['brand'] != null ? '${item['model']} ${item['brand']}' : '${item['_land_size']} at ${item['_land_location']}')}",
                              style: const TextStyle(fontSize: 14),
                            ),
                          );
                        })
                        .toList(),
                    onChanged: (Map<String, dynamic>? newValue) {
                      if (newValue == null) return;
                      setState(() {
                        selectedItem = newValue;
                        price =
                            newValue['product_price'] ??
                            newValue['landPrice'] ??
                            0.0;
                        xxName =
                            newValue['productName'] ??
                            (newValue['brand'] != null
                                ? "${newValue['model']} ${newValue['brand']}"
                                : "${newValue['_land_size']} at ${newValue['_land_location']}");
                        description = newValue['productDescription'] ?? "";
                        auction_code = newValue['product_code'] ?? "";
                        color = newValue['color'] ?? "NOT SET";
                        size =
                            newValue['Engine_size'] ??
                            newValue['land_size'] ??
                            newValue['roomType'] ??
                            newValue['internal_Storage'] ??
                            newValue['size'] ??
                            "NOT SET";

                        produc_front_images = callCenter
                            .convertBufferToUint8List(
                              newValue['produc_front_images'],
                            );
                        produc_back_images = callCenter
                            .convertBufferToUint8List(
                              newValue['produc_back_images'],
                            );
                        produc_side_images = callCenter
                            .convertBufferToUint8List(
                              newValue['produc_side_images'],
                            );

                        _currentImageIndex = 0; // Reset carousel index
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Selected Product Info
              if (selectedItem != null)
                Column(
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Selected Product:",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "$xxName - GHS${price.toStringAsFixed(2)}",
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Description: $description",
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Image Carousel
                    SizedBox(
                      height: 250,
                      child: PageView.builder(
                        itemCount: imageList.length,
                        onPageChanged: (index) {
                          setState(() => _currentImageIndex = index);
                        },
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.grey.shade200,
                            ),
                            child: imageList[index] != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(
                                      imageList[index]!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      index == 0
                                          ? "No Front Image"
                                          : index == 1
                                          ? "No Back Image"
                                          : "No Side Image",
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Carousel indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(imageList.length, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentImageIndex == index ? 16 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentImageIndex == index
                                ? Colors.deepPurple
                                : Colors.grey,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ],
                ),

              const SizedBox(height: 20),

              ListTile(
                leading: Icon(Icons.calendar_today),
                title: Text(
                  _startDate != null
                      ? 'Start: ${_dateFormat.format(_startDate!)}'
                      : 'Select Start Date',
                ),
                onTap: _pickStartDate,
              ),
              ListTile(
                leading: Icon(Icons.calendar_today),
                title: Text(
                  _endDate != null
                      ? 'End: ${_dateFormat.format(_endDate!)}'
                      : 'Select End Date',
                ),
                onTap: _pickEndDate,
              ),
              const SizedBox(height: 20),

              // Submit Button
              Center(
                child: SizedBox(
                  width: 220,
                  child: CartButtonAnn(
                    title: 'SUBMIT',
                    press: () async {
                      if (selectedItem == null ||
                          price <= 0 ||
                          xxName == null ||
                          description.isEmpty ||
                          produc_front_images == null ||
                          produc_back_images == null ||
                          produc_side_images == null ||
                          _startDate == null && _endDate == null ||
                          !_endDate!.isAfter(_startDate!)) {
                        customSnackBar(
                          "Error!",
                          "All fields and images must be set,select both start and end dates! and end date must be after start date!",
                          Palette.error,
                        );
                        return;
                      }

                      // Show loader
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext context) {
                          return LoadingView();
                        } ,
                      );

                      try {
                        final response = await callCenter.addAuction(
                          price,
                          xxName!,
                          description,
                          auction_code,
                          vendor.merchant_uid,
                          color!,
                          size!,
                          vendor.authorization,
                          produc_front_images!,
                          produc_back_images!,
                          produc_side_images!,
                          _startDate!,
                          _endDate!,
                        );


                        if (response['message'] ==
                            'Auction Item added successful') {
                          Get.back();

                          customSnackBar(
                            "Item",
                            "Auction added successfully",
                            Palette.success,
                          );
                                   if (Navigator.canPop(context)) Navigator.of(context).pop();

                        } else {
                          customSnackBar(
                            "Error!",
                            response['message'],
                            Palette.error,
                          );
                                   if (Navigator.canPop(context)) Navigator.of(context).pop();

                        }
                      } catch (e) {
                        customSnackBar(
                          "Error!",
                          "Failed to add auction: $e",
                          Palette.error,
                        );
                                 if (Navigator.canPop(context)) Navigator.of(context).pop();

                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
