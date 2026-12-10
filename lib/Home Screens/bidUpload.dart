import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import 'package:business/Widgets/custom_button.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/theme/palette.dart';

class BuyerUploadScreen extends StatefulWidget {
  @override
  _BuyerUploadScreenState createState() => _BuyerUploadScreenState();
}

class _BuyerUploadScreenState extends State<BuyerUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _nameController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  List<XFile?> _images = [];
  final ImagePicker _picker = ImagePicker();
  String downloadUrl2="";

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles != null) {
      setState((){
        _images = pickedFiles.map((file) => XFile(file.path)).toList();
      });
    } else {
      _images = [];
    }
  }
//generate unique code for each product
  String _generateUniqueCode() {
    return Uuid().v4();
  }
  List<String> seleteMyImage(List<XFile?> _images)  {
    List<String> imagesUrl=[];
    _images.forEach((element) async {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      // Check if an image was picked
      if (element != null) {
        // Upload the image to Firebase Storage
        final storageRef = FirebaseStorage.instance.ref().child(fileName);
        if (kIsWeb) {
          await storageRef.putData(await element.readAsBytes());
        } else {
          await storageRef.putFile(File(element.path));
        }
        // Get the download URL of the uploaded image
        imagesUrl.add(await storageRef.getDownloadURL());
      }

    });
    return imagesUrl;

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    
          backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "Post Item you want to Buy",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Picture Upload
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name of Item'),
                maxLines: 3,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter of the item';
                  }
                  return null;
                },
              ),
              Center(
                child: GestureDetector(
                  onTap: () async {
                    _pickImages();
                  },
                  child: _images[0] != null
                      ? Image.file(_images[0]! as File)
                      : Icon(Icons.add_photo_alternate, size: 100),
                ),
              ),
              SizedBox(height: 20),
              // Request Details
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(labelText: 'Price'),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a price';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),

              SizedBox(height: 20),
              // CTA Button
              CustomButton(
                onTap: () async {

                  final refG= await FirebaseFirestore.instance.collection('requests').doc(FirebaseAuth.instance.currentUser?.uid.toString()).get();
                  if(refG.exists){
                    customSnackBar("You have an ads running", "Wait for the ad to be fulfill or delete", Palette.error);
                  }else{
                    if (_formKey.currentState!.validate()) {
                        String code_au=_generateUniqueCode();
                      // Post request to Firebase Firestore
                      await _firestore.collection('requests').doc(code_au).set({
                        'price': double.parse(_priceController.text),
                        'name': _nameController.text,
                        'description': _descriptionController.text,
                        'imageUrl': seleteMyImage(_images),
                        'user_id':FirebaseAuth.instance.currentUser?.uid.toString(),
                        'auction_code':code_au,
                        'date':DateTime.now(),
                      });
                      customSnackBar("Your ad has been publish", "Wait for vendors to bid for it and accept the best one within your rage", Palette.success);
                      Get.back;
                    }
                  }

                },
                text: 'Publish Now',
              ),
            ],
          ),
        ),
      ),
    );
  }
}