import 'package:business/Widgets/cartAnnes.dart';
import 'package:business/addProductScreen/choose_product_to_add_screen.dart';
import 'package:business/dashboard/home.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/constants/categories.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/utils/video_url_helper.dart';
import 'package:business/Widgets/video_preview_widget.dart';
import 'package:business/utils/video_url_helper.dart';
import 'package:business/Widgets/video_preview_widget.dart';

class addFoodtoStock extends StatefulWidget {
  final merchant_model vendor;
  const addFoodtoStock({super.key, required this.vendor});

  @override
  State<addFoodtoStock> createState() =>
      _addFoodtoStockState(vendor: this.vendor);
}

class _addFoodtoStockState extends State<addFoodtoStock> {
  final merchant_model vendor;
  _addFoodtoStockState({required this.vendor});

  final _formKey = GlobalKey<FormState>();

  // Step tracking
  int _currentStep = 0;
  final PageController _pageController = PageController();

  String? _SproductCategory;
  XFile? imageFront;
  Uint8List? _imageFront;
  XFile? imageBack;
  Uint8List? _imageBack;
  XFile? imageSide;
  Uint8List? _imageSide;
  final ImagePicker _picker = ImagePicker();
  categories_model mCategories = new categories_model();
  TextEditingController _productName = new TextEditingController();
  TextEditingController _productDescription = new TextEditingController();
  TextEditingController _productPrice = new TextEditingController();
  TextEditingController _productQuantity = new TextEditingController();
  TextEditingController videoLink = TextEditingController();
  List<String>? ShopPhotoTask;
  bool loading = false;
  call_api callCenter = new call_api();
 int _currentLength = 0;
  final int _minLength = 20;
  final int _maxLength = 500;
  // IMAGE PICKERS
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

  String _generateUniqueCode() {
    return Uuid().v4();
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

  void nextStep() {
    if (_currentStep < 3) {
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
          _productDescription.text.isNotEmpty &&
          _productPrice.text.isNotEmpty &&
          _SproductCategory != null &&
          _productQuantity.text.isNotEmpty &&
          imageFront != null &&
          imageBack != null &&
          imageSide != null) {
            _showAlertDialog(context);

        var product_code11 = _generateUniqueCode();
        callCenter
            .addFood(
              _productName.text,
              vendor.merchant_uid,
              _productDescription.text,
              double.parse("${_productPrice.text}"),
              _SproductCategory!,
              product_code11,
              DateTime.now(),
              vendor.authorization,
              _imageFront!,
              _imageBack!,
              _imageSide!,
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
          "ADD FOOD",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
    
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width>1200 ? size.width * 0.2 : 16,
        ),
        child: Column(
          children: [
            SizedBox(height: 20),
            LinearProgressIndicator(
              value: (_currentStep + 1) / 4,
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
                    // STEP 1: Food Details
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          TextFormField(
                            maxLength:100,
                            keyboardType: TextInputType.name,
                            controller: _productName,
                            decoration: InputDecoration(
                              labelText: 'Name',
                              prefixIcon: Icon(
                                Icons.food_bank,
                                color: Colors.deepPurple,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter name of food'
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
                          TextFormField(
                                                    maxLines: 6,
                        minLines: 3,
                            keyboardType: TextInputType.multiline,
                            decoration: InputDecoration(
                              labelText: 'Food Description',
                              errorText: _currentLength < _minLength
                              ? 'Minimum $_minLength characters required'
                              : (_currentLength > _maxLength
                                    ? 'Maximum $_maxLength characters exceeded'
                                    : null),
                              prefixIcon: Icon(
                                Icons.description,
                                color: Colors.deepPurple,
                              ),
                            ),
                            controller: _productDescription,

                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter description of food'
                                : null,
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
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Price GHS',
                              prefixIcon: Icon(
                                Icons.price_check,
                                color: Colors.deepPurple,
                              ),
                            ),
                            controller: _productPrice,
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter price of food'
                                : null,
                          ),
                          SizedBox(height: 20),
                          DropdownButtonFormField(
                            decoration: InputDecoration(
                              labelText: 'Sub Category',
                              prefixIcon: Icon(
                                Icons.category,
                                color: Colors.deepPurple,
                              ),
                            ),
                            items: mCategories.sub_list_of_Food_Beverages
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category,
                                    child: Text(category),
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
                    // STEP 2: Quantity & Portion
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          TextFormField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Quantity',
                              prefixIcon: Icon(
                                Icons.production_quantity_limits,
                                color: Colors.deepPurple,
                              ),
                            ),
                            controller: _productQuantity,
                            validator: (value) =>
                                value == null ||
                                    value.isEmpty ||
                                    int.tryParse(value)! <= 0
                                ? 'Please enter product quantity > 0'
                                : null,
                          ),
                          SizedBox(height: 20),
                          // Optional: Portion/Size selection if needed
                        ],
                      ),
                    ),
                    // STEP 3: Images
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          Row(
                            children: [
                              CustomButton(
                                text: "Pick Front Image of Item",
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
                                text: "Pick Back Image of Item",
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
                                text: "Pick Side Image of Item",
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
                    // STEP 4: Confirmation
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          Text(
                            "Review & Submit",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text("Name: ${_productName.text}"),
                          Text("Description: ${_productDescription.text}"),
                          Text("Price GHS: ${_productPrice.text}"),
                          Text("Sub Category: $_SproductCategory"),
                          Text("Quantity: ${_productQuantity.text}"),
                          SizedBox(height: 20),
                          CartButtonAnn(title: "Submit", press: _submitForm),
                        ],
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
                  child: Text(_currentStep == 3 ? "Submit" : "Next"),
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
    setState(() {
      loading = true;
    });
    await _showAlertDialog(context);
    await Future.delayed(Duration(seconds: 30));
    setState(() {
      loading = false;
    });
  }
}
