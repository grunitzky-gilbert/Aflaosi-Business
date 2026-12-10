import 'package:business/dashboard/home.dart';
import 'package:business/utils/PaymentVerificationUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:business/models/user_merchart.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/theme/palette.dart';


class AflaosiPaymentScreen extends StatefulWidget {
  final merchant_model vendor;

  AflaosiPaymentScreen({required this.vendor});

  @override
  _AflaosiPaymentScreenState createState() =>
      _AflaosiPaymentScreenState(vendor: this.vendor);
}

class _AflaosiPaymentScreenState extends State<AflaosiPaymentScreen> {
  final merchant_model vendor;

  _AflaosiPaymentScreenState({required this.vendor});

  final _formKey = GlobalKey<FormState>();
  final Color deepPurple = Color(0xFF673AB7);

  String paymentType = 'momo'; // 'momo' or 'bank'
  String?
  selectedProvider; // Now directly holds the network code string (e.g. 'mtn', '030301')
  bool _isLoading = false;
  bool _isLoadingBanks = true; // Tracks initial background bank fetch state
  bool _isVerified = false;
  String _verifiedName = "";

  List<dynamic> _allBanks = []; // Holds arrays fetched dynamically from backend

  final TextEditingController _numController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchBanksFromBackend();
  }

  // Pulls your cleaned bank/momo channel profiles from backend
  Future<void> _fetchBanksFromBackend() async {
    final url = Uri.parse('https://aflaosi.com/api/payments/paystack/banks');
    try {
      final res = await http.get(url);
      final data = json.decode(res.body);
      if (data['success'] == true) {
        setState(() {
          _allBanks = data['banks'];
          _isLoadingBanks = false;
        });
      } else {
        _msg("Failed to pull active bank networks");
      }
    } catch (e) {
      _msg("Network error pulling payment routing channels");
    }
  }

  Future<void> _saveToDatabase(recipient_code) async {
    setState(() => _isLoading = true);
    final url = Uri.parse('https://aflaosi.com/api/save-business-payment-method');

    try {
      var res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'meerchant_uid': widget.vendor.merchant_uid, // Get from Auth
          'type': paymentType,
          'provider': selectedProvider,
          'accountNumber': recipient_code,
          'accountName': _verifiedName,
        }),
      );
      final Map<String, dynamic> data = json.decode(res.body);
      if (data['success'] == true) {
        _msg("Details Saved!", err: false);
        Get.offAll(() => VendorHomePage(vendor: vendor));
      }
    } catch (e) {
      _msg("Save failed");
    }
    setState(() => _isLoading = false);
  }

  // Filters the backend list based on whether tab is momo (mobile_money) or bank (ghipss)
  List<dynamic> _getFilteredBanks() {
    String targetType = paymentType == 'momo' ? 'mobile_money' : 'ghipss';
    return _allBanks.where((bank) => bank['type'] == targetType).toList();
  }

  Future<void> _handleAction() async {
    if (!_isVerified) {
      await _verifyWithPaystack();
    } else {
      final bool isRegisteredBusiness =
          widget.vendor.registered?.toUpperCase() == "YES";

      // Check matches against both potential valid names
      final bool matchesBusinessName = PaymentVerificationUtils.doNamesMatch(
        _verifiedName,
        widget.vendor.business_name,
      );

      final bool matchesOwnerName = PaymentVerificationUtils.doNamesMatch(
        _verifiedName,
        widget.vendor.business_owner_name,
      );

      // Validate the business logic
      final bool isValidPayoutAccount =
          matchesBusinessName || (!isRegisteredBusiness && matchesOwnerName);
      if (isValidPayoutAccount) {
        await _saveToDatabase2();
      } else {
        // Professional, clear UX copy
        customSnackBar(
          "Error,",
          "Verification failed: The bank account name must match your registered business or owner name.",
          Palette.error,
        );

      }
    }
  }

  Future<void> _verifyWithPaystack() async {
    if (selectedProvider == null || _numController.text.length < 9) return;
    setState(() => _isLoading = true);

    // Optimization: selectedProvider directly passes the network shortcode slug now
    final url = Uri.parse(
      'https://aflaosi.com/api/verify-account?accountNumber=${_numController.text}&bankCode=$selectedProvider',
    );

    try {
      final res = await http.get(url);
      final data = json.decode(res.body);
      if (data['status'] == true) {
        setState(() {
          _isVerified = true;
          _verifiedName = data['data']['account_name'];
          _nameController.text = _verifiedName;
        });
      } else {
       customSnackBar(
          "Error",
          data['message'] ?? "Account matching validation failed",
          Palette.error,
        );
      }
    } catch (e) {
       customSnackBar(
          "Error",
          'Verification server unreachable',
          Palette.error,
        );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveToDatabase2() async {
    setState(() => _isLoading = true);
    final url = Uri.parse(
      'https://aflaosi.com/api/payments/paystack/create-recipient',
    );

    try {
      var res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _verifiedName,
          'account_number': _numController.text,
          'bank_code': selectedProvider, // Sends selected shortcode parameter
          'bank_type': paymentType == 'momo' ? 'mobile_money' : 'ghipss',
          'acc_type': 'business',
          'user_id': widget.vendor.merchant_uid,
        }),
      );

      final Map<String, dynamic> data = json.decode(res.body);
      if (data['success'] == true) {
        customSnackBar(
          "Success",
          'Details Saved!',
          Palette.success,
        );
        _saveToDatabase(data['recipient_code']);
      } else {
         customSnackBar(
          "Error",
          data['message'] ?? "Profile save transaction rejected",
          Palette.error,
        );
      }
    } catch(e){        
        customSnackBar(
          "Error",
          "Save routing operation failed",
          Palette.error,
        );
    }
    setState(() => _isLoading = false);
  }

  void _msg(String m, {bool err = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m),
        backgroundColor: err ? Colors.red : deepPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          "PAYOUT SETTINGS",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Where to pay you? ',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 15),
              Row(
                children: [
                  _tab('momo', 'Mobile Money'),
                  _tab('bank', 'Bank Account'),
                ],
              ),
              SizedBox(height: 20),

              // Dynamic Dropdown matching mapped arrays from backend
              DropdownButtonFormField<String>(
                value: selectedProvider,
                hint: Text(
                  _isLoadingBanks
                      ? "Loading network list..."
                      : "Select Provider",
                ),
                items: _isLoadingBanks
                    ? []
                    : _getFilteredBanks().map<DropdownMenuItem<String>>((bank) {
                        return DropdownMenuItem<String>(
                          value:
                              bank['code'], // Passing 'mtn', 'vod', bank profiles numbers
                          child: Text(
                            bank['name'],
                          ), // Displaying human clear strings
                        );
                      }).toList(),
                onChanged: _isLoadingBanks
                    ? null
                    : (v) => setState(() {
                        selectedProvider = v;
                        _isVerified = false;
                      }),
              ),
              SizedBox(height: 10),

              TextField(
                controller: _numController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: paymentType == 'momo'
                      ? "Mobile Money Number"
                      : "Account Number",
                ),
                onChanged: (_) => setState(() => _isVerified = false),
              ),

              if (_isVerified) ...[
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified, color: Colors.green),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _verifiedName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: deepPurple),
                  onPressed: (_isLoading || _isLoadingBanks)
                      ? null
                      : _handleAction,
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _isVerified ? "SAVE DETAILS" : "VERIFY ACCOUNT",
                          style: TextStyle(
                            color: Colors.white,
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
    );
  }

  Widget _tab(String t, String label) {
    bool active = paymentType == t;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          paymentType = t;
          selectedProvider = null;
          _isVerified = false;
        }),
        child: Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: active ? deepPurple : Colors.grey[200],
            borderRadius: t == 'momo'
                ? BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  )
                : BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
