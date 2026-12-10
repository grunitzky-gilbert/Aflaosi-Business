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

class addBeautyAndHealthtoStock extends StatefulWidget {
  final merchant_model vendor;
  const addBeautyAndHealthtoStock({super.key, required this.vendor});

  @override
  State<addBeautyAndHealthtoStock> createState() =>
      _addBeautyAndHealthtoStockState(vendor: this.vendor);
}

class _addBeautyAndHealthtoStockState extends State<addBeautyAndHealthtoStock> {
  final merchant_model vendor;
  _addBeautyAndHealthtoStockState({required this.vendor});

  final _formKey = GlobalKey<FormState>();

  // Step controller
  int _currentStep = 0;

  // Product fields
  TextEditingController _productName = TextEditingController();
  TextEditingController _brand = TextEditingController();
  TextEditingController _productDescription = TextEditingController();
  TextEditingController _productPrice = TextEditingController();
  TextEditingController _productQuantity = TextEditingController();
  TextEditingController videoLink = TextEditingController();
  String? _SproductCategory;
  String? _status;
  Color? _selectedColors;

  // Image fields
  XFile? imageFront;
  Uint8List? _imageFront;
  XFile? imageBack;
  Uint8List? _imageBack;
  XFile? imageSide;
  Uint8List? _imageSide;
  final ImagePicker _picker = ImagePicker();

  bool loading = false;
  int _currentLength = 0;
  final int _minLength = 20;
  final int _maxLength = 500;
  categories_model mCategories = categories_model();
  call_api callCenter = call_api();

  // Image pickers
  Future<void> imageFrontPicture(BuildContext context) async {
    imageFront = await _picker.pickImage(source: ImageSource.gallery);
    if (imageFront != null) {
      _imageFront = await imageFront!.readAsBytes();
      setState(() {});
    }
  }

  Future<void> imageBackPicture(BuildContext context) async {
    imageBack = await _picker.pickImage(source: ImageSource.gallery);
    if (imageBack != null) {
      _imageBack = await imageBack!.readAsBytes();
      setState(() {});
    }
  }

