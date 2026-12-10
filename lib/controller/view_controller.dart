import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_signaling.dart';

class ViewerController {

  Future<void> joinBroadcast(String roomId) async {
    FirebaseSignaling signaling = FirebaseSignaling();

    // Fetch offer from Firebase
    DocumentSnapshot roomSnapshot = await FirebaseFirestore.instance
        .collection('rooms')
        .doc(roomId)
        .get();
    Map<String, dynamic> offer = roomSnapshot['offer'];

    // Connect to broadcaster


    // Create and send an answer

  }
}
