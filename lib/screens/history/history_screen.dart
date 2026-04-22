import 'package:flutter/material.dart';
import '../../services/watch_service.dart';
import '../../models/video_model.dart';
import '../video/video_player_screen.dart';

class HistoryScreen extends StatelessWidget {
  HistoryScreen({super.key});

  final WatchService _watchService = WatchService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: const Text("Watch History"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<List<VideoModel>>(
        stream: _watchService.getHistory(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final videos = snapshot.data!;
          if (videos.isEmpty) {
            return const Center(
              child: Text(
                "No history yet.",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),

                // ---- Thumbnail ----
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    video.thumbnail,
                    width: 100,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(
                          width: 100,
                          height: 60,
                          color: Colors.grey.shade900,
                          child: const Icon(Icons.movie, color: Colors.white),
                        ),
                  ),
                ),

                // ---- Title ----
                title: Text(
                  video.title,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16),
                ),

                subtitle: Text(
                  video.category,
                  style: const TextStyle(color: Colors.white70),
                ),

                // ---- On tap → Resume ----
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VideoPlayerScreen(video: video),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
