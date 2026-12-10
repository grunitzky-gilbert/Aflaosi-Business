import 'dart:convert';
import 'package:business/Home%20Screens/AflaosiPaymentScreen.dart';
import 'package:business/controller/user_provider.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class kyc extends StatefulWidget {
  final XFile ownerPhoto;
  final XFile businessPhoto;
  final merchant_model vender;
  final String businessCate;

  const kyc({
    super.key,
    required this.vender,
    required this.ownerPhoto,
    required this.businessPhoto,
    required this.businessCate,
  });

  @override
  State<kyc> createState() => _KycScreenState();
}

class _KycScreenState extends State<kyc> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final _idCardNumberController = TextEditingController();

  XFile? _idCardFile;
  Uint8List? _idCardBytes;
  String _selectedIdType = "";
  bool _isSubmitting = false;

  final List<String> _idTypes = const [
    'Voter ID',
    'Passport',
    'Drivers Licence',
    'Ecowas Card',
  ];

  @override
  void dispose() {
    _idCardNumberController.dispose();
    super.dispose();
  }

  // --- Validation Helpers ---

  bool _validateIDNumber(String idType, String number) {
    final clean = number.trim().toUpperCase();
    switch (idType) {
      case 'Voter ID':
        return RegExp(r'^\d{10}$').hasMatch(clean);
      case 'Passport':
        return RegExp(r'^[A-Z0-9]{6,12}$').hasMatch(clean);
      case 'Drivers Licence':
        return RegExp(r'^[A-Z0-9]{6,12}$').hasMatch(clean);
      case 'Ecowas Card':
        return RegExp(r'^GHA-\d{9}-\d$').hasMatch(clean.toUpperCase());
      default:
        return false;
    }
  }

  Future<void> _pickIdImage() async {
    final XFile? selected = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality:
          85, // Optional: compresses the image quality to reduce file size
      maxWidth: 1024, // Optional: restricts the max width
      maxHeight: 1024,
    );
    if (selected != null) {
      final bytes = await selected.readAsBytes();
      setState(() {
        _idCardFile = selected;
        _idCardBytes = bytes;
      });
    }
  }

  // --- Business Submission ---

  Future<void> _submitVerification() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedIdType.isEmpty) {
      customSnackBar(
        "Selection Missing",
        "Please select an ID type to continue.",
        Palette.error,
      );
      return;
    }

    if (_idCardBytes == null) {
      customSnackBar(
        "ID Image Required",
        "Please upload a photo of your selected ID card.",
        Palette.error,
      );
      return;
    }

    final idNumber = _idCardNumberController.text.trim();
    if (!_validateIDNumber(_selectedIdType, idNumber)) {
      customSnackBar(
        "Invalid ID Number",
        "Please provide a valid $_selectedIdType number format.",
        Palette.error,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      call_api callCenter = new call_api();

      final ownerBytes = await widget.ownerPhoto.readAsBytes();
      final businessBytes = await widget.businessPhoto.readAsBytes();

      final businessId =
          "${widget.vender.business_name}${widget.vender.business_phone_number}";

      // 1. Fetch authorization token
      final String authToken = await callCenter.getToken(businessId);

      // 2. Construct merchant model
      final merchant_model business = merchant_model(
        business_owner_name: widget.vender.business_owner_name,
        business_phone_number: widget.vender.business_phone_number,
        business_name: widget.vender.business_name,
        business_country: widget.vender.business_country,
        business_city: widget.vender.business_city,
        merchant_email: widget.vender.merchant_email,
        merchant_password: widget.vender.merchant_password,
        business_owner_photo: ownerBytes,
        business_photo: businessBytes,
        assets: widget.vender.assets,
        balance: widget.vender.balance,
        merchant_uid: widget.vender.merchant_uid,
        review: widget.vender.review,
        authorization: authToken,
        paymentOption: "",
        token: widget.vender.token,
        date: DateTime.now(),
        registered: "No",
        businessCate: widget.businessCate,
        planId: "",
        reference: "",
        referralCode: widget.vender.referralCode,
        status: "",
        endDate: DateTime.now(),
        paymentAuthorizationUrl: "",
        longitude: widget.vender.longitude,
        latitude: widget.vender.latitude,
      );

      // 3. Register primary business record
      final addBusinessRes = await callCenter.addBusiness(
        business.business_owner_name,
        business.business_phone_number,
        business.business_name,
        business.business_country,
        business.business_city,
        business.merchant_email,
        business.merchant_password,
        ownerBytes,
        businessBytes,
        business.balance,
        business.assets,
        business.merchant_uid,
        1,
        business.authorization,
        business.paymentOption,
        business.token,
        business.date,
        business.registered,
        widget.businessCate,
        "",
        "",
        business.referralCode,
        "",
        DateTime.now(),
        "",
        business.longitude,
        business.latitude,
      );

      if (addBusinessRes['message'] == 'Business added successfully') {
        final unregTargetId = _selectedIdType == 'Ecowas Card'
            ? business.merchant_uid
            : businessId;

        // 4. Attach un-registered verification document details
        await callCenter.addUnRegisteredBusiness(
          unregTargetId,
          _selectedIdType,
          idNumber,
          _idCardBytes!,
          business.authorization,
        );

        // 5. Initialize analytics / performance tracking
        await callCenter.addStorePerfomance_first_time(
          business.merchant_uid,
          business.business_name,
          0,
          0,
          0,
          0,
          DateTime.now(),
          business.authorization,
        );

        // 6. Save locally & Navigate
        final prefs = await SharedPreferences.getInstance();
            Map<String,dynamic> savedDb={
            'merchant_email':business.merchant_email,
            'merchant_uid': business.merchant_uid,
            'authorization': business.authorization,
            'token': business.token,
            'reference': business.reference,
            'referralCode': business.referralCode,
          };
        await prefs.setString("user", jsonEncode(savedDb));

        //if (!mounted) return;
        Provider.of<userProvider>(context, listen: false).updateUser(business);

        Get.offAll(() => AflaosiPaymentScreen(vendor: business));
      } else {
        customSnackBar(
          "Registration Failed",
          addBusinessRes['message'] ?? "An error occurred during submission.",
          Palette.error,
        );
      }
    } catch (e) {
      customSnackBar(
        "Verification Error",
        "Could not complete verification process: $e",
        Palette.error,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = kIsWeb && size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "BUSINESS VERIFICATION",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          vertical: 24,
          horizontal: isDesktop ? size.width * 0.25 : 16,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Main Card Container
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.badge_outlined,
                          color: Colors.deepPurple,
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Identification Details",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Colors.black12),
                    const SizedBox(height: 20),

                    // ID Type Selection
                    DropdownButtonFormField<String>(
                      value: _selectedIdType.isEmpty ? null : _selectedIdType,
                      decoration: _inputDecoration(
                        label: "Select ID Type",
                        icon: Icons.category_outlined,
                      ),
                      items: _idTypes
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedIdType = val ?? "";
                        });
                      },
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "Please select an ID type";
                        }
                        return null;
                      },
                    ),

                    if (_selectedIdType.isNotEmpty) ...[
                      const SizedBox(height: 16),

                      // ID Number Input
                      TextFormField(
                        controller: _idCardNumberController,
                        keyboardType: TextInputType.text,
                        decoration: _inputDecoration(
                          label: "$_selectedIdType Number",
                          icon: Icons.credit_card,
                          hintText: _getHintText(_selectedIdType),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return "Please enter your ID number";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // ID Image Upload Card Widget
                      const Text(
                        "Upload ID Document Photo",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),

                      InkWell(
                        onTap: _pickIdImage,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _idCardBytes != null
                                  ? Colors.green
                                  : Colors.grey.shade300,
                              width: _idCardBytes != null ? 1.5 : 1.0,
                            ),
                          ),
                          child: _idCardBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(
                                        _idCardBytes!,
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.green,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.add_a_photo_outlined,
                                      color: Colors.deepPurple,
                                      size: 30,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "Tap to upload photo of $_selectedIdType",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Button
              _isSubmitting
                  ? Center(child: LoadingView())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: _submitVerification,
                      child: const Text(
                        "COMPLETE VERIFICATION",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  String _getHintText(String idType) {
    switch (idType) {
      case 'Voter ID':
        return 'e.g. 1234567890 (10 Digits)';
      case 'Ecowas Card':
        return 'e.g. GHA-123456789-1';
      case 'Passport':
        return 'e.g. G1234567';
      case 'Drivers Licence':
        return 'e.g. DL AB 12345';
      default:
        return '';
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: Icon(icon, color: Colors.deepPurple, size: 20),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
      ),
    );
  }
}
