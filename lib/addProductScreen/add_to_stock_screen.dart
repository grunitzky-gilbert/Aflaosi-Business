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

class addtoStock extends StatefulWidget {
  final merchant_model vendor;
  const addtoStock({super.key, required this.vendor});

  @override
  State<addtoStock> createState() => _addtoStockState(vendor: this.vendor);
}

class _addtoStockState extends State<addtoStock> {
  final merchant_model vendor;
  _addtoStockState({required this.vendor});

  final _formKey = GlobalKey<FormState>();
  String? _SproductCategory;
  TextEditingController _productName = TextEditingController();
  TextEditingController _brand = TextEditingController();
  TextEditingController _productDescription = TextEditingController();
  TextEditingController _productPrice = TextEditingController();
  TextEditingController _productQuantity = TextEditingController();
  TextEditingController videoLink = TextEditingController();

  XFile? imageFront;
  Uint8List? _imageFront;
  XFile? imageBack;
  Uint8List? _imageBack;
  XFile? imageSide;
  Uint8List? _imageSide;
  final ImagePicker _picker = ImagePicker();
  String? _status;
  String? _gender;
  bool loading = false;

  categories_model mCategories = new categories_model();
  Color? _selectedColors;
  call_api callCenter = new call_api();
  int _currentLength = 0;
  final int _minLength = 20;
  final int _maxLength = 500;

  int _currentStep = 0; // stepper index

  // ---------------- IMAGE PICKERS ----------------
  imageFrontPicture(BuildContext context) async {
    imageFront = await _picker.pickImage(source: ImageSource.gallery);
    if (imageFront != null) {
      _imageFront = await imageFront!.readAsBytes();
      setState(() {});
    }
  }

  imageBackPicture(BuildContext context) async {
    imageBack = await _picker.pickImage(source: ImageSource.gallery);
    if (imageBack != null) {
      _imageBack = await imageBack!.readAsBytes();
      setState(() {});
    }
  }

  imageSidePicture(BuildContext context) async {
    imageSide = await _picker.pickImage(source: ImageSource.gallery);
    if (imageSide != null) {
      _imageSide = await imageSide!.readAsBytes();
      setState(() {});
    }
  }

