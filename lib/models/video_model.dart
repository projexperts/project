class VideoModel {
  final String title;
  final String url;
  final String category;
  final String thumbnail; // NEW FIELD

  VideoModel({
    required this.title,
    required this.url,
    required this.category,
    required this.thumbnail,
  });

  // Convert to Map (for Firebase Firestore if needed)
  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "url": url,
      "category": category,
      "thumbnail": thumbnail,
    };
  }

  // Convert Map → VideoModel
  static VideoModel fromMap(Map<String, dynamic> map) {
    return VideoModel(
      title: map["title"],
      url: map["url"],
      category: map["category"],
      thumbnail: map["thumbnail"],
    );
  }
}
