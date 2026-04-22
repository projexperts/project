import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/video_model.dart';

class WatchService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // ------------------- CONTINUE WATCHING -------------------
  Future<void> saveProgress(VideoModel video, Duration position) async {
    await _firestore.collection("users").doc(uid)
        .collection("continue_watching").doc(video.title)
        .set({
      "title": video.title,
      "url": video.url,
      "thumbnail": video.thumbnail,
      "category": video.category,
      "lastPosition": position.inSeconds,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  Stream<List<VideoModel>> getContinueWatching() {
    return _firestore.collection("users").doc(uid)
        .collection("continue_watching")
        .orderBy("updatedAt", descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => doc.data() != null ? VideoModel.fromMap(doc.data()) : null)
            .whereType<VideoModel>()
            .toList());
  }

  Future<int> getSavedPosition(String title) async {
    final doc = await _firestore.collection("users").doc(uid)
        .collection("continue_watching").doc(title).get();
    return doc.exists ? (doc.data()?["lastPosition"] ?? 0) : 0;
  }

  // ------------------- MY LIST -------------------
  Stream<List<VideoModel>> getMyList() {
    return _firestore.collection("users").doc(uid)
        .collection("my_list")
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => doc.data() != null ? VideoModel.fromMap(doc.data()) : null)
            .whereType<VideoModel>()
            .toList());
  }

  Future<void> addToMyList(VideoModel video) async {
    await _firestore.collection("users").doc(uid)
        .collection("my_list").doc(video.title)
        .set(video.toMap());
  }

  Future<void> removeFromMyList(String title) async {
    await _firestore.collection("users").doc(uid)
        .collection("my_list").doc(title).delete();
  }

  Future<bool> isInMyList(String title) async {
    final doc = await _firestore.collection("users").doc(uid)
        .collection("my_list").doc(title).get();
    return doc.exists;
  }

  Future<void> toggleMyList(VideoModel video) async {
    final docRef = _firestore.collection("users").doc(uid)
        .collection("my_list").doc(video.title);
    final doc = await docRef.get();
    if (doc.exists) {
      await docRef.delete();
    } else {
      await docRef.set(video.toMap());
    }
  }

  // ------------------- HISTORY -------------------
  Future<void> saveToHistory(VideoModel video) async {
    await _firestore.collection("users").doc(uid)
        .collection("history")
        .doc(DateTime.now().millisecondsSinceEpoch.toString())
        .set({
      ...video.toMap(),
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  Stream<List<VideoModel>> getHistory() {
    return _firestore.collection("users").doc(uid)
        .collection("history")
        .orderBy("timestamp", descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => doc.data() != null ? VideoModel.fromMap(doc.data()) : null)
            .whereType<VideoModel>()
            .toList());
  }
}
