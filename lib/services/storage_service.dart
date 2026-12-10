import 'dart:io';
import "package:firebase_storage/firebase_storage.dart" as firebase_storage;
import 'package:firebase_storage/firebase_storage.dart';
class StorageService{
  final firebase_storage.FirebaseStorage storage=firebase_storage.FirebaseStorage.instance;
  List<String> UploadImage2(List<File> image) {
    List<String> links=[];
    image.forEach((element) {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference reference = storage.ref().child(fileName);
      UploadTask uploadTask = reference.putFile(element);
      links.add(uploadTask.snapshot.ref.getDownloadURL().toString());
    });
    return links;
  }

  UploadTask UploadImage(File image) {
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();

    Reference reference = storage.ref().child(fileName);
    UploadTask uploadTask = reference.putFile(image);
    return uploadTask;
  }


  Future<String>getDownloadURL(String imageName)async{
    String downloadURL=await storage.ref('users/$imageName').getDownloadURL();
    return downloadURL;
  }

  }