  Future<void> imageSidePicture(BuildContext context) async {
    imageSide = await _picker.pickImage(source: ImageSource.gallery);
    if (imageSide != null) {
      _imageSide = await imageSide!.readAsBytes();
      setState(() {});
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

  void loader(BuildContext context) async {
    setState(() => loading = true);
    await _showAlertDialog(context);
    await Future.delayed(Duration(seconds: 30));
    setState(() => loading = false);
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

  List<Step> getSteps(Size size,bool isTextValid) => [
    Step(
      title: Text("Basic Info"),
      content: Column(
        children: [
          TextFormField(
            maxLength:90,
            controller: _productName,
            decoration: InputDecoration(
              labelText: 'Name',
              hintText: 'Name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: Icon(Icons.info, color: Colors.deepPurple),
              contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Please enter name' : null,
          ),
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
               errorText: _currentLength < _minLength
                              ? 'Minimum $_minLength characters required'
                              : (_currentLength > _maxLength
                                    ? 'Maximum $_maxLength characters exceeded'
                                    : null),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: Icon(Icons.description, color: Colors.deepPurple),
              contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
            ),
            validator: (value) => value == null || value.isEmpty
                ? 'Please enter description'
                : null,
          ),
           Text(
                        '$_currentLength / $_maxLength characters',
                        style: TextStyle(
                          color: isTextValid ? Colors.green : Colors.red,
                        ),
                      ),
          SizedBox(height: 15),
          TextFormField(
            controller: _brand,
            decoration: InputDecoration(
              labelText: 'Brand',
              hintText: 'Brand',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: Icon(
                Icons.branding_watermark,
                color: Colors.deepPurple,
              ),
              contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Please enter brand' : null,
          ),
        ],
      ),
      isActive: _currentStep >= 0,
      state: _currentStep > 0 ? StepState.complete : StepState.indexed,
    ),
    Step(
      title: Text("Pricing"),
      content: Column(
        children: [
          DropdownButtonFormField(
            decoration: InputDecoration(
              labelText: 'Status',
              hintText: "Status",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: Icon(Icons.category, color: Colors.deepPurple),
              contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
            ),
            items: ['New', 'Used']
                .map(
                  (status) =>
                      DropdownMenuItem(value: status, child: Text(status)),
                )
                .toList(),
            onChanged: (value) => setState(() => _status = value),
            onSaved: (value) => _status = value,
          ),
          SizedBox(height: 15),
          TextFormField(
            controller: _productPrice,
            decoration: InputDecoration(
              labelText: 'Price(\$)',
              hintText: 'Price(\$)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: Icon(Icons.price_check, color: Colors.deepPurple),
              contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
            ),
            keyboardType: TextInputType.number,
            validator: (value) =>
                value == null || value.isEmpty ? 'Please enter price' : null,
          ),
          SizedBox(height: 15),
          DropdownButtonFormField(
            decoration: InputDecoration(
              labelText: 'Sub Category',
              hintText: "Sub Category",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: Icon(Icons.category, color: Colors.deepPurple),
              contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
            ),
            items: mCategories.sub_list_of_Beauty_Health
                .map(
                  (category) =>
                      DropdownMenuItem(value: category, child: Text(category)),
                )
                .toList(),
            onChanged: (value) => setState(() => _SproductCategory = value),
            onSaved: (value) => _SproductCategory = value,
          ),
        ],
      ),
      isActive: _currentStep >= 1,
      state: _currentStep > 1 ? StepState.complete : StepState.indexed,
    ),
    Step(
      title: Text("Images"),
      content: Column(
        children: [
          Row(
            children: [
              CustomButton(
                text: "Pick Front Image",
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
                text: "Pick Back Image",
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
                text: "Pick Side Image",
                onTap: () => imageSidePicture(context),
              ),
              SizedBox(width: 10),
              imageSide != null
                  ? Image.memory(_imageSide!, height: 50, width: 50)
                  : SizedBox.shrink(),
            ],
          ),
          SizedBox(height: 15),
          TextFormField(
            controller: _productQuantity,
            decoration: InputDecoration(
              labelText: 'Quantity',
              hintText: "Quantity",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: Icon(
                Icons.production_quantity_limits_sharp,
                color: Colors.deepPurple,
              ),
              contentPadding: EdgeInsets.fromLTRB(20, 15, 20, 15),
            ),
            keyboardType: TextInputType.number,
            validator: (value) =>
                value == null || value.isEmpty || int.parse(value) <= 0
                ? 'Quantity must be > 0'
                : null,
          ),
                    Text(
            'Select Color',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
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
                onColorSelected: (color) =>
                    setState(() => _selectedColors = color),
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
                    border: Border.all(color: Colors.deepPurple, width: 2),
                    color: _selectedColors!,
                  ),
                )
              : SizedBox.shrink(),
          SizedBox(height: 20),
          CartButtonAnn(
            title: "Submit",
            press: () {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                  

                if (_productName.text.isNotEmpty &&
                    _brand.text.isNotEmpty &&
                    _status != null &&
                    _productDescription.text.isNotEmpty &&
                    _productPrice.text.isNotEmpty &&
                    _productQuantity.text.isNotEmpty &&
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
                        _imageSide!,null,
                        videoLink.text.trim().isEmpty ? "" : videoLink.text.trim(), // <--- Pass video URL here
                      )
                      .then((value) {
                        if (value['message'] == 'Insert successful') {
                          addProductPerformance(
                            product_code11,
                            _productName.text,
                          );
                                               Get.offAll(() => VendorHomePage(vendor: vendor));


                          customSnackBar(
                            "Product Added",
                            "Successfully",
                            Palette.success,
                          );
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
                    "Please provide all information",
                    Palette.error,
                  );
                }
              }
            },
          ),
       
        ],
      ),
      isActive: _currentStep >= 2,
      state: _currentStep > 2 ? StepState.complete : StepState.indexed,
    ),

  ];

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
          "ADD BEAUTY & HEALTH",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width > 1200  ? size.width * 0.2 : 16,
        ),
        child: Form(
          key: _formKey,
          child: Stepper(
            type: StepperType.horizontal,
            currentStep: _currentStep,
            steps: getSteps(size, isTextValid),
            onStepContinue: () {
              if (_currentStep < getSteps(size, isTextValid).length - 1) {
                setState(() => _currentStep += 1);
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep -= 1);
              }
            },
            controlsBuilder: (context, details) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep != getSteps(size, isTextValid).length - 1)
                    ElevatedButton(
                      onPressed: details.onStepContinue,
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
                        "Next",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  if (_currentStep != 0)
                    ElevatedButton(
                      onPressed: details.onStepCancel,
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
                      child: Text("Back"),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
