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
import 'kyc_screen.dart';

class kyb extends StatefulWidget {
  final merchant_model vender;
  final XFile ownerPhoto;
  final XFile businessPhoto;

  const kyb({
    super.key,
    required this.vender,
    required this.ownerPhoto,
    required this.businessPhoto,
  });

  @override
  State<kyb> createState() => _KybScreenState();
}

class _KybScreenState extends State<kyb> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final _certNumberController = TextEditingController();

  String _isRegistered = "No";
  String _businessCategory = "";
  String _businessType = "";
  XFile? _businessCertificateFile;
  Uint8List? _businessCertificateBytes;
  bool _isSubmitting = false;

  final List<String> _businessTypes = const [
    'Sole Proprietor',
    'Private Limited Liability',
    'Public Limited',
    'Non-Governmental Organization',
    'Partnership',
  ];
  
  final List<String> categories = const [
    'Fashion',
    'Food & Beverages',
    'Beauty & Health',
    'Home & Garden',
    'Computers, Phones & Tablets',
    'Electronics & Accessories',
    'Land Sales & Rentals',
    'House/Rooms Sales & Rental',
    'Automobile Sales',
    'Sports & Outdoor',
    'Musical Instruments',
  ];

  @override
  void dispose() {
    _certNumberController.dispose();
    super.dispose();
  }

  // --- Validation ---

  bool _validateCertificateNumber(String certNumber) {
    final clean = certNumber.trim().toUpperCase();
    final orcRegExp = RegExp(r'^(CG|CS|CO|BN)\d{6,9}$');
    //if (clean.length < 6) return false;

    //if (!clean.contains(RegExp(r'[A-Z]'))) return false;
    //if (!clean.contains(RegExp(r'[0-9]'))) return false;
    return orcRegExp.hasMatch(clean);
  }

  Future<void> _pickCertificateImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality:
          85, // Optional: compresses the image quality to reduce file size
      maxWidth: 1024, // Optional: restricts the max width
      maxHeight: 1024,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _businessCertificateFile = picked;
        _businessCertificateBytes = bytes;
      });
    }
  }

  // --- Business Logic ---

  Future<void> _submitRegisteredBusiness(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    if (_businessCategory.isEmpty) {
      customSnackBar(
        "Category Required",
        "Please select a business category.",
        Palette.error,
      );
      return;
    }

    if (_businessType.isEmpty) {
      customSnackBar(
        "Type Required",
        "Please select your business type.",
        Palette.error,
      );
      return;
    }

    final certNumber = _certNumberController.text.trim();
    if (!_validateCertificateNumber(certNumber)) {
      customSnackBar(
        "Invalid Certificate Number",
        "Certificate must contain at least 6 characters with uppercase letters and digits.",
        Palette.error,
      );
      return;
    }

    if (_businessCertificateBytes == null) {
      customSnackBar(
        "Certificate Photo Required",
        "Please upload a photo of your business certificate.",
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

      // 1. Fetch Token
      final String authToken = await callCenter.getToken(businessId);

      // 2. Build Merchant Model
      final merchant_model business = merchant_model(
        business_owner_name: widget.vender.business_owner_name,
        business_phone_number: widget.vender.business_phone_number,
        business_name: widget.vender.business_name,
        business_country: widget.vender.business_country,
        business_city: widget.vender.business_city,
        merchant_email: widget.vender.merchant_email,
        merchant_password: widget.vender.merchant_password,
        business_owner_photo: widget.vender.business_owner_photo,
        business_photo: widget.vender.business_photo,
        assets: widget.vender.assets,
        balance: widget.vender.balance,
        merchant_uid: businessId,
        review: widget.vender.review,
        authorization: authToken,
        paymentOption: "",
        token: widget.vender.token,
        date: widget.vender.date,
        registered: "Yes",
        businessCate: _businessCategory,
        planId: "",
        reference: "",
        referralCode: widget.vender.referralCode,
        status: "",
        endDate: widget.vender.endDate,
        paymentAuthorizationUrl: widget.vender.paymentAuthorizationUrl,
        longitude: widget.vender.longitude,
        latitude: widget.vender.latitude,
      );

      // 3. Register Business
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
        business.review as int,
        business.authorization,
        business.paymentOption,
        business.token,
        business.date,
        business.registered,
        _businessCategory,
        "",
        "",
        business.referralCode,
        "",
        DateTime.now(),
        "",
        business.longitude,
        business.latitude,
      );

      if (addBusinessRes.isNotEmpty) {
        // 4. Submit Registration Details
        final regRes = await callCenter.addRegisteredBusiness(
          businessId,
          _businessType,
          certNumber,
          _businessCertificateBytes!,
          widget.vender.authorization,
        );

        if (regRes.isNotEmpty) {
          // 5. Initialize Store Performance Tracking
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

          // 6. Update local state & Navigate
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

          Provider.of<userProvider>(
            context,
            listen: false,
          ).updateUser(business);

          Get.offAll(() => AflaosiPaymentScreen(vendor: business));
        } else {
          customSnackBar(
            "Verification Error",
            "Could not process registered business details. Check your information.",
            Palette.error,
          );
        }
      } else {
        customSnackBar(
          "Registration Error",
          "Check your details or network connection and try again.",
          Palette.error,
        );
      }
    } catch (e) {
      customSnackBar(
        "Error",
        "An unexpected error occurred during submission: $e",
        Palette.error,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _navigateToKyc() {
    if (_businessCategory.isEmpty) {
      customSnackBar(
        "Category Required",
        "Please select a business category to continue.",
        Palette.error,
      );
      return;
    }

    Get.to(
      () => kyc(
        vender: widget.vender,
        ownerPhoto: widget.ownerPhoto,
        businessPhoto: widget.businessPhoto,
        businessCate: _businessCategory,
      ),
    );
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
              // Primary Card Container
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
                    // Header Section
                    Row(
                      children: const [
                        Icon(
                          Icons.storefront,
                          color: Colors.deepPurple,
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Regulatory & Business Info",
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

                    // Category Dropdown
                    DropdownButtonFormField<String>(
                      value: _businessCategory.isEmpty
                          ? null
                          : _businessCategory,
                      decoration: _inputDecoration(
                        label: "Select Business Category",
                        icon: Icons.category_outlined,
                      ),
                      items: categories
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _businessCategory = val ?? "");
                      },
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "Please select a category";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // Registration Status Query
                    const Text(
                      "Is your business registered with regulatory authorities (e.g., RGD)?",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Registration Selection Toggle Cards
                    Row(
                      children: [
                        Expanded(
                          child: _selectionCard(
                            title: "No (Unregistered)",
                            isSelected: _isRegistered == "No",
                            onTap: () => setState(() => _isRegistered = "No"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _selectionCard(
                            title: "Yes (Registered)",
                            isSelected: _isRegistered == "Yes",
                            onTap: () => setState(() => _isRegistered = "Yes"),
                          ),
                        ),
                      ],
                    ),

                    // Registered Business Conditional Form Fields
                    if (_isRegistered == "Yes") ...[
                      const SizedBox(height: 24),

                      DropdownButtonFormField<String>(
                        value: _businessType.isEmpty ? null : _businessType,
                        decoration: _inputDecoration(
                          label: "Select Business Type",
                          icon: Icons.business_center_outlined,
                        ),
                        items: _businessTypes
                            .map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          setState(() => _businessType = val ?? "");
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _certNumberController,
                        decoration: _inputDecoration(
                          label: "Business Certificate Number",
                          icon: Icons.badge_outlined,
                          hintText: "e.g. CS123452023",
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return "Please enter certificate number";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Upload Business Certificate Photo",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Interactive Image Upload Box
                      InkWell(
                        onTap: _pickCertificateImage,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _businessCertificateBytes != null
                                  ? Colors.green
                                  : Colors.grey.shade300,
                              width: _businessCertificateBytes != null
                                  ? 1.5
                                  : 1.0,
                            ),
                          ),
                          child: _businessCertificateBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(
                                        _businessCertificateBytes!,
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
                                      "Tap to upload certificate photo",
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

              // Dynamic Action Button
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
                      onPressed:(){
                        _isRegistered == "Yes"
                          ? _submitRegisteredBusiness(context)
                          : _navigateToKyc;
                          },
                      child: Text(
                        _isRegistered == "Yes"
                            ? "COMPLETE REGISTRATION"
                            : "NEXT (PERSONAL KYC)",
                        style: const TextStyle(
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

  Widget _selectionCard({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.deepPurple.withOpacity(0.08)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.deepPurple : Colors.black87,
            ),
          ),
        ),
      ),
    );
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
