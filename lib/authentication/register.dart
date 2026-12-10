import 'dart:convert';
import 'package:business/authentication/login.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/theme/palette.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:business/Home%20Screens/check_if_registered_screen.dart';
import 'package:business/Widgets/loading_view.dart';

class RegisterScreen extends StatefulWidget {
  static const String routeName = '/RegisterScreen';
  final String? agentCode;

  const RegisterScreen({super.key, this.agentCode});

  static Route route() {
    return MaterialPageRoute(
      settings: const RouteSettings(name: routeName),
      builder: (_) => const RegisterScreen(),
    );
  }

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Controllers
  final _shopOwnerNameController = TextEditingController();
  final _shopPhoneNumberController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _shopCityController = TextEditingController();
  final _merchantEmailController = TextEditingController();
  final _merchantPasswordController = TextEditingController();
  late final TextEditingController _referralController;

  // Image State
  XFile? _shopOwnerPhoto;
  Uint8List? _shopOwnerPhotoBytes;
  XFile? _shopPhoto;
  Uint8List? _shopPhotoBytes;

  // Location & Messaging State
  double _balance = 0.0;
  double _assets = 0.0;
  bool _isLoading = false;
  String _fcmToken = "";
  String _selectedCountry = "Ghana";
  double? _lat;
  double? _lng;

