import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/addProductScreen/choose_product_to_add_screen.dart';
import 'package:business/dashboard/home.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import 'package:business/Widgets/ColorPalette.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/constants/categories.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/utils/video_url_helper.dart';
import 'package:business/Widgets/video_preview_widget.dart';



class add_Art_Handmade_toStock extends StatefulWidget {
  final merchant_model vendor;
  const add_Art_Handmade_toStock({super.key, required this.vendor});

  @override
  State<add_Art_Handmade_toStock> createState() =>
      _add_Art_Handmade_toStockState(vendor: vendor);
}

class _add_Art_Handmade_toStockState extends State<add_Art_Handmade_toStock> {
  final merchant_model vendor;
  _add_Art_Handmade_toStockState({required this.vendor});

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final call_api callCenter = call_api();
  final categories_model mCategories = categories_model();

  // Step wizard
  int _currentStep = 0;
  Color? _selectedColors;

  // Product info
  String? _SproductCategory;
  String? _status;
  TextEditingController _productName = TextEditingController();
  TextEditingController _brand = TextEditingController();
  TextEditingController _productDescription = TextEditingController();
  TextEditingController _productPrice = TextEditingController();
  TextEditingController _productQuantity = TextEditingController();
  TextEditingController videoLink = TextEditingController();

  // Images
  XFile? imageFront, imageBack, imageSide;
  Uint8List? _imageFront, _imageBack, _imageSide;

  bool loading = false;
  
  int _currentLength = 0;
  final int _minLength = 20;
  final int _maxLength = 500;

  // Step labels
  final List<String> _stepTitles = [
    "Basic Info",
    "Images",
    "Pricing & Quantity",
    "Review & Submit",
  ];

  double get _progressValue => (_currentStep + 1) / _stepTitles.length;

