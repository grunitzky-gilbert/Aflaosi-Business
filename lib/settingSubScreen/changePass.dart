import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/loading_view.dart';
import 'package:business/theme/palette.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ChangePasswordScreen extends StatefulWidget {
  @override
  _ChangePasswordScreenState createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmNewPasswordController = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _currentPasswordController,
                obscureText: true,
                decoration: InputDecoration(labelText: 'Current Password'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your current password';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: InputDecoration(labelText: 'New Password'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a new password';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _confirmNewPasswordController,
                obscureText: true,
                decoration: InputDecoration(labelText: 'Confirm New Password'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please confirm your new password';
                  }
                  if (value != _newPasswordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              CustomButton(
                text: 'Change Password',
                onTap: () async {
                  if (_formKey.currentState!.validate()) {
                    // Call the changePassword function here
                    setState(() {
                      loading = true;
                    });
                    loading ? _showAlertDialog() : null;
                    await changePassword(
                      _currentPasswordController.text,
                      _newPasswordController.text,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (validatePassword(newPassword)) {
      try {
        // Re-authenticate the user
        await user!.reauthenticateWithCredential(
          EmailAuthProvider.credential(
            email: user.email!,
            password: currentPassword,
          ),
        );

        // Update the user's password
        await user.updatePassword(newPassword);
        FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid.toString())
            .update({"merchant_password": newPassword})
            .whenComplete(() {
              setState(() {
                loading = false;
              });
              customSnackBar(
                "Password Change",
                "Your password has been change",
                Palette.success,
              );
            });
      } on FirebaseAuthException catch (e) {
        if (e.code == 'wrong-password') {
          setState(() {
            loading = false;
          });
          customSnackBar(
            "Password Error",
            " Current password is incorrect",
            Palette.error,
          );
        } else {
          setState(() {
            loading = false;
          });
          customSnackBar(
            "Error updating password",
            " ${e.message}",
            Palette.error,
          );
        }
      }
    } else {
      setState(() {
        loading = false;
      });
      customSnackBar(
        "Password Error",
        "Password must contain at least one uppercase letter,one lowercase letter,one digit,one special character and must be of length 8 and above",
        Palette.error,
      );
    }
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

  //validate password
  bool validatePassword(String password) {
    // Check if the password is at least 8 characters long
    if (password.length < 8) {
      return false;
    }

    // Check if the password contains at least one uppercase letter
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return false;
    }

    // Check if the password contains at least one lowercase letter
    if (!password.contains(RegExp(r'[a-z]'))) {
      return false;
    }

    // Check if the password contains at least one digit
    if (!password.contains(RegExp(r'[0-9]'))) {
      return false;
    }

    // Check if the password contains at least one special character
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return false;
    }

    // If all conditions pass, the password is valid
    return true;
  }
}