  // Country Calling Codes Data
  Map<String, String> _countryCallingCodes = {
    'Afghanistan': '+93',
    'Albania': '+355',
    'Algeria': '+213',
    'Andorra': '+376',
    'Angola': '+244',
    'Antigua and Barbuda': '+1-268',
    'Argentina': '+54',
    'Armenia': '+374',
    'Australia': '+61',
    'Austria': '+43',
    'Azerbaijan': '+994',
    'Bahamas': '+1-242',
    'Bahrain': '+973',
    'Bangladesh': '+880',
    'Barbados': '+1-246',
    'Belarus': '+375',
    'Belgium': '+32',
    'Belize': '+501',
    'Benin': '+229',
    'Bhutan': '+975',
    'Bolivia': '+591',
    'Bosnia and Herzegovina': '+387',
    'Botswana': '+267',
    'Brazil': '+55',
    'Brunei': '+673',
    'Bulgaria': '+359',
    'Burkina Faso': '+226',
    'Burundi': '+257',
    'Cabo Verde': '+238',
    'Cambodia': '+855',
    'Cameroon': '+237',
    'Canada': '+1',
    'Central African Republic': '+236',
    'Chad': '+235',
    'Chile': '+56',
    'China': '+86',
    'Colombia': '+57',
    'Comoros': '+269',
    'Congo (Brazzaville)': '+242',
    'Congo (Kinshasa)': '+243',
    'Costa Rica': '+506',
    'Croatia': '+385',
    'Cuba': '+53',
    'Cyprus': '+357',
    'Czech Republic': '+420',
    'Denmark': '+45',
    'Djibouti': '+253',
    'Dominica': '+1-767',
    'Dominican Republic': '+1-809, +1-829, +1-849',
    'Ecuador': '+593',
    'Egypt': '+20',
    'El Salvador': '+503',
    'Equatorial Guinea': '+240',
    'Eritrea': '+291',
    'Estonia': '+372',
    'Eswatini': '+268',
    'Ethiopia': '+251',
    'Fiji': '+679',
    'Finland': '+358',
    'France': '+33',
    'Gabon': '+241',
    'Gambia': '+220',
    'Georgia': '+995',
    'Germany': '+49',
    'Ghana': '+233',
    'Greece': '+30',
    'Grenada': '+1-473',
    'Guatemala': '+502',
    'Guinea': '+224',
    'Guinea-Bissau': '+245',
    'Guyana': '+592',
    'Haiti': '+509',
    'Honduras': '+504',
    'Hungary': '+36',
    'Iceland': '+354',
    'India': '+91',
    'Indonesia': '+62',
    'Iran': '+98',
    'Iraq': '+964',
    'Ireland': '+353',
    'Israel': '+972',
    'Italy': '+39',
    'Jamaica': '+1-876',
    'Japan': '+81',
    'Jordan': '+962',
    'Kazakhstan': '+7',
    'Kenya': '+254',
    'Kiribati': '+686',
    'North Korea': '+850',
    'South Korea': '+82',
    'Kosovo': '+383',
    'Kuwait': '+965',
    'Kyrgyzstan': '+996',
    'Laos': '+856',
    'Latvia': '+371',
    'Lebanon': '+961',
    'Lesotho': '+266',
    'Liberia': '+231',
    'Libya': '+218',
    'Lithuania': '+370',
    'Luxembourg': '+352',
    'Macedonia (FYROM)': '+389',
    'Madagascar': '+261',
    'Malawi': '+265',
    'Malaysia': '+60',
    'Maldives': '+960',
    'Mali': '+223',
    'Malta': '+356',
    'Marshall Islands': '+692',
    'Mauritania': '+222',
    'Mauritius': '+230',
    'Mexico': '+52',
    'Micronesia': '+691',
    'Moldova': '+373',
    'Monaco': '+377',
    'Mongolia': '+976',
    'Montenegro': '+382',
    'Morocco': '+212',
    'Mozambique': '+258',
    'Myanmar (Burma)': '+95',
    'Namibia': '+264',
    'Nauru': '+674',
    'Nepal': '+977',
    'Netherlands': '+31',
    'New Zealand': '+64',
    'Nicaragua': '+505',
    'Niger': '+227',
    'Nigeria': '+234',
    'Norway': '+47',
    'Oman': '+968',
    'Pakistan': '+92',
    'Palau': '+680',
    'Panama': '+507',
    'Papua New Guinea': '+675',
    'Paraguay': '+595',
    'Peru': '+51',
    'Philippines': '+63',
    'Poland': '+48',
    'Portugal': '+351',
    'Qatar': '+974',
    'Romania': '+40',
    'Russia': '+7',
    'Rwanda': '+250',
    'Saint Kitts and Nevis': '+1-869',
    'Saint Lucia': '+1-758',
    'Saint Vincent and the Grenadines': '+1-784',
    'Samoa': '+685',
    'San Marino': '+378',
    'Sao Tome and Principe': '+239',
    'Saudi Arabia': '+966',
    'Senegal': '+221',
    'Serbia': '+381',
    'Seychelles': '+248',
    'Sierra Leone': '+232',
    'Singapore': '+65',
    'Slovakia': '+421',
    'Slovenia': '+386',
    'Solomon Islands': '+677',
    'Somalia': '+252',
    'South Africa': '+27',
    'South Sudan': '+211',
    'Spain': '+34',
    'Sri Lanka': '+94',
    'Sudan': '+249',
    'Suriname': '+597',
    'Sweden': '+46',
    'Switzerland': '+41',
    'Syria': '+963',
    'Tajikistan': '+992',
    'Tanzania': '+255',
    'Thailand': '+66',
    'Timor-Leste': '+670',
    'Togo': '+228',
    'Tonga': '+676',
    'Trinidad and Tobago': '+1-868',
    'Tunisia': '+216',
    'Turkey': '+90',
    'Turkmenistan': '+993',
    'Tuvalu': '+688',
    'Uganda': '+256',
    'Ukraine': '+380',
    'United Arab Emirates': '+971',
    'United Kingdom': '+44',
    'United States': '+1',
    'Uruguay': '+598',
    'Uzbekistan': '+998',
    'Vanuatu': '+678',
    'Vatican City': '+379',
    'Venezuela': '+58',
    'Vietnam': '+84',
    'Yemen': '+967',
    'Zambia': '+260',
    'Zimbabwe': '+263',
  };
  List<String> _countries = [
    'Afghanistan',
    'Albania',
    'Algeria',
    'Andorra',
    'Angola',
    'Antigua and Barbuda',
    'Argentina',
    'Armenia',
    'Australia',
    'Austria',
    'Azerbaijan',
    'Bahamas',
    'Bahrain',
    'Bangladesh',
    'Barbados',
    'Belarus',
    'Belgium',
    'Belize',
    'Benin',
    'Bhutan',
    'Bolivia',
    'Bosnia and Herzegovina',
    'Botswana',
    'Brazil',
    'Brunei',
    'Bulgaria',
    'Burkina Faso',
    'Burundi',
    'Cabo Verde',
    'Cambodia',
    'Cameroon',
    'Canada',
    'Central African Republic',
    'Chad',
    'Chile',
    'China',
    'Colombia',
    'Comoros',
    'Congo (Brazzaville)',
    'Congo (Kinshasa)',
    'Costa Rica',
    'Croatia',
    'Cuba',
    'Cyprus',
    'Czech Republic',
    'Denmark',
    'Djibouti',
    'Dominica',
    'Dominican Republic',
    'Ecuador',
    'Egypt',
    'El Salvador',
    'Equatorial Guinea',
    'Eritrea',
    'Estonia',
    'Eswatini',
    'Ethiopia',
    'Fiji',
    'Finland',
    'France',
    'Gabon',
    'Gambia',
    'Georgia',
    'Germany',
    'Ghana',
    'Greece',
    'Grenada',
    'Guatemala',
    'Guinea',
    'Guinea-Bissau',
    'Guyana',
    'Haiti',
    'Honduras',
    'Hungary',
    'Iceland',
    'India',
    'Indonesia',
    'Iran',
    'Iraq',
    'Ireland',
    'Israel',
    'Italy',
    'Jamaica',
    'Japan',
    'Jordan',
    'Kazakhstan',
    'Kenya',
    'Kiribati',
    'North Korea',
    'South Korea',
    'Kosovo',
    'Kuwait',
    'Kyrgyzstan',
    'Laos',
    'Latvia',
    'Lebanon',
    'Lesotho',
    'Liberia',
    'Libya',
    'Lithuania',
    'Luxembourg',
    'Macedonia (FYROM)',
    'Madagascar',
    'Malawi',
    'Malaysia',
    'Maldives',
    'Mali',
    'Malta',
    'Marshall Islands',
    'Mauritania',
    'Mauritius',
    'Mexico',
    'Micronesia',
    'Moldova',
    'Monaco',
    'Mongolia',
    'Montenegro',
    'Morocco',
    'Mozambique',
    'Myanmar (Burma)',
    'Namibia',
    'Nauru',
    'Nepal',
    'Netherlands',
    'New Zealand',
    'Nicaragua',
    'Niger',
    'Nigeria',
    'Norway',
    'Oman',
    'Pakistan',
    'Palau',
    'Panama',
    'Papua New Guinea',
    'Paraguay',
    'Peru',
    'Philippines',
    'Poland',
    'Portugal',
    'Qatar',
    'Romania',
    'Russia',
    'Rwanda',
    'Saint Kitts and Nevis',
    'Saint Lucia',
    'Saint Vincent and the Grenadines',
    'Samoa',
    'San Marino',
    'Sao Tome and Principe',
    'Saudi Arabia',
    'Senegal',
    'Serbia',
    'Seychelles',
    'Sierra Leone',
    'Singapore',
    'Slovakia',
    'Slovenia',
    'Solomon Islands',
    'Somalia',
    'South Africa',
    'South Sudan',
    'Spain',
    'Sri Lanka',
    'Sudan',
    'Suriname',
    'Sweden',
    'Switzerland',
    'Syria',
    'Tajikistan',
    'Tanzania',
    'Thailand',
    'Timor-Leste',
    'Togo',
    'Tonga',
    'Trinidad and Tobago',
    'Tunisia',
    'Turkey',
    'Turkmenistan',
    'Tuvalu',
    'Uganda',
    'Ukraine',
  ];

