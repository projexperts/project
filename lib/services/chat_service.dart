import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // SEND MESSAGE
  Future<void> sendMessage(String category, String name, String text) async {
    await _firestore
        .collection("chatrooms")
        .doc(category)
        .collection("messages")
        .add({
      "uid": uid,
      "name": name,
      "text": text,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  // GET CHAT MESSAGES
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String category) {
    return _firestore
        .collection("chatrooms")
        .doc(category)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }
}