  String _generateUniqueCode() => Uuid().v4();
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

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep += 1);
    } else {
      _submitForm();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) setState(() => _currentStep -= 1);
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState?.save();
      


      if (_productName.text != null &&
          _brand.text != null &&
          _status != null && _gender!= null &&
          _productDescription.text != null &&
          _productPrice.text != null &&
          _productQuantity.text != null &&
          _selectedColors != null &&
          _SproductCategory != null &&
          imageFront != null &&
          imageBack != null &&
          imageSide != null) {
               _showAlertDialog(context);
        var product_code11 = _generateUniqueCode();
        callCenter
            .addProduct(
              _productName.text,
              vendor.merchant_uid,
              _productDescription.text,
              double.parse("${_productPrice.text}"),
              _SproductCategory!,
              product_code11,
              int.parse("${_productQuantity.text}"),
              _brand.text,
              _status!,
              DateTime.now(),
              vendor.authorization,
                        getColorDescription(_selectedColors!),

              _imageFront!,
              _imageBack!,
              _imageSide!,
              _gender!,
              videoLink.text.trim().isEmpty ? "" : videoLink.text.trim(), // <--- Pass video URL here
            )
            .then((value) {
              if (value['message'] == "Item added") {
                addProductPerformance(product_code11, _productName.text);
                      Get.offAll(() => VendorHomePage(vendor: vendor));

                customSnackBar(
                  "Product Added",
                  "Successfully",
                  Palette.success,
                );
                // Get.back();
              } else {
                customSnackBar(
                  "Missing field",
                  value['message'],
                  Palette.error,
                );
                         if (Navigator.canPop(context)) Navigator.of(context).pop();

              }
            });
      } else {
        customSnackBar(
          "Missing field",
          "Please provide all product information",
          Palette.error,
        );
      }
    }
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
    await Future.delayed(Duration(seconds: 30));
    setState(() => loading = false);
  }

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
    return 'Enter a valid TikTok, Instagram, or YouTube link';
  }
  return null;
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
          "ADD PRODUCT",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width > 1200 ? size.width * 0.2 : 10,
        ),
        child: Form(
          key: _formKey,
          child: Stepper(
            currentStep: _currentStep,
            onStepContinue: _nextStep,
            onStepCancel: _prevStep,
            type: StepperType.horizontal,
            controlsBuilder: (context, details) {
              return Row(
                children: [
                  ElevatedButton(
                    onPressed: details.onStepContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                    child: Text(
                      _currentStep < 2 ? "Next" : "Submit",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  if (_currentStep > 0)
                    ElevatedButton(
                      onPressed: details.onStepCancel,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: Text("Back"),
                    ),
                ],
              );
            },
            steps: [
              // ---------------- STEP 1 ----------------
              Step(
                title: Text("Info"),
                isActive: _currentStep >= 0,
                content: Column(
                  children: [
                    TextFormField(
                      maxLength:100,
                      controller: _productName,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Name',
                        prefixIcon: Icon(
                          Icons.person,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter name' : null,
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
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: 'Description',
                          errorText: _currentLength < _minLength
                              ? 'Minimum $_minLength characters required'
                              : (_currentLength > _maxLength
                                    ? 'Maximum $_maxLength characters exceeded'
                                    : null),
                        prefixIcon: Icon(
                          Icons.description,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter description' : null,
                    ),
                    Text(
                        '$_currentLength / $_maxLength characters',
                        style: TextStyle(
                          color: isTextValid ? Colors.green : Colors.red,
                        ),
                      ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _brand,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Brand',
                        prefixIcon: Icon(
                          Icons.branding_watermark,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter brand' : null,
                    ),
                    SizedBox(height: 10),
                    DropdownButtonFormField(
                      decoration: InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(
                          Icons.category,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: ['New', 'Used']
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _status = value),
                      validator: (value) =>
                          value == null ? 'Please select status' : null,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _productPrice,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Price(GHS)',
                        prefixIcon: Icon(
                          Icons.price_check,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Please enter price' : null,
                    ),
                    SizedBox(height: 10),
                                     DropdownButtonFormField(
                      decoration: InputDecoration(
                        labelText: 'Gender',
                        prefixIcon: Icon(
                          Icons.person,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: ['male', 'female', 'unisex']
                          .map(
                            (gender) => DropdownMenuItem(
                              value: gender,
                              child: Text(gender),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _gender = value),
                      validator: (value) =>
                          value == null ? 'Please select gender' : null,
                    ),
                    SizedBox(height: 10),
                    
                    DropdownButtonFormField(
                      decoration: InputDecoration(
                        labelText: 'Sub Category',
                        prefixIcon: Icon(
                          Icons.category,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: mCategories.sub_list_of_fashion
                          .map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _SproductCategory = value),
                      validator: (value) =>
                          value == null ? 'Please select subcategory' : null,
                    ),
                  ],
                ),
              ),
              // ---------------- STEP 2 ----------------
              Step(
                title: Text("Images"),
                isActive: _currentStep >= 1,
                content: Column(
                  children: [
                    Row(
                      children: [
                        CustomButton(
                          text: "Front Image",
                          onTap: () => imageFrontPicture(context),
                        ),
                        SizedBox(width: 10),
                        imageFront != null
                            ? Image.memory(_imageFront!, height: 50, width: 50)
                            : SizedBox.shrink(),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        CustomButton(
                          text: "Back Image",
                          onTap: () => imageBackPicture(context),
                        ),
                        SizedBox(width: 10),
                        imageBack != null
                            ? Image.memory(_imageBack!, height: 50, width: 50)
                            : SizedBox.shrink(),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        CustomButton(
                          text: "Side Image",
                          onTap: () => imageSidePicture(context),
                        ),
                        SizedBox(width: 10),
                        imageSide != null
                            ? Image.memory(_imageSide!, height: 50, width: 50)
                            : SizedBox.shrink(),
                      ],
                    ),
                  ],
                ),
              ),
              // ---------------- STEP 3 ----------------
              Step(
                title: Text("Quantity & Color"),
                isActive: _currentStep >= 2,
                content: Column(
                  children: [
                    TextFormField(
                      controller: _productQuantity,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: Icon(
                          Icons.production_quantity_limits_sharp,
                          color: Colors.deepPurple,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) => value!.isEmpty
                          ? 'Please enter product quantity'
                          : null,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Select Color',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Wrap(
                      spacing: 10,
                      children: [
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
                            setState(() {
                              _selectedColors = color;
                            });
                          },
                          isSelected: (color) => _selectedColors == color,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    _selectedColors != null
                        ? Container(
                            margin: EdgeInsets.all(5),
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.deepPurple,
                                width: 2,
                              ),
                              color: _selectedColors!,
                            ),
                          )
                        : SizedBox.shrink(),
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
