import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/addProductScreen/choose_product_to_add_screen.dart';
import 'package:business/dashboard/home.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert' as convert;
import 'package:http/http.dart' as http;

import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/utils/video_url_helper.dart';
import 'package:business/Widgets/video_preview_widget.dart';

class addcartoStock extends StatefulWidget {
  final merchant_model vendor;
  const addcartoStock({super.key, required this.vendor});

  @override
  State<addcartoStock> createState() =>
      _addcartoStockState(vendor: this.vendor);
}

class _addcartoStockState extends State<addcartoStock> {
  final merchant_model vendor;
  _addcartoStockState({required this.vendor});

  final _formKey = GlobalKey<FormState>();

  // Wizard step
  int _currentStep = 0;

  // Vehicle info
  String? _car_model;
  XFile? imageFront;
  Uint8List? _imageFront;
  XFile? imageBack;
  Uint8List? _imageBack;
  XFile? imageSide;
  Uint8List? _imageSide;
  final ImagePicker _picker = ImagePicker();
  TextEditingController _productName = TextEditingController();
  TextEditingController _brand = TextEditingController();
  TextEditingController _productDescription = TextEditingController();
  TextEditingController _productPrice = TextEditingController();
  TextEditingController _productQuantity = TextEditingController();
  TextEditingController videoLink = TextEditingController();

  // Extra vehicle info
  List<String> carModels = [];
  String? selectedModel;
  String? selectedMake;
  String? selectedTransmition;
  String? selectedCat;
  String? selectedColor;
  String? selectedfuel;
  String? selectedDriveTrain;
  TextEditingController Seat = TextEditingController();
  TextEditingController Cylinders = TextEditingController();
  TextEditingController Engine_size = TextEditingController();
  TextEditingController Horsepower = TextEditingController();
  TextEditingController Condition = TextEditingController();

  int _currentLength = 0;
  final int _minLength = 20;
  final int _maxLength = 500;

  List<String> carColors = [
    "Black",
    "White",
    "Silver",
    "Gray",
    "Red",
    "Blue",
    "Green",
    "Yellow",
    "Orange",
    "Brown",
    "Purple",
    "Pink",
    "Beige",
    "Turquoise",
    "Gold",
    "Maroon",
    "Copper",
    "Bronze",
    "Charcoal",
    "Lime",
    "Teal",
    "Burgundy",
    "Cream",
    "Ivory",
    "Champagne",
    "Cyan",
    "Lavender",
    "Slate",
    "Peach",
    "Ruby",
    "Olive",
    "Aqua",
    "Mint",
    "Platinum",
    "Electric Blue",
    "Pearl White",
    "Midnight Blue",
    "Seafoam Green",
    "Sunset Orange",
    "Electric Green",
  ];
  List<String> transmission = ['Automatic', 'Manual'];
  List<String> fuelTypes = [
    "Petrol",
    "Diesel",
    "Electric",
    "Hybrid",
    "CNG (Compressed Natural Gas)",
    "LPG (Liquefied Petroleum Gas)",
    "Ethanol",
    "Bioethanol",
    "Biodiesel",
    "Propane",
    "Methanol",
    "Hydrogen",
    "Flex-fuel",
    "Gasoline",
    "Natural Gas",
  ];
  List<String> drivetrainTypes = [
    "FWD (Front-Wheel Drive)",
    "RWD (Rear-Wheel Drive)",
    "AWD (All-Wheel Drive)",
    "4WD (Four-Wheel Drive)",
    "4x4",
    "Front-engine, Rear-wheel drive",
    "All-wheel drive",
    "Rear-engine, Rear-wheel drive",
  ];
  List<String> list_of_popularVMakes = [
    "Toyota",
    "Ford",
    "Honda",
    "Chevrolet",
    "Nissan",
    "BMW",
    "Mercedes-Benz",
    "Volkswagen",
    "Audi",
    "Hyundai",
    "Kia",
    "Subaru",
    "Mazda",
    "Jeep",
    "Tesla",
    "Dodge",
    "Lexus",
    "GMC",
    "Ram",
    "Cadillac",
    "Land Rover",
    "Jaguar",
    "Infiniti",
    "Acura",
    "Volvo",
    "Lincoln",
    "Mitsubishi",
    "Chrysler",
    "Fiat",
    "Alfa Romeo",
    "Mini",
    "Buick",
    "Porsche",
    "Maserati",
    "Ferrari",
    "Lamborghini",
    "Bentley",
    "Rolls-Royce",
    "Aston Martin",
    "McLaren",
  ];
  final List<String> sub_list_of_vehicles = [
    'Buses and Microbuses',
    'Cars',
    'Heavy Equipment',
    'Motorbikes & Scooters',
    'Trucks & Trailers',
    'Vehicles & Accessories',
    'Watercraft * Boats',
  ];

