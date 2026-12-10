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
import 'package:business/Widgets/custom_text_input.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/utils/video_url_helper.dart';
import 'package:business/Widgets/video_preview_widget.dart';

class phone_and_tablet extends StatefulWidget {
  final merchant_model vendor;
  const phone_and_tablet({super.key, required this.vendor});

  @override
  State<phone_and_tablet> createState() =>
      _phone_and_tabletState(vendor: this.vendor);
}

class _phone_and_tabletState extends State<phone_and_tablet> {
  final merchant_model vendor;
  _phone_and_tabletState({required this.vendor});

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  call_api callCenter = new call_api();

  // Product images
  XFile? imageFront;
  Uint8List? _imageFront;
  XFile? imageBack;
  Uint8List? _imageBack;
  XFile? imageSide;
  Uint8List? _imageSide;

  // Controllers
  TextEditingController _productPrice = TextEditingController();
  TextEditingController _productQuantity = TextEditingController();
  TextEditingController Model = TextEditingController();
  TextEditingController Condition = TextEditingController();
  TextEditingController Features = TextEditingController();
  TextEditingController Main_c = TextEditingController();
  TextEditingController Selfie_c = TextEditingController();
  TextEditingController Card_slot = TextEditingController();
  TextEditingController SIM = TextEditingController();
  TextEditingController Resolution = TextEditingController();
  TextEditingController Operating = TextEditingController();
  TextEditingController Color = TextEditingController();
  TextEditingController internal_Storage = TextEditingController();
  TextEditingController RAM = TextEditingController();
  TextEditingController Screen_size = TextEditingController();
  TextEditingController Battery = TextEditingController();
  TextEditingController _productDescription = TextEditingController();
  TextEditingController videoLink = TextEditingController();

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

  // Dropdown values
  String? brand;
  String? model_value;
  String? Condition_used;
  String? selectedCat;
  String? categor;

  // Wizard steps
  int _currentStep = 0;
  final int _totalSteps = 3;

  // Character count for description
  int _currentLength = 0;
  final int _minLength = 20;
  final int _maxLength = 500;

  // Data lists
  final List<String> sub_list_of_phones_and_tables = [
    "",
    'Phones',
    'Tablets',
    'Smartwatches and Trackers',
    'Accessories',
  ];
  List<String> phoneAndTabletBrands = [
    "Asus",
    "Fairphone",
    "Honor",
    "Huawei",
    "Infinix",
    "Apple",
    "iQOO",
    "Lava",
    "Motorola",
    "Nokia",
    "Nothing",
    "OnePlus",
    "Oppo",
    "Tecno",
    "Realme",
    "Vivo",
    "ZTE",
    "Sony",
    "Sharp",
    "Xiaomi",
    "Samsung",
    "LG",
    "Poco",
    "Itel",
    "Micromax",
    "Google",
    "Nubia",
    "Xiaomi (Redmi)",
    "Lenovo",
    "Meizu",
    "Alcatel",
    "Panasonic",
    "Coolpad",
    "BLU",
    "Gionee",
    "BlackBerry",
    "Cat",
    "Kyocera",
    "LeEco",
    "iBall",
    "Verykool",
    "QMobile",
    "Doogee",
    "Elephone",
    "Ulefone",
    "UMIDIGI",
    "Wiko",
    "Karbonn",
    "InFocus",
    "Yota",
    "Archos",
    "BQ",
    "Vsmart",
  ];

  bool loading = false;

  @override
  void initState() {
    super.initState();

    _productDescription.addListener(_updateCharacterCount);
    videoLink.addListener(
      () => setState(() {}),
    ); // Triggers rebuild for live preview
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
    videoLink.dispose();
    super.dispose();
  }

  // Generate unique product code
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

  // Image pickers
  Future<void> imageFrontPicture(BuildContext context) async {
    imageFront = await _picker.pickImage(source: ImageSource.gallery);
    if (imageFront != null) _imageFront = await imageFront!.readAsBytes();
    setState(() {});
  }

  Future<void> imageBackPicture(BuildContext context) async {
    imageBack = await _picker.pickImage(source: ImageSource.gallery);
    if (imageBack != null) _imageBack = await imageBack!.readAsBytes();
    setState(() {});
  }

