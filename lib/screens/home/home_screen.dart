import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/watch_service.dart';
import '../auth/login_screen.dart';
import '../../data/video_data.dart';
import '../../models/video_model.dart';
import '../video/video_player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WatchService _watchService = WatchService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "CloudMoV",
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () async {
                await AuthService().logout();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(context),

            const SizedBox(height: 10),

            // ---------------- CONTINUE WATCHING ----------------
            _continueWatching(),

            // ---------------- MY LIST ----------------
            _myList(),

            // ---------------- WATCH HISTORY ----------------
            _history(),

            // ---------------- TRENDING ----------------
            _buildCategoryRow(
              context,
              "Trending Now",
              [...VideoData.education, ...VideoData.news, ...VideoData.health]
                  .take(10)
                  .toList(),
            ),

            // ---------------- CATEGORY ROWS ----------------
            _buildCategoryRow(context, "Education", VideoData.education),
            _buildCategoryRow(context, "News", VideoData.news),
            _buildCategoryRow(context, "Health", VideoData.health),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // FEATURED BANNER
  // --------------------------------------------------------------------------
  Widget _buildBanner(BuildContext context) {
    final VideoModel featured = VideoData.education.first;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VideoPlayerScreen(video: featured),
          ),
        );
      },
      child: Container(
        height: 260,
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(featured.thumbnail),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          alignment: Alignment.bottomLeft,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withOpacity(0.9),
                Colors.transparent,
              ],
            ),
          ),
          child: Text(
            featured.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // CONTINUE WATCHING ROW
  // --------------------------------------------------------------------------
  Widget _continueWatching() {
    return StreamBuilder(
      stream: _watchService.getContinueWatching(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return Container();

        final videos = snapshot.data!;

        return _buildCategoryRow(context, "Continue Watching", videos);
      },
    );
  }

  // --------------------------------------------------------------------------
  // MY LIST ROW
  // --------------------------------------------------------------------------
  Widget _myList() {
    return StreamBuilder(
      stream: _watchService.getMyList(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return Container();

        final videos = snapshot.data!;

        return _buildCategoryRow(context, "My List ❤️", videos);
      },
    );
  }

  // --------------------------------------------------------------------------
  // HISTORY ROW
  // --------------------------------------------------------------------------
  Widget _history() {
    return StreamBuilder(
      stream: _watchService.getHistory(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return Container();

        final videos = snapshot.data!.take(10).toList();

        return _buildCategoryRow(context, "Recently Watched", videos);
      },
    );
  }

  // --------------------------------------------------------------------------
  // UNIVERSAL CATEGORY ROW WIDGET (Netflix style)
  // --------------------------------------------------------------------------
  Widget _buildCategoryRow(
      BuildContext context, String title, List<VideoModel> videos) {
    if (videos.isEmpty) return Container();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Horizontal List
        SizedBox(
          height: 170,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];

              return Padding(
                padding: const EdgeInsets.only(left: 14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VideoPlayerScreen(video: video),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 120,
                      height: 170,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        image: DecorationImage(
                          image: NetworkImage(video.thumbnail),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: video.thumbnail.isEmpty
                          ? const Center(
                              child: Icon(
                                Icons.movie,
                                color: Colors.white,
                                size: 40,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
