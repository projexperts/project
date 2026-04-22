 simport '../models/video_model.dart';
import '../data/video_data.dart';

class VideoService {
  // Fetch videos based on category name
  List<VideoModel> getVideosByCategory(String category) {
    switch (category.toLowerCase()) {
      case "education":
        return VideoData.education;
      case "news":
        return VideoData.news;
      case "health":
        return VideoData.health;
      default:
        return [];
    }
  }

  // Fetch all videos from all categories (optional)
  List<VideoModel> getAllVideos() {
    return [
      ...VideoData.education,
      ...VideoData.news,
      ...VideoData.health,
    ];
  }

  // Fetch a single video by title (optional)
  VideoModel? getVideoByTitle(String title) {
    final all = getAllVideos();
    try {
      return all.firstWhere((video) => video.title == title);
    } catch (e) {
      return null;
    }
  }
}