  Future<void> imageSidePicture(BuildContext context) async {
    imageSide = await _picker.pickImage(source: ImageSource.gallery);
    if (imageSide != null) _imageSide = await imageSide!.readAsBytes();
    setState(() {});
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

  // Step Wizard Widgets
  List<Step> _buildSteps(bool isTextValid) {
    return [
      Step(
        title: Text('Basic Info'),
        content: Column(
          children: [
            DropdownButtonFormField(
              decoration: InputDecoration(labelText: 'Category'),
              value: categor,
              items: sub_list_of_phones_and_tables
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => categor = val),
            ),
            SizedBox(height: 10),
            DropdownButtonFormField(
              decoration: InputDecoration(labelText: 'Brand'),
              value: brand,
              items: phoneAndTabletBrands
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => brand = val),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                CustomButton(
                  text: "Pick Front Image",
                  onTap: () {
                    imageFrontPicture(context);
                  },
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
                  onTap: () {
                    imageBackPicture(context);
                  },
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
                  onTap: () {
                    imageSidePicture(context);
                  },
                ),
                SizedBox(width: 10),
                imageSide != null
                    ? Image.memory(_imageSide!, height: 50, width: 50)
                    : SizedBox.shrink(),
              ],
            ),
          ],
        ),
        isActive: _currentStep >= 0,
        state: _currentStep > 0 ? StepState.complete : StepState.indexed,
      ),
      Step(
        title: Text('Specifications'),
        content: Column(
          children: [
            CustomTextInput(
              label: 'Model*',
              isRequired: true,
              controller: Model,
              onPress: () => setState(() {
                model_value = Model.text;
              }),
            ),
            CustomTextInput(
              label: 'Condition*',
              isRequired: true,
              controller: Condition,
              onPress: () => setState(() {
                Condition_used = Condition.text;
              }),
            ),
            CustomTextInput(
              label: 'Screen Size (inches)',
              controller: Screen_size,
              onPress: () {},
            ),
            CustomTextInput(label: 'RAM', controller: RAM, onPress: () {}),
            CustomTextInput(
              label: 'Internal Storage*',
              controller: internal_Storage,
              isRequired: true,
              onPress: () {},
            ),
            CustomTextInput(
              label: 'Color*',
              controller: Color,
              isRequired: true,
              onPress: () {},
            ),
            CustomTextInput(
              label: 'Operating System',
              controller: Operating,
              onPress: () {},
            ),
            CustomTextInput(
              label: 'Resolution',
              controller: Resolution,
              onPress: () {},
            ),
            CustomTextInput(label: 'SIM', controller: SIM, onPress: () {}),
            CustomTextInput(
              label: 'Card Slot',
              controller: Card_slot,
              onPress: () {},
            ),
            CustomTextInput(
              label: 'Selfie Camera',
              controller: Selfie_c,
              onPress: () {},
            ),
            CustomTextInput(
              label: 'Main Camera',
              controller: Main_c,
              onPress: () {},
            ),
            CustomTextInput(
              label: 'Battery (mAh)',
              controller: Battery,
              onPress: () {},
            ),
            CustomTextInput(
              label: 'Features',
              controller: Features,
              onPress: () {},
            ),
          ],
        ),
        isActive: _currentStep >= 1,
        state: _currentStep > 1 ? StepState.complete : StepState.indexed,
      ),
      Step(
        title: Text('Pricing & Description'),
        content: Column(
          children: [
            TextFormField(
              controller: _productQuantity,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                prefixIcon: Icon(Icons.production_quantity_limits_sharp),
              ),
              validator: (value) {
                if (value == null || value.isEmpty || int.parse(value) <= 0)
                  return 'Quantity must be > 0';
                return null;
              },
            ),
            SizedBox(height: 10),
            TextFormField(
              controller: _productPrice,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Price \$',
                prefixIcon: Icon(Icons.price_check),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Enter price';
                return null;
              },
            ),
            SizedBox(height: 10),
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
                border: OutlineInputBorder(),
                hintText: 'Short description...',
                errorText: _currentLength < _minLength
                    ? 'Min $_minLength characters'
                    : (_currentLength > _maxLength
                          ? 'Max $_maxLength characters exceeded'
                          : null),
              ),
            ),
            SizedBox(height: 5),
            Text(
              '$_currentLength / $_maxLength characters',
              style: TextStyle(
                color:
                    (_currentLength >= _minLength &&
                        _currentLength <= _maxLength)
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ],
        ),
        isActive: _currentStep >= 2,
        state: StepState.indexed,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    bool isTextValid =
        _currentLength >= _minLength && _currentLength <= _maxLength;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "ADD PHONE AND TABLETS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),

      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: size.width > 1200
              ? MediaQuery.of(context).size.width * 0.2
              : 16,
        ),
        child: Form(
          key: _formKey,
          child: Stepper(
            currentStep: _currentStep,
            steps: _buildSteps(isTextValid),
            onStepContinue: () {
              if (_currentStep < _totalSteps - 1) {
                setState(() => _currentStep += 1);
              } else {
                // Final submission
                if (_formKey.currentState!.validate()) {
                  _showAlertDialog(context);

                  var product_code11 = _generateUniqueCode();
                  callCenter
                      .addPhones(
                        vendor.merchant_uid,
                        _productDescription.text,
                        double.parse("${_productPrice.text}"),
                        categor!,
                        product_code11,
                        int.parse("${_productQuantity.text}"),
                        brand!,
                        Model.text,
                        DateTime.now(),
                        brand!,
                        Color.text,
                        Screen_size.text,
                        RAM.text,
                        internal_Storage.text,
                        Operating.text,
                        Resolution.text,
                        SIM.text,
                        Card_slot.text,
                        Selfie_c.text,
                        Main_c.text,
                        Battery.text,
                        Features.text,
                        Condition.text,
                        vendor.authorization,
                        _imageFront!,
                        _imageBack!,
                        _imageSide!,
                        videoLink.text.trim().isEmpty
                            ? ""
                            : videoLink.text.trim(),
                      )
                      .then((value) {
                        if (value['message'] == "Insert successful") {
                          addProductPerformance(
                            product_code11,
                            "${brand}${Model.text}",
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
                          if (Navigator.canPop(context))
                            Navigator.of(context).pop();
                        }
                      });
                }
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) setState(() => _currentStep -= 1);
            },
            controlsBuilder: (context, details) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                      _currentStep == _totalSteps - 1 ? 'Submit' : 'Next',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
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
                    child: Text('Back'),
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
