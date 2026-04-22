import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  await Firebase.initializeApp();

  final videos = FirebaseFirestore.instance.collection("videos");

  final data = [
    {
      "id": "python_course",
      "title": "Python Full Course",
      "url": "https://d36fm8olcsdb0x.cloudfront.net/education/python_course.mp4",
      "category": "education",
      "thumbnail": "https://i.imgur.com/eO3wFfF.jpeg"
    },
    {
      "id": "java_course",
      "title": "Java Tutorial for Beginners",
      "url": "https://d36fm8olcsdb0x.cloudfront.net/education/java_course.mp4",
      "category": "education",
      "thumbnail": "https://i.imgur.com/ZWmIrt8.jpeg"
    },
    {
      "id": "cpp_course",
      "title": "C++ Tutorial for Beginners",
      "url": "https://d36fm8olcsdb0x.cloudfront.net/education/cpp_course.mp4",
      "category": "education",
      "thumbnail": "https://i.imgur.com/6Z13kAg.jpeg"
    },
    {
      "id": "c_course",
      "title": "C Language Tutorial",
      "url": "https://d36fm8olcsdb0x.cloudfront.net/education/c_course.mp4",
      "category": "education",
      "thumbnail": "https://i.imgur.com/lYmBQuG.jpeg"
    }
  ];

  for (var v in data) {
    await videos.doc(v["id"]).set(v);
    print("Uploaded: ${v["id"]}");
  }

  print("All education videos uploaded!");
}
