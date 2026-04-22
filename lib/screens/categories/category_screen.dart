import 'package:flutter/material.dart';
import '../../data/video_data.dart';
import '../../models/video_model.dart';
import '../video/video_player_screen.dart';

class CategoryScreen extends StatelessWidget {
  final String category;

  const CategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    List<VideoModel> videos;

    // Select correct video list
    if (category == "education") {
      videos = VideoData.education;
    } else if (category == "news") {
      videos = VideoData.news;
    } else {
      videos = VideoData.health;
    }

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "Explore the best $category videos",
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),

      body: ListView.separated(
        itemCount: videos.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          color: Colors.white.withOpacity(0.08),
        ),

        itemBuilder: (context, index) {
          final video = videos[index];

          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoPlayerScreen(video: video),
                ),
              );
            },

            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------------- THUMBNAIL ----------------
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      video.thumbnail,
                      width: 140,
                      height: 78,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Container(
                        width: 140,
                        height: 78,
                        color: Colors.grey.shade900,
                        child: Icon(Icons.movie,
                            color: Colors.white.withOpacity(0.6), size: 38),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // ---------------- TITLE + CATEGORY ----------------
                  Expanded(
                    child: SizedBox(
                      height: 78,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            video.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const Spacer(),

                          Text(
                            video.category.toUpperCase(),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  const Icon(
                    Icons.play_circle_fill,
                    color: Colors.white,
                    size: 36,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