  bool loading = false;
  call_api callCenter = call_api();

  final List<String> _stepTitles = [
    "Basic Vehicle Info",
    "Vehicle Specs",
    "Images & Pricing",
    "Review & Submit",
  ];

  double get _progressValue => (_currentStep + 1) / _stepTitles.length;

  @override
  void initState() {
    super.initState();
    _productDescription.addListener(_updateCharacterCount);
    videoLink.addListener(() => setState(() {})); // Triggers rebuild for live preview
  }

  void _updateCharacterCount() {
    setState(() {
      _currentLength = _productDescription.text.length;
    });
  }

  @override
  void dispose() {
    _productDescription.removeListener(_updateCharacterCount);
    _productDescription.dispose();
    videoLink.dispose(); // Clean up video controller
    super.dispose();
  }
  String? _validateOptionalVideoLink(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null; // Optional: empty input is valid
  }
  final platform = VideoUrlHelper.getPlatform(value);
  if (platform == VideoPlatform.invalid) {
    return 'Enter a valid TikTok(https://www.tiktok.com/player/v1/{tiktok_post_id}), Instagram, or YouTube link';
  }
  return null;
}

  Future<void> onMakeSelected(String make) async {
    setState(() {
      selectedMake = make;
      selectedModel = null;
    });
    List<String> models = await fetchModelsForMake(make);
    setState(() {
      carModels = models;
    });
  }

  Future<List<String>> fetchModelsForMake(String make) async {
    final url = Uri.parse(
      "https://vpic.nhtsa.dot.gov/api/vehicles/getmodelsformake/$make?format=json",
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = convert.json.decode(response.body);
      List<dynamic> models = data['Results'];
      return models.map((model) => model['Model_Name'] as String).toList();
    } else {
      throw Exception("Failed to load vehicle models");
    }
  }

  String _generateUniqueCode() => Uuid().v4();

  Future<void> addProductPerformance(String p_code, String product_name) async {
    callCenter
        .addProductPerfomance_first_time(
          vendor.merchant_uid,
          p_code,
          vendor.business_name,
          0,
          0,
          0,
          0,
          DateTime.now(),
          vendor.authorization,
          product_name,
        )
        .then((value) {
          if (value['message'] == 'Insert successful') {
            print("performance added");
          }
        });
  }

  Future<void> _pickImage(String type) async {
    XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      Uint8List bytes = await picked.readAsBytes();
      setState(() {
        switch (type) {
          case "front":
            imageFront = picked;
            _imageFront = bytes;
            break;
          case "back":
            imageBack = picked;
            _imageBack = bytes;
            break;
          case "side":
            imageSide = picked;
            _imageSide = bytes;
            break;
        }
      });
    }
  }

  void _nextStep() {
    if (_formKey.currentState != null && !_formKey.currentState!.validate())
      return;
    if (_currentStep < _stepTitles.length - 1) {
      setState(() => _currentStep++);
    } else {
      _submitForm();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  void _submitForm() {
    if (_formKey.currentState != null && !_formKey.currentState!.validate())
      return;

    if (_productName.text.isEmpty ||
        _productDescription.text.isEmpty ||
        _productPrice.text.isEmpty ||
        selectedMake == null ||
        int.parse(_productQuantity.text) <= 0 ||
        selectedModel == null ||
        imageFront == null ||
        imageBack == null ||
        imageSide == null) {
      customSnackBar(
        "Missing field",
        "Please provide all information about the product",
        Palette.error,
      );
      return;
    }
    _showAlertDialog(context);
    var product_code11 = _generateUniqueCode();

    callCenter
        .addVehicle(
          vendor.merchant_uid,
          _productDescription.text,
          double.parse(_productPrice.text),
          selectedMake!,
          product_code11,
          int.parse(_productQuantity.text),
          selectedMake!,
          selectedModel!,
          selectedCat!,
          int.parse(_productName.text),
          selectedColor!,
          selectedTransmition!,
          selectedfuel!,
          selectedDriveTrain!,
          int.parse(Seat.text),
          int.parse(Cylinders.text),
          double.parse(Engine_size.text),
          double.parse(Horsepower.text),
          Condition.text,
          DateTime.now(),
          vendor.authorization,
          _imageFront!,
          _imageBack!,
          _imageSide!,
          videoLink.text.trim().isEmpty ? "" : videoLink.text.trim(), // <--- Pass video URL here
        )
        .then((value) {
          if (value['message'] == 'Insert successful') {
            addProductPerformance(
              product_code11,
              "${selectedMake!}${selectedModel!}",
            );
                     Get.offAll(() => VendorHomePage(vendor: vendor));


            customSnackBar("Product Added", "Successfully", Palette.success);
          } else {
           
            customSnackBar("Missing field", value['message'], Palette.error);
                     if (Navigator.canPop(context)) Navigator.of(context).pop();

          }
        });
  }

  Future<void> _showAlertDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  void loader(BuildContext context) async {
    setState(() => loading = true);
    await _showAlertDialog(context);
    await Future.delayed(const Duration(seconds: 3));
    setState(() => loading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    bool isTextValid =_currentLength >= _minLength && _currentLength <= _maxLength;

    return Scaffold(
           backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "ADD VEHICLE",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
     
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width>1200 ? size.width * 0.2 : 16,
          ),
          child: Column(
            children: [
              // Progress indicator
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _stepTitles[_currentStep],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: _progressValue),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade300,
                          valueColor: const AlwaysStoppedAnimation(
                            Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Step 0: Basic info
                    if (_currentStep == 0) ...[
                      DropdownButton<String>(
                        hint: const Text("Select Category"),
                        value: selectedCat,
                        items: sub_list_of_vehicles.map((make) {
                          return DropdownMenuItem(
                            value: make,
                            child: Text(make),
                          );
                        }).toList(),
                        onChanged: (make) => setState(() => selectedCat = make),
                      ),
                      const SizedBox(height: 20),
                      DropdownButton<String>(
                        hint: const Text("Select Make"),
                        value: selectedMake,
                        items: list_of_popularVMakes.map((make) {
                          return DropdownMenuItem(
                            value: make,
                            child: Text(make),
                          );
                        }).toList(),
                        onChanged: (make) => onMakeSelected(make!),
                      ),
                      const SizedBox(height: 20),
                      DropdownButton<String>(
                        hint: const Text("Select Model"),
                        value: selectedModel,
                        items: carModels.map((model) {
                          return DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          );
                        }).toList(),
                        onChanged: (model) =>
                            setState(() => selectedModel = model),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        
                        controller: _productName,
                        decoration: const InputDecoration(
                          labelText: 'Year of Manufacture',
                          prefixIcon: Icon(
                            Icons.date_range,
                            color: Colors.deepPurple,
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter Year of Manufacture'
                            : null,
                      ),
                    ],

                    // Step 1: Specs
                    if (_currentStep == 1) ...[
                      DropdownButton<String>(
                        hint: const Text("Select Color"),
                        value: selectedColor,
                        items: carColors.map((model) {
                          return DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          );
                        }).toList(),
                        onChanged: (model) =>
                            setState(() => selectedColor = model),
                      ),
                      const SizedBox(height: 20),
                      DropdownButton<String>(
                        hint: const Text("Select transmission"),
                        value: selectedTransmition,
                        items: transmission.map((model) {
                          return DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          );
                        }).toList(),
                        onChanged: (model) =>
                            setState(() => selectedTransmition = model),
                      ),
                      const SizedBox(height: 20),
                      DropdownButton<String>(
                        hint: const Text("Select fuel type"),
                        value: selectedfuel,
                        items: fuelTypes.map((model) {
                          return DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          );
                        }).toList(),
                        onChanged: (model) =>
                            setState(() => selectedfuel = model),
                      ),
                      const SizedBox(height: 20),
                      DropdownButton<String>(
                        hint: const Text("Select drivetrain"),
                        value: selectedDriveTrain,
                        items: drivetrainTypes.map((model) {
                          return DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          );
                        }).toList(),
                        onChanged: (model) =>
                            setState(() => selectedDriveTrain = model),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: Seat,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Seat',
                          prefixIcon: Icon(
                            Icons.description,
                            color: Colors.deepPurple,
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter number of seat'
                            : null,
                      ),
                    ],

                    // Step 2: Images & Pricing
                    if (_currentStep == 2) ...[
                      TextFormField(
                        controller: _productPrice,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          prefixIcon: Icon(
                            Icons.price_check,
                            color: Colors.deepPurple,
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Please enter price'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _productQuantity,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          prefixIcon: Icon(
                            Icons.production_quantity_limits_sharp,
                            color: Colors.deepPurple,
                          ),
                        ),
                        validator: (value) =>
                            value == null ||
                                value.isEmpty ||
                                int.parse(value) <= 0
                            ? 'Quantity must be > 0'
                            : null,
                      ),
                      // Inside Step 3 Column:
SizedBox(height: 10),
TextFormField(
  controller: videoLink,
  keyboardType: TextInputType.url,
  decoration: InputDecoration(
    labelText: 'Product Video Link (Optional)',
    hintText: 'https://www.tiktok.com/player/v1/{tiktok_post_id}',
    prefixIcon: const Icon(Icons.video_library_outlined),
    suffixIcon: videoLink.text.isNotEmpty
        ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              videoLink.clear();
              setState(() {});
            },
          )
        : null,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  ),
  validator: _validateOptionalVideoLink,
),

// Live Video Preview Component
VideoPreviewWidget(url: videoLink.text),

SizedBox(height: 10),
                      TextField(
                       maxLines: 6,
                        minLines: 3,
                        controller: _productDescription,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          hintText: 'Please enter description of the vehicle...',
                          errorText: _currentLength < _minLength
                              ? 'Minimum $_minLength characters required'
                              : (_currentLength > _maxLength
                                    ? 'Maximum $_maxLength characters exceeded'
                                    : null),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_currentLength / $_maxLength characters',
                        style: TextStyle(
                          color: isTextValid ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          CustomButton(
                            text: "Pick Front Image of Item",
                            onTap: () => _pickImage("front"),
                          ),
                          if (imageFront != null)
                            Image.memory(_imageFront!, height: 50, width: 50),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          CustomButton(
                            text: "Pick Back Image of Item",
                            onTap: () => _pickImage("back"),
                          ),
                          if (imageBack != null)
                            Image.memory(_imageBack!, height: 50, width: 50),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          CustomButton(
                            text: "Pick Side Image of Item",
                            onTap: () => _pickImage("side"),
                          ),
                          if (imageSide != null)
                            Image.memory(_imageSide!, height: 50, width: 50),
                        ],
                      ),
                    ],

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_currentStep > 0)
                          ElevatedButton(
                            onPressed: _previousStep,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.deepPurple, // button color
                              foregroundColor: Colors.white, // text/icon color
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text("Back"),
                          ),
                        ElevatedButton(
                          onPressed: _nextStep,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple, // button color
                            foregroundColor: Colors.white, // text/icon color
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            _currentStep == _stepTitles.length - 1
                                ? "Submit"
                                : "Next",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
