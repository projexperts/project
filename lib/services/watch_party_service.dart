import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/video_model.dart';
import '../utils/emoji_generator.dart';

class WatchPartyService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // ----------------------------------------------------------------------
  // CREATE ROOM (HOST)
  // ----------------------------------------------------------------------
  Future<String> createRoom(VideoModel video) async {
    final roomId = _firestore.collection("rooms").doc().id;

    await _firestore.collection("rooms").doc(roomId).set({
      "roomId": roomId,
      "hostUid": uid,
      "video": video.toMap(),
      "isChatMuted": false,
      "isEnded": false,
      "createdAt": FieldValue.serverTimestamp(),
    });

    // Add host as first member
    await _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("members")
        .doc(uid)
        .set({
      "name": _auth.currentUser!.email,
      "emoji": EmojiGenerator.random(),
      "joinedAt": FieldValue.serverTimestamp(),
      "isHost": true,
    });

    return roomId;
  }

  // ----------------------------------------------------------------------
  // JOIN ROOM
  // ----------------------------------------------------------------------
  Future<Map<String, dynamic>?> joinRoom(String roomId) async {
    final roomDoc = await _firestore.collection("rooms").doc(roomId).get();

    if (!roomDoc.exists) return null;
    if (roomDoc["isEnded"] == true) return null;

    await _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("members")
        .doc(uid)
        .set({
      "name": _auth.currentUser!.email,
      "emoji": EmojiGenerator.random(),
      "joinedAt": FieldValue.serverTimestamp(),
      "isHost": false,
    });

    return roomDoc.data();
  }

  // ----------------------------------------------------------------------
  // END ROOM
  // ----------------------------------------------------------------------
  Future<void> endRoom(String roomId) async {
    await _firestore.collection("rooms").doc(roomId).update({
      "isEnded": true,
    });
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> listenRoomStatus(String roomId) {
    return _firestore.collection("rooms").doc(roomId).snapshots();
  }

  // ----------------------------------------------------------------------
  // KICK USER
  // ----------------------------------------------------------------------
  Future<void> kickUser(String roomId, String userId) async {
    await _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("members")
        .doc(userId)
        .delete();
  }

  // ----------------------------------------------------------------------
  // MUTE / UNMUTE CHAT
  // ----------------------------------------------------------------------
  Future<void> muteChat(String roomId, bool status) async {
    await _firestore.collection("rooms").doc(roomId).update({
      "isChatMuted": status,
    });
  }

  // ----------------------------------------------------------------------
  // SEND MESSAGE (CHAT)
  // ----------------------------------------------------------------------
  Future<void> sendMessage(String roomId, String name, String text) async {
    await _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("messages")
        .add({
      "uid": uid,
      "name": name,
      "text": text,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String roomId) {
    return _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }

  // ----------------------------------------------------------------------
  // PLAY / PAUSE / SEEK SYNC
  // ----------------------------------------------------------------------
  Future<void> sendPlayPause(String roomId, String action, {Duration? position}) async {
    await _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("actions")
        .doc("playpause")
        .set({
      "action": action,
      "position": position != null ? position.inSeconds : null,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> listenPlayPause(String roomId) {
    return _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("actions")
        .doc("playpause")
        .snapshots();
  }

  // ----------------------------------------------------------------------
  // MEMBERS LIST
  // ----------------------------------------------------------------------
  Stream<QuerySnapshot<Map<String, dynamic>>> getMembers(String roomId) {
    return _firestore
        .collection("rooms")
        .doc(roomId)
        .collection("members")
        .orderBy("joinedAt")
        .snapshots();
  }
}
