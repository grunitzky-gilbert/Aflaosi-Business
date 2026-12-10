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

class add_sport_outdoor_toStock extends StatefulWidget {
  final merchant_model vendor;
  const add_sport_outdoor_toStock({super.key, required this.vendor});

  @override
  State<add_sport_outdoor_toStock> createState() =>
      _add_sport_outdoor_toStockState(vendor: this.vendor);
}

class _add_sport_outdoor_toStockState extends State<add_sport_outdoor_toStock> {
  final merchant_model vendor;
  _add_sport_outdoor_toStockState({required this.vendor});

  final _formKey = GlobalKey<FormState>();

  String? _status;
  String? _SproductCategory;
  Color? _selectedColors;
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
  bool loading = false;
  int _currentLength = 0;
  final int _minLength = 20;
  final int _maxLength = 500;

  categories_model mCategories = categories_model();
  call_api callCenter = call_api();

  int _currentStep = 0;
  final PageController _pageController = PageController();

  // IMAGE PICKERS
  imageFrontPicture(BuildContext context) async {
    imageFront = await _picker.pickImage(source: ImageSource.gallery);
    if (imageFront != null) _imageFront = await imageFront!.readAsBytes();
    setState(() {});
  }

  imageBackPicture(BuildContext context) async {
    imageBack = await _picker.pickImage(source: ImageSource.gallery);
    if (imageBack != null) _imageBack = await imageBack!.readAsBytes();
    setState(() {});
  }

  imageSidePicture(BuildContext context) async {
    imageSide = await _picker.pickImage(source: ImageSource.gallery);
    if (imageSide != null) _imageSide = await imageSide!.readAsBytes();
    setState(() {});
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
          if (value['message'] == 'Insert successful')
            print("performance added");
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
  void nextStep() {
    if (_currentStep < 4) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    } else {
      _submitForm();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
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
                addProductPerformance(product_code11, _productName.text);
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
          "Please provide all information about the product",
          Palette.error,
        );
      }
    }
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
          "ADD SPORTS AND OUTDOOR",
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
        child: Column(
          children: [
            SizedBox(height: 20),
            LinearProgressIndicator(
              value: (_currentStep + 1) / 5,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: PageView(
                  controller: _pageController,
                  physics: NeverScrollableScrollPhysics(),
                  children: [
                    // Step 1: Name, Description, Brand, Status
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          TextFormField(
                            maxLength:90,
                            keyboardType: TextInputType.name,
                            decoration: InputDecoration(
                              labelText: 'Name',
                              prefixIcon: Icon(
                                Icons.info,
                                color: Colors.deepPurple,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter name'
                                : null,
                            controller: _productName,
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
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter description'
                                : null,
                            controller: _productDescription,
                          ),
                                const SizedBox(height: 8),
                      Text(
                        '$_currentLength / $_maxLength characters',
                        style: TextStyle(
                          color: isTextValid ? Colors.green : Colors.red,
                        ),
                      ),
                          SizedBox(height: 20),
                          TextFormField(
                            keyboardType: TextInputType.text,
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
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter brand'
                                : null,
                            controller: _brand,
                          ),
                          SizedBox(height: 20),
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
                                  (status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(status),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _status = value),
                            onSaved: (value) => _status = value,
                          ),
                        ],
                      ),
                    ),
                    // Step 2: Price, Quantity, Category
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          TextFormField(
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
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter price'
                                : null,
                            controller: _productPrice,
                          ),
                          SizedBox(height: 20),
                          TextFormField(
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
                            validator: (value) =>
                                value == null ||
                                    value.isEmpty ||
                                    int.parse(value) <= 0
                                ? 'Please enter valid quantity'
                                : null,
                            controller: _productQuantity,
                          ),
                          SizedBox(height: 20),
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
                            items: mCategories.sub_list_of_Sports_Outdoors
                                .map(
                                  (cat) => DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _SproductCategory = value),
                            onSaved: (value) => _SproductCategory = value,
                          ),
                        ],
                      ),
                    ),
                    // Step 3: Images
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          Row(
                            children: [
                              CustomButton(
                                text: "Pick Front Image",
                                onTap: () => imageFrontPicture(context),
                              ),
                              if (imageFront != null)
                                SizedBox(
                                  child: Image.memory(
                                    _imageFront!,
                                    height: 50,
                                    width: 50,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              CustomButton(
                                text: "Pick Back Image",
                                onTap: () => imageBackPicture(context),
                              ),
                              if (imageBack != null)
                                SizedBox(
                                  child: Image.memory(
                                    _imageBack!,
                                    height: 50,
                                    width: 50,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              CustomButton(
                                text: "Pick Side Image",
                                onTap: () => imageSidePicture(context),
                              ),
                              if (imageSide != null)
                                SizedBox(
                                  child: Image.memory(
                                    _imageSide!,
                                    height: 50,
                                    width: 50,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Step 4: Color Picker
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          Text(
                            'Select Color',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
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
                          if (_selectedColors != null)
                            Container(
                              width: 30,
                              height: 30,
                              margin: EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: _selectedColors,
                                border: Border.all(
                                  color: Colors.deepPurple,
                                  width: 2,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Step 5: Review & Submit
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          "Review all details and click Submit to add product.",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentStep > 0)
                  ElevatedButton(
                    onPressed: previousStep,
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
                ElevatedButton(
                  onPressed: nextStep,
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
                  child: Text(_currentStep == 4 ? "Submit" : "Next"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
}