  @override
  void initState() {
    super.initState();
    _referralController = TextEditingController(text: widget.agentCode);
    _initializeData();
  }

  @override
  void dispose() {
    _shopOwnerNameController.dispose();
    _shopPhoneNumberController.dispose();
    _shopNameController.dispose();
    _shopCityController.dispose();
    _merchantEmailController.dispose();
    _merchantPasswordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    setState(() => _isLoading = true);
    try {
      await _getFcmToken();
      await Future.delayed(const Duration(milliseconds: 500));
      await _getCurrentLocation();
    } catch (e) {
      debugPrint("Initialization error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _getFcmToken() async {
    try {
      String? token;
      if (kIsWeb) {
        token = await FirebaseMessaging.instance.getToken(
          vapidKey:
              'BCtzWU1TLUkVYav1TG-DKmx6gzKKTOVQPZx02zG48EV_C8eT3ImzGmfOwaTzS69zHh9QskFSbM29ASnbhuCtfHQ',
        );
      } else {
        token = await FirebaseMessaging.instance.getToken();
      }

      if (token != null) {
        setState(() => _fcmToken = token!);
      }
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      // 1. Check if location services are enabled on the browser/device
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled.');
         await  Geolocator.openLocationSettings();
        return;
      }

      // 2. Check current permission status
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permissions are denied');
           await  Geolocator.openLocationSettings();
          //permission = await Geolocator.requestPermission();

          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
         await  Geolocator.openLocationSettings();
        print('Location permissions are permanently denied.');
        return;
      }

      // 3. Get position with a timeout (crucial for web browsers)
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(
            seconds: 10,
          ), // Prevents web from hanging indefinitely
        ),
      );

