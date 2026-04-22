import 'package:flutter/material.dart';
import '../../services/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryChatScreen extends StatefulWidget {
  final String category;

  const CategoryChatScreen({super.key, required this.category});

  @override
  State<CategoryChatScreen> createState() => _CategoryChatScreenState();
}

class _CategoryChatScreenState extends State<CategoryChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String userName = "User";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    setState(() {
      userName = user?.email?.split('@').first ?? "User";
    });
  }

  // Scroll to bottom when new messages arrive
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  String _formatTimestamp(Timestamp ts) {
    final dt = ts.toDate();
    final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? "PM" : "AM";
    return "$hour:$min $ampm";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("${widget.category.toUpperCase()} CHAT",
            style: const TextStyle(color: Colors.white)),
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _chatService.getMessages(widget.category),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                final docs = snapshot.data!.docs;

                _scrollToBottom();

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final msg = docs[index].data();
                    final isMe = msg["uid"] ==
                        FirebaseAuth.instance.currentUser!.uid;

                    return _chatBubble(
                      name: msg["name"] ?? "User",
                      text: msg["text"],
                      timestamp: msg["timestamp"],
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),

          // ------------------- MESSAGE INPUT -------------------
          _messageInput(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // CHAT BUBBLE UI
  // ---------------------------------------------------------------
  Widget _chatBubble({
    required String name,
    required String text,
    required Timestamp timestamp,
    required bool isMe,
  }) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMe ? Colors.redAccent : Colors.grey[850],
          borderRadius: BorderRadius.circular(12),
        ),

        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 3),

            Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),

            const SizedBox(height: 4),

            Text(
              _formatTimestamp(timestamp),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // MESSAGE INPUT BOX
  // ---------------------------------------------------------------
  Widget _messageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.black,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Type a message...",
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                filled: true,
                fillColor: Colors.grey.shade900,
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(14),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Colors.redAccent),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),

          IconButton(
            icon: const Icon(Icons.send, color: Colors.redAccent),
            onPressed: () {
              if (_messageCtrl.text.trim().isNotEmpty) {
                _chatService.sendMessage(
                    widget.category, userName, _messageCtrl.text.trim());
                _messageCtrl.clear();
                _scrollToBottom();
              }
            },
          )
        ],
      ),
    );
  }
}
