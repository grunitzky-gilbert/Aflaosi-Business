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
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/utils/video_url_helper.dart';
import 'package:business/Widgets/video_preview_widget.dart';

class addRoomtoStock extends StatefulWidget {
  final merchant_model vendor;
  const addRoomtoStock({super.key, required this.vendor});

  @override
  State<addRoomtoStock> createState() =>
      _addRoomtoStockState(vendor: this.vendor);
}

class _addRoomtoStockState extends State<addRoomtoStock> {
  final merchant_model vendor;
  _addRoomtoStockState({required this.vendor});

  final _formKey = GlobalKey<FormState>();

  TextEditingController _room_location = new TextEditingController();
  TextEditingController _room_type = new TextEditingController();
  TextEditingController _productDescription = new TextEditingController();
  TextEditingController _roomPrice = new TextEditingController();
  TextEditingController videoLink = TextEditingController();
  

  XFile? imageFront;
  Uint8List? _imageFront;
  XFile? imageBack;
  Uint8List? _imageBack;
  XFile? imageSide;
  Uint8List? _imageSide;

  final ImagePicker _picker = ImagePicker();
  bool loading = false;
  call_api callCenter = new call_api();

  // Step tracking
  int _currentStep = 0;
  final PageController _pageController = PageController();
  String? rent_status = "for Sale";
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
      if (_roomPrice.text.isNotEmpty &&
          _productDescription.text.isNotEmpty &&
          _room_location.text.isNotEmpty &&
          _room_type.text.isNotEmpty &&
          imageFront != null &&
          imageBack != null &&
          imageSide != null) {
        _showAlertDialog(context);

        var product_code11 = _generateUniqueCode();
        callCenter
            .addRoom(
              _room_location.text,
              vendor.merchant_uid,
              _productDescription.text,
              double.parse("${_roomPrice.text}"),
              "room",
              product_code11,
              "${_room_type.text} ${rent_status}",
              DateTime.now(),
              vendor.authorization,
              _imageFront!,
              _imageBack!,
              _imageSide!,
              videoLink.text.trim().isEmpty ? "" : videoLink.text.trim(), // <--- Pass video URL here
            )
            .then((value) {
              print("${value}");
              if (value['message'] == 'Insert successful') {
                addProductPerformance(
                  product_code11,
                  "${_room_type.text} ${rent_status} at ${_room_location.text}",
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
                  "${value['message']}",
                  Palette.error,
                );
                         if (Navigator.canPop(context)) Navigator.of(context).pop();

              }
            });
      } else {
        customSnackBar(
          "Missing field",
          "Please provide all information about the room",
          Palette.error,
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _productDescription.addListener(_updateCharacterCount);
    videoLink.addListener(() => setState(() {}));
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
    bool isTextValid =
        _currentLength >= _minLength && _currentLength <= _maxLength;

    return Scaffold(
               backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "ADD ROOM",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width > 1200 ? size.width * 0.2 : 16,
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
                    // Step 1: Room type & description
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          TextFormField(
                            maxLength: 100,
                            keyboardType: TextInputType.text,
                            decoration: InputDecoration(
                              labelText: 'Room Type',
                              prefixIcon: Icon(
                                Icons.info,
                                color: Colors.deepPurple,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter type of room'
                                : null,
                            controller: _room_type,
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
                              labelText: 'Room Description',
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
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter description of the room'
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
                        ],
                      ),
                    ),
                    // Step 2: Room location & price
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          TextFormField(
                            keyboardType: TextInputType.streetAddress,
                            maxLength: 100,
                            decoration: InputDecoration(
                              labelText: 'Room Location',
                              prefixIcon: Icon(
                                Icons.location_city,
                                color: Colors.deepPurple,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter the location of the room'
                                : null,
                            controller: _room_location,
                          ),
                          SizedBox(height: 20),
                          TextFormField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Price (GHS)',
                              prefixIcon: Icon(
                                Icons.price_check,
                                color: Colors.deepPurple,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter price per month of the room'
                                : null,
                            controller: _roomPrice,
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

                          SizedBox(height: 10),

                          DropdownButtonFormField(
                            decoration: InputDecoration(
                              labelText: 'Rent or Sale Option',
                              prefixIcon: Icon(
                                Icons.category,
                                color: Colors.deepPurple,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            items: ['for sale', 'for rent']
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category,
                                    child: Text(category),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => rent_status = value),
                            validator: (value) => value == null
                                ? 'Please select purpose for this item'
                                : null,
                          ),
                          SizedBox(height: 10),
                        ],
                      ),
                    ),

                    // Step 4: Submit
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
                          Text(
                            "Name: ${_room_type.text} ${rent_status} at ${_room_location.text}",
                          ),
                          Text("Description: ${_productDescription.text}"),
                          Text("Price GHS: ${_roomPrice.text}"),
                          Text("Sub Category: Room"),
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
