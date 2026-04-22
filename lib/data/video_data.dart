import '../models/video_model.dart';

class VideoData {
  // Placeholder thumbnail
  static String thumbnail(String text) {
    return "https://placehold.co/400x600?text=${Uri.encodeComponent(text)}";
  }

  // Helper to encode URLs safely
  static String encodeUrl(String url) => Uri.encodeFull(url);

  // ============================
  // EDUCATION VIDEOS
  // ============================
  static List<VideoModel> education = [
    VideoModel(
      title: "C Programming Full Course",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/education/c_course.mp4"),
      category: "education",
      thumbnail: thumbnail("C Programming"),
    ),
    VideoModel(
      title: "C++ Programming Full Course",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/education/cpp_course.mp4"),
      category: "education",
      thumbnail: thumbnail("C++ Programming"),
    ),
    VideoModel(
      title: "Java Programming Full Course",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/education/java_course.mp4"),
      category: "education",
      thumbnail: thumbnail("Java Programming"),
    ),
    VideoModel(
      title: "Python Programming Full Course",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/education/python_course.mp4"),
      category: "education",
      thumbnail: thumbnail("Python Programming"),
    ),
  ];

  // ============================
  // HEALTH VIDEOS
  // ============================
  static List<VideoModel> health = [
    VideoModel(
      title: "Healthy Eating Habits for Kids",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/health/Healthy Eating Habits For Kids.mp4"),
      category: "health",
      thumbnail: thumbnail("Healthy Eating"),
    ),
    VideoModel(
      title: "How Playing Sports Benefits Your Body & Brain",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/health/How Playing Sports Benefits Your Body & Brain.mp4"),
      category: "health",
      thumbnail: thumbnail("Sports Benefits"),
    ),
    VideoModel(
      title: "How Food Affects Your Brain",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/health/How Food Affects Your Brain.mp4"),
      category: "health",
      thumbnail: thumbnail("Brain & Food"),
    ),
    VideoModel(
      title: "Kickstart a Healthy Lifestyle FAST",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/health/Kickstart Healthy Lifestyle.mp4"),
      category: "health",
      thumbnail: thumbnail("Healthy Lifestyle"),
    ),
    VideoModel(
      title: "How Your Digestive System Works",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/health/Digestive System.mp4"),
      category: "health",
      thumbnail: thumbnail("Digestive System"),
    ),
  ];

  // ============================
  // NEWS VIDEOS
  // ============================
  static List<VideoModel> news = [
    VideoModel(
      title: "Modi Hugs Putin – India Visit",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/news/Modi Hugs Putin.mp4"),
      category: "news",
      thumbnail: thumbnail("Modi & Putin"),
    ),
    VideoModel(
      title: "Putin Ends India Visit – Ceremony",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/news/Putin Ends India Visit.mp4"),
      category: "news",
      thumbnail: thumbnail("Putin Ceremony"),
    ),
    VideoModel(
      title: "Putin Visits Modi Residence",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/news/Putin Visits Modi Residence.mp4"),
      category: "news",
      thumbnail: thumbnail("Putin at Modi Home"),
    ),
    VideoModel(
      title: "Unseen Modi–Putin Meeting Moments",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/news/Unseen Modi-Putin Meeting.mp4"),
      category: "news",
      thumbnail: thumbnail("Modi Putin Moments"),
    ),
    VideoModel(
      title: "News Compilation Clip",
      url: encodeUrl("https://d36fm8olcsdb0x.cloudfront.net/news/videoplayback.mp4"),
      category: "news",
      thumbnail: thumbnail("News Clip"),
    ),
  ];
}