  @override
  void initState() {
    super.initState();
        _productDescription.addListener(_updateCharacterCount);
        videoLink.addListener(() => setState(() {})); // Triggers rebuild for live preview

    _loadDraft();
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
    return 'Enter a valid TikTok(https://tiktok.com/player/v1/{tiktok_post_id}), Instagram, or YouTube link';
  }
  return null;
}
  // Draft auto-save/load
  void _saveDraft() {
    // Implement saving to local storage or backend
  }

  void _loadDraft() {
    // Implement loading draft if exists
  }

  String getColorDescription(Color color) {
  // We use the 32-bit integer value (0xAARRGGBB) for exact matching
  final int colorValue = color.value;

  final Map<int, String> colorMap = {
    Colors.red.value: "Red",
    Colors.blue.value: "Blue",
    Colors.green.value: "Green",
    Colors.black.value: "Black",
    Colors.white.value: "White",
    Colors.purple.value: "Purple",
    Colors.deepPurple.value: "Deep Purple", // Your brand color
    Colors.yellow.value: "Yellow",
    Colors.teal.value: "Teal",
    Colors.pink.value: "Pink",
    Colors.orange.value: "Orange",
    Colors.lime.value: "Lime",
    Colors.lightBlue.value: "Light Blue",
    Colors.indigo.value: "Indigo",
    Colors.cyan.value: "Cyan",
    Colors.brown.value: "Brown",
    Colors.amber.value: "Amber",
    Colors.grey.value: "Grey",
    Colors.deepOrange.value: "Deep Orange",
    Colors.lightGreen.value: "Light Green",
    Colors.blueGrey.value: "Blue Grey",
    Colors.transparent.value: "Transparent",
  };

  // Return the name if found, otherwise return the Hex code as a fallback
  return colorMap[colorValue] ?? "Custom Color (#${colorValue.toRadixString(16).padLeft(8, '0').toUpperCase()})";
}

  // Image pickers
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

  String _generateUniqueCode() => Uuid().v4();

  Future<void> addProductPerformance(String p_code, String product_name) async {
    await callCenter.addProductPerfomance_first_time(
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
    );
  }

  void _nextStep() {
    if (_currentStep == 0 && !_formKey.currentState!.validate()) return;
    if (_currentStep < _stepTitles.length - 1) {
      setState(() => _currentStep++);
    } else {
      _submitForm();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_productName.text.isEmpty ||
        _brand.text.isEmpty ||
        _status == null ||
        _productDescription.text.isEmpty ||
        _productPrice.text.isEmpty ||
        _productQuantity.text.isEmpty ||
        _selectedColors == null ||
        _SproductCategory == null ||
        _imageFront == null ||
        _imageBack == null ||
        _imageSide == null) {
      customSnackBar(
        "Missing field",
        "Please provide all information about the product",
        Palette.error,
      );
      return;
    }
    _showLoadingDialog(context);
    String productCode = _generateUniqueCode();
    await callCenter
        .addProduct(
          _productName.text,
          vendor.merchant_uid,
          _productDescription.text,
          double.parse(_productPrice.text),
          _SproductCategory!,
          productCode,
          int.parse(_productQuantity.text),
          _brand.text,
          _status!,
          DateTime.now(),
          vendor.authorization,
          getColorDescription(_selectedColors!),
          _imageFront!,
          _imageBack!,
          _imageSide!,null,videoLink.text.trim().isEmpty ? "" : videoLink.text.trim(),
        )
        .then((value) {
          if (value['message'] == 'Insert successful') {
            addProductPerformance(productCode, _productName.text);
                     Get.offAll(() => VendorHomePage(vendor: vendor));
 
            customSnackBar("Product Added", "Successfully", Palette.success);
          } else {
            
            customSnackBar("Error", value['message'], Palette.error);
                     if (Navigator.canPop(context)) Navigator.of(context).pop();

          }
        });
  }

  Future<void> _showLoadingDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return LoadingView();
      },
    );
  }

  void loader(BuildContext context) async {
    setState(() => loading = true);
    await _showLoadingDialog(context);
    await Future.delayed(const Duration(seconds: 3));
    setState(() => loading = false);
    Navigator.pop(context); // Close dialog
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
          "ART HANDMADE",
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
            horizontal: size.width > 1200 ? size.width * 0.2 : 16,
          ),
          child: Column(
            children: [
              // Step progress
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
                      TextFormField(
                      maxLength:100,
                        controller: _productName,
                        decoration: InputDecoration(
                          labelText: 'Name',
                          hintText: 'Name',
                          prefixIcon: const Icon(
                            Icons.info,
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            15,
                            20,
                            15,
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Enter name' : null,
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
                      TextFormField(
                        maxLines: 6,
                        minLines: 3,
                        controller: _productDescription,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          hintText: 'Description',
                          prefixIcon: const Icon(
                            Icons.description,
                            color: Colors.deepPurple,
                          ),
                           errorText: _currentLength < _minLength
                              ? 'Minimum $_minLength characters required'
                              : (_currentLength > _maxLength
                                    ? 'Maximum $_maxLength characters exceeded'
                                    : null),
                       
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            15,
                            20,
                            15,
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Enter description' : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_currentLength / $_maxLength characters',
                        style: TextStyle(
                          color: isTextValid ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _brand,
                        decoration: InputDecoration(
                          labelText: 'Brand',
                          hintText: 'Brand',
                          prefixIcon: const Icon(
                            Icons.branding_watermark,
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            15,
                            20,
                            15,
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Enter brand' : null,
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField(
                        decoration: InputDecoration(
                          labelText: 'Status',
                          hintText: 'Status',
                          prefixIcon: const Icon(
                            Icons.category,
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            15,
                            20,
                            15,
                          ),
                        ),
                        items: ['New', 'Used']
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _status = v),
                        onSaved: (v) => _status = v,
                      ),
                    ],

                    // Step 1: Images
                    if (_currentStep == 1) ...[
                      Row(
                        children: [
                          CustomButton(
                            text: "Pick Front Image",
                            onTap: () => _pickImage("front"),
                          ),
                          if (_imageFront != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Image.memory(
                                _imageFront!,
                                height: 50,
                                width: 50,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          CustomButton(
                            text: "Pick Back Image",
                            onTap: () => _pickImage("back"),
                          ),
                          if (_imageBack != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Image.memory(
                                _imageBack!,
                                height: 50,
                                width: 50,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          CustomButton(
                            text: "Pick Side Image",
                            onTap: () => _pickImage("side"),
                          ),
                          if (_imageSide != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Image.memory(
                                _imageSide!,
                                height: 50,
                                width: 50,
                              ),
                            ),
                        ],
                      ),
                    ],

                    // Step 2: Pricing & Quantity
                    if (_currentStep == 2) ...[
                      TextFormField(
                        controller: _productPrice,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Price(GHS)',
                          prefixIcon: const Icon(
                            Icons.price_check,
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            15,
                            20,
                            15,
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Enter price' : null,
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _productQuantity,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Quantity',
                          prefixIcon: const Icon(
                            Icons.production_quantity_limits_sharp,
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            15,
                            20,
                            15,
                          ),
                        ),
                        validator: (v) =>
                            (v == null ||
                                v.isEmpty ||
                                int.tryParse(v) == null ||
                                int.parse(v) <= 0)
                            ? 'Enter quantity > 0'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField(
                        decoration: InputDecoration(
                          labelText: 'Sub Category',
                          prefixIcon: const Icon(
                            Icons.category,
                            color: Colors.deepPurple,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(
                            20,
                            15,
                            20,
                            15,
                          ),
                        ),
                        items: mCategories.sub_list_of_Musical_Instruments
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _SproductCategory = v),
                        onSaved: (v) => _SproductCategory = v,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Select Color',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ColorPalette(
                        colors: [
                          Colors.red,
                          Colors.blue,
                          Colors.green,
                          Colors.black,
                          Colors.white,
                          Colors.purple,
                          Colors.yellow,
                          Colors.teal,
                          Colors.pink,
                          Colors.orange,
                          Colors.lime,
                          Colors.lightBlue,
                          Colors.indigo,
                          Colors.cyan,
                          Colors.brown,
                          Colors.amber,
                          Colors.grey,

                          // Adding Missing Material Colors
                          Colors.deepPurple, // Your brand color!
                          Colors.deepOrange,
                          Colors.lightGreen,
                          Colors.blueGrey,

                          // Neutrals and Specialized
                          Colors.transparent,
                        ],
                        onColorSelected: (color) {
                          setState(() => _selectedColors = color);
                        },
                        isSelected: (color) => _selectedColors == color,
                      ),
                      const SizedBox(height: 8),
                      if (_selectedColors != null)
                        Container(
                          width: 30,
                          height: 30,
                          margin: const EdgeInsets.only(top: 8),
                          decoration: BoxDecoration(
                            color: _selectedColors!,
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                          ),
                        ),
                    ],

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_currentStep > 0)
                          ElevatedButton(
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
                            onPressed: _previousStep,
                            child: const Text(
                              "Back",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ElevatedButton(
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
                          onPressed: _nextStep,
                          child: Text(
                            _currentStep == _stepTitles.length - 1
                                ? "Submit"
                                : "Next",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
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
