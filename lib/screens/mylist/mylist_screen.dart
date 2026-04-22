import 'package:flutter/material.dart';
import '../../services/watch_service.dart';
import '../../models/video_model.dart';
import '../video/video_player_screen.dart';

class MyListScreen extends StatelessWidget {
  MyListScreen({super.key});

  final _watchService = WatchService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("My List"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<VideoModel>>(
        stream: _watchService.getMyList(),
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
                "Your list is empty.",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];

              return ListTile(
                leading: Image.network(video.thumbnail,
                    width: 90,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.movie, color: Colors.white)),
                title: Text(video.title,
                    style: const TextStyle(color: Colors.white)),
                subtitle: Text(video.category,
                    style: const TextStyle(color: Colors.white70)),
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
