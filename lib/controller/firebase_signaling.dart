import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseSignaling {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Create a room
  Future<String> createRoom(Map<String, dynamic> offer) async {
    final roomRef = firestore.collection('rooms').doc();
    await roomRef.set({'offer': offer, 'timestamp': FieldValue.serverTimestamp()});
    return roomRef.id;
  }

  // Join a room and add an answer
  Future<void> joinRoom(String roomId, Map<String, dynamic> answer) async {
    final roomRef = firestore.collection('rooms').doc(roomId);
    await roomRef.update({'answer': answer});
  }

  // Listen for signaling data
  Stream<DocumentSnapshot> getRoomUpdates(String roomId) {
    return firestore.collection('rooms').doc(roomId).snapshots();
  }
}