      if (mounted) {
        setState(() {
          _lat = position.latitude;
          _lng = position.longitude;
        });
      }
    } catch (e) {
      print('Error getting location on web: $e');
    }
  }

  Future<void> _pickImage(bool isShopPhoto) async {
    final XFile? selected = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85, // Optional: compresses the image quality to reduce file size
      maxWidth: 1024,   // Optional: restricts the max width
      maxHeight: 1024,
    );
    if (selected != null) {
      final bytes = await selected.readAsBytes();
      setState(() {
        if (isShopPhoto) {
          _shopPhoto = selected;
          _shopPhotoBytes = bytes;
        } else {
          _shopOwnerPhoto = selected;
          _shopOwnerPhotoBytes = bytes;
        }
      });
    }
  }

    Future<void> _pickImage2(bool isShopPhoto) async {
    final XFile? selected = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85, // Optional: compresses the image quality to reduce file size
      maxWidth: 1024,   // Optional: restricts the max width
      maxHeight: 1024,
    );
    if (selected != null) {
      final bytes = await selected.readAsBytes();
      setState(() {
        if (isShopPhoto) {
          _shopPhoto = selected;
          _shopPhotoBytes = bytes;
        } else {
          _shopOwnerPhoto = selected;
          _shopOwnerPhotoBytes = bytes;
        }
      });
    }
  }

  bool _validatePassword(String password) {
    if (password.length < 8) return false;
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return false;
    return true;
  }

  void _handleRegistration() {
    if (!_formKey.currentState!.validate()) return;

    if (_shopPhotoBytes == null || _shopOwnerPhotoBytes == null) {
      customSnackBar(
        "Missing Photos",
        "Please provide both business and owner photos",
        Palette.error,
      );
      return;
    }

    if (_fcmToken.isEmpty) {
      customSnackBar(
        "Notification Token Missing",
        "Please allow notifications to proceed",
        Palette.error,
      );
      return;
    }

    if (_lat == null || _lng == null) {
      customSnackBar(
        "Location Required",
        "Please enable location services to proceed",
        Palette.error,
      );
      return;
    }

    if (!_validatePassword(_merchantPasswordController.text)) {
      customSnackBar(
        "Password Error",
        "Password must contain 8+ characters, including uppercase, lowercase, digit, and special character",
        Palette.error,
      );
      return;
    }

    _registerVendor();
  }

  void _registerVendor() {
    final String userId = const Uuid().v4().substring(0, 5);
    final String callingCode = _countryCallingCodes[_selectedCountry] ?? '';
    final String fullPhone = "$callingCode${_shopPhoneNumberController.text}";

    final merchant_model vendor = merchant_model(
      business_owner_name: _shopOwnerNameController.text.trim(),
      business_phone_number: fullPhone,
      business_name: _shopNameController.text.trim(),
      business_country: _selectedCountry,
      business_city: _shopCityController.text.trim(),
      merchant_email: _merchantEmailController.text.trim(),
      merchant_password: _merchantPasswordController.text,
      business_owner_photo: _shopOwnerPhotoBytes!,
      business_photo: _shopPhotoBytes!,
      assets: _assets,
      balance: _balance,
      merchant_uid: userId,
      review: 0,
      authorization: "autho_token",
      paymentOption: "",
      token: _fcmToken,
      date: DateTime.now(),
      registered: "",
      businessCate: '',
      planId: "",
      reference: "",
      referralCode: _referralController.text.isNotEmpty
          ? _referralController.text.trim().toLowerCase()
          : "82bf9",
      status: "",
      endDate: DateTime.now(),
      paymentAuthorizationUrl: "",
      longitude: _lng!,
      latitude: _lat!,
    );

    Get.to(
      () => kyb(
        vender: vendor,
        ownerPhoto: _shopOwnerPhoto!,
        businessPhoto: _shopPhoto!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFAFBFC),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "CREATE MERCHANT ACCOUNT",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: _isLoading
          ? Center(child: LoadingView())
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                vertical: 24,
                horizontal: isDesktop ? size.width * 0.25 : 16,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. BUSINESS DETAILS SECTION
                    _buildSectionCard(
                      title: "Business Details",
                      icon: Icons.storefront_outlined,
                      children: [
                        _buildTextField(
                          controller: _shopNameController,
                          label: "Business Name",
                          icon: Icons.business,
                          validatorMessage: "Enter business name",
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _shopOwnerNameController,
                          label: "Owner's Full Name",
                          icon: Icons.person_outline,
                          validatorMessage: "Enter owner's full name",
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: DropdownButtonFormField<String>(
                                value: _selectedCountry,
                                isExpanded:
                                    true, // 👈 FIX 1: Prevents text from expanding past the layout boundaries
                                decoration: _inputDecoration(
                                  label: "Country",
                                  icon: Icons.public,
                                ),
                                items: _countries
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(
                                          c,
                                          style: const TextStyle(fontSize: 13),
                                          overflow: TextOverflow
                                              .ellipsis, // 👈 FIX 2: Truncates long text with "..."
                                          maxLines: 1,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedCountry = val);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 5,
                              child: _buildTextField(
                                controller: _shopCityController,
                                label: "City",
                                icon: Icons.location_city,
                                validatorMessage: "Enter city",
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 2. MEDIA UPLOADS SECTION
                    _buildSectionCard(
                      title: "Business Verification Media",
                      icon: Icons.photo_library_outlined,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildImagePickerTile(
                                label: "Store Front Photo",
                                bytes: _shopPhotoBytes,
                                onTap: () => _pickImage2(true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildImagePickerTile(
                                label: "Owner Photo",
                                bytes: _shopOwnerPhotoBytes,
                                onTap: () => _pickImage(false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 3. ACCOUNT CREDENTIALS SECTION
                    _buildSectionCard(
                      title: "Account & Credentials",
                      icon: Icons.lock_outline,
                      children: [
                        _buildTextField(
                          controller: _shopPhoneNumberController,
                          label: "Business Phone Number",
                          prefixText:
                              "${_countryCallingCodes[_selectedCountry] ?? ''} ",
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validatorMessage: "Enter phone number",
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _merchantEmailController,
                          label: "Business Email",
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validatorMessage: "Enter valid email",
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _merchantPasswordController,
                          label: "Password",
                          icon: Icons.lock_outline,
                          obscureText: true,
                          validatorMessage: "Enter password",
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _referralController,
                          label: "Referral Code (Optional)",
                          icon: Icons.card_giftcard,
                          readOnly: widget.agentCode != null,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ACTION BUTTONS
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: _handleRegistration,
                      child: const Text(
                        "CONTINUE TO REGISTRATION",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already registered?",
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        TextButton(
                          onPressed: () => Get.to(() => LoginScreen()),
                          child: const Text(
                            "Login Here",
                            style: TextStyle(
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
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
            children: [
              Icon(icon, size: 20, color: Colors.deepPurple),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Colors.black12),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? prefixText,
    bool obscureText = false,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    String? validatorMessage,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      keyboardType: keyboardType,
      decoration: _inputDecoration(
        label: label,
        icon: icon,
        prefixText: prefixText,
      ),
      validator: (val) {
        if (validatorMessage != null && (val == null || val.trim().isEmpty)) {
          return validatorMessage;
        }
        return null;
      },
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      prefixText: prefixText,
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

  Widget _buildImagePickerTile({
    required String label,
    required Uint8List? bytes,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: bytes != null ? Colors.green : Colors.grey.shade300,
            width: bytes != null ? 1.5 : 1.0,
          ),
        ),
        child: bytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(bytes, fit: BoxFit.cover),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 14,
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
                    size: 26,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
