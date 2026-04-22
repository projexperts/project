import 'package:flutter/material.dart';
import '../../services/watch_party_service.dart';
import '../../models/video_model.dart';
import 'video_player_screen.dart';

class WatchPartyHomeScreen extends StatefulWidget {
  final VideoModel video;
  const WatchPartyHomeScreen({super.key, required this.video});

  @override
  State<WatchPartyHomeScreen> createState() => _WatchPartyHomeScreenState();
}

class _WatchPartyHomeScreenState extends State<WatchPartyHomeScreen> {
  final WatchPartyService _partyService = WatchPartyService();
  final TextEditingController _roomIdCtrl = TextEditingController();
  bool loadingJoin = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: const Text("Watch Party", style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Start a new Watch Party or join with a Room ID",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.group_add),
              label: const Text("Start New Watch Party"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              ),
              onPressed: () async {
                try {
                  final roomId = await _partyService.createRoom(widget.video);
                  if (!mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VideoPlayerScreen(
                        video: widget.video,
                        watchPartyMode: true,
                        roomId: roomId,
                        isHost: true,
                      ),
                    ),
                  );
                } catch (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Failed to start Watch Party")));
                }
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _roomIdCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Enter Room ID to Join",
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white12,
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.white30),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.redAccent),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 50),
              ),
              onPressed: () async {
                final id = _roomIdCtrl.text.trim();
                if (id.isEmpty) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text("Enter a Room ID")));
                  return;
                }
                setState(() => loadingJoin = true);
                final roomData = await _partyService.joinRoom(id);
                setState(() => loadingJoin = false);
                if (roomData != null) {
                  final videoMap = roomData["video"];
                  if (!mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VideoPlayerScreen(
                        video: VideoModel.fromMap(videoMap),
                        watchPartyMode: true,
                        roomId: id,
                        isHost: false,
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text("Room not found")));
                }
              },
              child: loadingJoin
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Join Room", style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
