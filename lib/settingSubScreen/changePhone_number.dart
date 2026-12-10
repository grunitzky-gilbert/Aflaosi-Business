import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/theme/palette.dart';

class UpdatePhoneNumberScreen extends StatefulWidget {
  @override
  _UpdatePhoneNumberScreenState createState() =>
      _UpdatePhoneNumberScreenState();
}

class _UpdatePhoneNumberScreenState extends State<UpdatePhoneNumberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _countryCodeController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  bool loading = false;

  Future<void> updatePhoneNumber(String newPhoneNumber) async {
    final user = FirebaseAuth.instance.currentUser;

    // Send verification code to the new phone number
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: newPhoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Verification completed, update phone number
        await user!.updatePhoneNumber(credential);
        // Update the user's password
        FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid.toString())
            .update({"shop_phone_number": newPhoneNumber})
            .whenComplete(() {
              customSnackBar(
                "Phone Number ",
                "Your shop phone number has been change",
                Palette.success,
              );
            });
        Get.back();
      },
      verificationFailed: (FirebaseAuthException e) {
        // Verification failed, handle error
        setState(() {
          loading = true;
        });
      },
      codeSent: (String verificationId, int? resendToken) {
        // Code sent, prompt user to enter verification code
        // Store the verificationId
        setState(() {
          loading = false;
        });
        String _verificationId = verificationId;
        TextEditingController _codeController = TextEditingController();
        // Prompt the user to enter the verification code
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Enter Verification Code'),
              content: TextField(controller: _codeController),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.deepPurple,
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: Palette.bg),
                      borderRadius: const BorderRadius.all(Radius.circular(4)),
                    ),
                  ),
                  onPressed: () async {
                    // Verify the code
                    PhoneAuthCredential credential =
                        PhoneAuthProvider.credential(
                          verificationId: _verificationId,
                          smsCode: _codeController.text,
                        );
                    await user!.updatePhoneNumber(credential);
                    // Update the user's password
                    FirebaseFirestore.instance
                        .collection("users")
                        .doc(user.uid.toString())
                        .update({"shop_phone_number": newPhoneNumber})
                        .whenComplete(() {
                          setState(() {
                            loading = false;
                          });
                          customSnackBar(
                            "Phone Number ",
                            "Your shop phone number has been change",
                            Palette.success,
                          );
                        });
                    Get.back;
                  },
                  child: Text('Verify'),
                ),
              ],
            );
          },
        );
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        // Code auto retrieval timeout, handle error
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(flex: 1, child: Text("+")),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _countryCodeController,
                    decoration: InputDecoration(labelText: 'Country Code'),
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter your country code';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _phoneNumberController,
                    decoration: InputDecoration(labelText: 'Phone Number'),
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter your phone number';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            CustomButton(
              text: 'Update Phone Number',
              onTap: () async {
                if (_formKey.currentState!.validate()) {
                  // Call the updatePhoneNumber function here
                  setState(() {
                    loading = true;
                  });
                  loading ? _showAlertDialog() : null;
                  await updatePhoneNumber(
                    '+' +
                        _countryCodeController.text +
                        _phoneNumberController.text,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAlertDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return LoadingView();
      },
    ).then((_) {
      if (!loading) {
        Navigator.of(context).pop();
      }
    });
  }
}
