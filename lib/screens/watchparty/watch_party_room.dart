import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/video_model.dart';
import '../../services/watch_party_service.dart';

class WatchPartyRoom extends StatefulWidget {
  final String roomId;
  final VideoModel video;
  final bool isHost;

  const WatchPartyRoom({
    super.key,
    required this.roomId,
    required this.video,
    required this.isHost,
  });

  @override
  State<WatchPartyRoom> createState() => _WatchPartyRoomState();
}

class _WatchPartyRoomState extends State<WatchPartyRoom> {
  late VideoPlayerController _controller;
  ChewieController? _chewie;

  final WatchPartyService _partyService = WatchPartyService();
  final TextEditingController _msgCtrl = TextEditingController();

  String username = "User";
  bool kicked = false;
  bool chatMuted = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _initPlayer();
    _listenPlayPause();
    _listenRoomEvents();
    _listenKickStatus();
  }

  Future<void> _loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    username = user?.email?.split("@").first ?? "User";
  }

  Future<void> _initPlayer() async {
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video.url),
    );

    await _controller.initialize();

    _chewie = ChewieController(
      videoPlayerController: _controller,
      autoPlay: false,
      looping: false,
      allowPlaybackSpeedChanging: true,
    );

    setState(() {});
  }

  // 🔥 PLAY/PAUSE SYNC LISTENER
  void _listenPlayPause() {
    _partyService.listenPlayPause(widget.roomId).listen((doc) {
      if (!doc.exists) return;

      final data = doc.data()!;
      final action = data["action"];

      if (!widget.isHost) {
        if (action == "play") _controller.play();
        if (action == "pause") _controller.pause();
      }
    });
  }

  // 🔥 ROOM EVENTS — END ROOM & MUTE/UNMUTE
  void _listenRoomEvents() {
    _partyService.listenRoomStatus(widget.roomId).listen((doc) {
      if (!doc.exists) return;

      final data = doc.data()!;

      if (data["isEnded"] == true) {
        Navigator.pop(context);
      }

      setState(() => chatMuted = data["isChatMuted"] ?? false);
    });
  }

  // 🔥 KICK LISTENER
  void _listenKickStatus() {
    _partyService.getMembers(widget.roomId).listen((snapshot) {
      final myUid = FirebaseAuth.instance.currentUser!.uid;

      bool exists = snapshot.docs.any((d) => d.id == myUid);

      if (!exists && !kicked) {
        kicked = true;
        Navigator.pop(context);
      }
    });
  }

  // 🔥 HOST SENDING PLAY/PAUSE
  void _sendSync(String action) {
    if (widget.isHost) {
      _partyService.sendPlayPause(widget.roomId, action);
    }
  }

  // ----------------------------------------------------------
  // MENU OPTIONS (Invite, Kick, Mute, End)
  // ----------------------------------------------------------
  void _openMenu() async {
    showModalBottomSheet(
      backgroundColor: Colors.grey.shade900,
      context: context,
      builder: (_) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.share, color: Colors.white),
              title: const Text("Invite Friend",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _showInviteDialog();
              },
            ),

            // Kick
            if (widget.isHost)
              ListTile(
                leading: const Icon(Icons.person_remove, color: Colors.white),
                title: const Text("Kick a User",
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _showKickDialog();
                },
              ),

            // Mute/Unmute Chat
            if (widget.isHost)
              ListTile(
                leading: Icon(
                  chatMuted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                ),
                title: Text(
                  chatMuted ? "Unmute Chat" : "Mute Chat",
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _partyService.muteChat(widget.roomId, !chatMuted);
                },
              ),

            // End Room
            if (widget.isHost)
              ListTile(
                leading: const Icon(Icons.stop_circle, color: Colors.red),
                title: const Text("End Room",
                    style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(context);
                  _partyService.endRoom(widget.roomId);
                },
              ),
          ],
        );
      },
    );
  }

  // Invite dialog
  void _showInviteDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title:
            const Text("Invite Code", style: TextStyle(color: Colors.white)),
        content: Text(
          widget.roomId,
          style: const TextStyle(
            color: Colors.redAccent,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Kick user dialog
  void _showKickDialog() async {
    final membersSnapshot =
        await _partyService.getMembers(widget.roomId).first;

    final members = membersSnapshot.docs.where(
      (d) => d.id != FirebaseAuth.instance.currentUser!.uid,
    );

    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No users to kick")),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title:
            const Text("Select User", style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: 300,
          height: 250,
          child: ListView(
            children: members.map((userDoc) {
              final data = userDoc.data();
              final emoji = data["emoji"] ?? "🙂";
              final name = data["name"] ?? "User";

              return ListTile(
                leading: Text(emoji, style: const TextStyle(fontSize: 22)),
                title: Text(name, style: const TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _partyService.kickUser(widget.roomId, userDoc.id);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // MAIN UI
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: Text("Room: ${widget.roomId}",
            style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            onPressed: _openMenu,
            icon: const Icon(Icons.more_vert, color: Colors.white),
          ),
        ],
      ),

      body: Column(
        children: [
          // ---------------- VIDEO PLAYER ----------------
          AspectRatio(
            aspectRatio: _controller.value.isInitialized
                ? _controller.value.aspectRatio
                : 16 / 9,
            child: _chewie == null
                ? const Center(child: CircularProgressIndicator())
                : Chewie(controller: _chewie!),
          ),

          // ---------------- HOST CONTROLS ----------------
          if (widget.isHost)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.play_arrow,
                      color: Colors.greenAccent, size: 32),
                  onPressed: () => _sendSync("play"),
                ),
                IconButton(
                  icon: const Icon(Icons.pause,
                      color: Colors.redAccent, size: 32),
                  onPressed: () => _sendSync("pause"),
                ),
              ],
            ),

          // ---------------- CHAT + MEMBERS ----------------
          Expanded(
            child: Row(
              children: [
                // CHAT WINDOW
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Expanded(
                        child: StreamBuilder(
                          stream:
                              _partyService.getMessages(widget.roomId),
                          builder: (context, snap) {
                            if (!snap.hasData) return const SizedBox();

                            final docs = snap.data!.docs;

                            return ListView.builder(
                              padding: const EdgeInsets.all(10),
                              itemCount: docs.length,
                              itemBuilder: (context, index) {
                                final msg = docs[index].data();
                                final isMe =
                                    msg["uid"] ==
                                        FirebaseAuth.instance
                                            .currentUser!.uid;

                                final time = (msg["timestamp"] as Timestamp?)
                                        ?.toDate() ??
                                    DateTime.now();

                                return Align(
                                  alignment: isMe
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 5),
                                    decoration: BoxDecoration(
                                      color: isMe
                                          ? Colors.redAccent
                                          : Colors.grey.shade800,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          msg["name"],
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12),
                                        ),
                                        Text(
                                          msg["text"],
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          "${time.hour}:${time.minute.toString().padLeft(2, '0')}",
                                          style: const TextStyle(
                                              color: Colors.white54,
                                              fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),

                      // Chat Input
                      if (!chatMuted)
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _msgCtrl,
                                style:
                                    const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: "Message...",
                                  hintStyle: TextStyle(
                                      color: Colors.white70),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Colors.white24),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.send,
                                  color: Colors.redAccent),
                              onPressed: () {
                                if (_msgCtrl.text.trim().isNotEmpty) {
                                  _partyService.sendMessage(
                                    widget.roomId,
                                    username,
                                    _msgCtrl.text.trim(),
                                  );
                                  _msgCtrl.clear();
                                }
                              },
                            ),
                          ],
                        ),

                      if (chatMuted)
                        const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            "Chat is muted by host",
                            style: TextStyle(
                                color: Colors.redAccent, fontSize: 14),
                          ),
                        ),
                    ],
                  ),
                ),

                // ---------------- MEMBERS PANEL ----------------
                Container(
                  width: 150,
                  color: Colors.grey.shade900,
                  child: StreamBuilder(
                    stream:
                        _partyService.getMembers(widget.roomId),
                    builder: (context, snap) {
                      if (!snap.hasData) return const SizedBox();

                      final docs = snap.data!.docs;

                      return ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = docs[index].data();
                          final emoji = data["emoji"] ?? "🙂";
                          final name =
                              data["name"]?.split("@").first ?? "User";
                          final joined =
                              (data["joinedAt"] as Timestamp?)
                                      ?.toDate() ??
                                  DateTime.now();

                          final isHostUser =
                              data["isHost"] == true ? " 👑" : "";

                          return Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8),
                            child: Row(
                              children: [
                                Text(emoji, style:
                                    const TextStyle(fontSize: 26)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "$name$isHostUser",
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight:
                                                FontWeight.bold),
                                      ),
                                      Text(
                                        _timeAgo(joined),
                                        style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper — time ago
  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);

    if (diff.inSeconds < 60) return "${diff.inSeconds}s ago";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";

    return "${diff.inDays}d ago";
  }
}
