import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/services.dart';

import '../../models/video_model.dart';
import '../../services/watch_service.dart';
import '../../services/watch_party_service.dart';
import '../watchparty/watch_party_room.dart';

class VideoPlayerScreen extends StatefulWidget {
  final VideoModel video;
  const VideoPlayerScreen({super.key, required this.video});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _controller;
  ChewieController? _chewie;

  final WatchService _watchService = WatchService();
  final WatchPartyService _partyService = WatchPartyService();

  bool _isError = false;
  bool _isLoading = true;
  bool isInMyList = false;
  bool _controlsVisible = true;
  bool _isLocked = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _forceLandscape();
    _loadMyListStatus();
    _initializePlayer();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _chewie?.dispose();
    _hideTimer?.cancel();
    _resetOrientation();
    super.dispose();
  }

  void _forceLandscape() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _resetOrientation() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  Future<void> _loadMyListStatus() async {
    try {
      final myList = await _watchService.getMyList().first;
      if (!mounted) return;
      setState(() {
        isInMyList = myList.any((v) => v.title == widget.video.title);
      });
    } catch (_) {}
  }

  Future<void> _initializePlayer() async {
    setState(() {
      _isLoading = true;
      _isError = false;
    });

    try {
      final safeUrl = Uri.encodeFull(widget.video.url);

      _controller = VideoPlayerController.network(
        safeUrl,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );

      await _controller!.initialize();

      // Restore last watched position
      try {
        final saved = await _watchService.getSavedPosition(widget.video.title);
        if (saved > 0) _controller!.seekTo(Duration(seconds: saved));
      } catch (_) {}

      _controller!.addListener(() {
        if (_controller!.value.isInitialized &&
            _controller!.value.position.inSeconds % 5 == 0) {
          _watchService.saveProgress(widget.video, _controller!.value.position);
        }
      });

      _chewie = ChewieController(
        videoPlayerController: _controller!,
        autoPlay: true,
        looping: false,
        showControls: false,
        allowFullScreen: true,
        allowMuting: true,
        allowedScreenSleep: false,
        showOptions: false,
      );

      try {
        await _watchService.saveToHistory(widget.video);
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isError = false;
      });
    } catch (e) {
      print("Video init error: $e");
      if (!mounted) return;
      setState(() {
        _isError = true;
        _isLoading = false;
      });
    }
  }

  void _toggleControls() {
    if (_isLocked) return;
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _startHideTimer();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (!_isLocked) setState(() => _controlsVisible = false);
    });
  }

  void _seekForward() {
    if (_controller == null) return;
    _controller!.seekTo(_controller!.value.position + const Duration(seconds: 10));
  }

  void _seekBackward() {
    if (_controller == null) return;
    _controller!.seekTo(_controller!.value.position - const Duration(seconds: 10));
  }

  Future<void> _startWatchParty() async {
    try {
      final roomId = await _partyService.createRoom(widget.video);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WatchPartyRoom(
            roomId: roomId,
            video: widget.video,
            isHost: true,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to start Watch Party")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        onDoubleTapDown: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.localPosition.dx < width * 0.4) _seekBackward();
          if (details.localPosition.dx > width * 0.6) _seekForward();
        },
        child: Stack(
          children: [
            Center(
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : _isError
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Failed to load video",
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _initializePlayer,
                              child: const Text("Retry"),
                            ),
                          ],
                        )
                      : Chewie(controller: _chewie!),
            ),
            if (_isLocked)
              Positioned(
                top: 20,
                right: 20,
                child: IconButton(
                  icon: const Icon(Icons.lock_open, color: Colors.white, size: 30),
                  onPressed: () => setState(() => _isLocked = false),
                ),
              ),
            if (!_isLocked && _controlsVisible && !_isLoading && !_isError)
              _buildControls(context),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    final isPlaying = _controller?.value.isPlaying ?? false;
    final position = _controller?.value.position ?? Duration.zero;
    final duration = _controller?.value.duration ?? Duration.zero;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
                  onPressed: () => Navigator.pop(context),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        isInMyList ? Icons.favorite : Icons.favorite_border,
                        color: isInMyList ? Colors.redAccent : Colors.white,
                        size: 26,
                      ),
                      onPressed: () async {
                        await _watchService.toggleMyList(widget.video);
                        if (!mounted) return;
                        setState(() => isInMyList = !isInMyList);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.group, color: Colors.white, size: 26),
                      onPressed: _startWatchParty,
                    ),
                    IconButton(
                      icon: const Icon(Icons.lock, color: Colors.white, size: 26),
                      onPressed: () => setState(() => _isLocked = true),
                    ),
                  ],
                ),
              ],
            ),
            // Play/Pause
            IconButton(
              icon: Icon(
                isPlaying ? Icons.pause_circle : Icons.play_circle,
                color: Colors.white,
                size: 60,
              ),
              onPressed: () {
                if (_controller == null) return;
                isPlaying ? _controller!.pause() : _controller!.play();
                _startHideTimer();
              },
            ),
            // Bottom Slider
            Column(
              children: [
                Slider(
                  activeColor: Colors.redAccent,
                  inactiveColor: Colors.white54,
                  value: position.inSeconds.toDouble(),
                  max: duration.inSeconds > 0 ? duration.inSeconds.toDouble() : 1.0,
                  onChanged: (v) => _controller?.seekTo(Duration(seconds: v.toInt())),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatTime(position),
                          style: const TextStyle(color: Colors.white)),
                      Text(_formatTime(duration),
                          style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}";
  }
}
