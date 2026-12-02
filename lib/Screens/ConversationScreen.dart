import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:messageflow/Adapter/ChatAdapter.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    required this.name,
    required this.initials,
    required this.avatarColor,
    this.isGroup = false,
    this.peerUid,
    this.conversationId,
  });

  final String name;
  final String initials;
  final Color avatarColor;
  final bool isGroup;
  final String? peerUid;
  final String? conversationId;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  static const Color _blue = Color(0xFF1764B1);
  static const Color _background = Color(0xFFF1F7FC);

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatAdapter _chatAdapter = ChatAdapter();
  Stream<QuerySnapshot<Map<String, dynamic>>>? _messagesStream;
  bool _sending = false;

  final List<ChatMessage> _messages = [
    const ChatMessage(
      text: 'Hey! Are you free this afternoon?',
      time: '10:22 AM',
      isSent: false,
    ),
    const ChatMessage(
      text: 'Yes, what do you need?',
      time: '10:23 AM',
      isSent: true,
    ),
    const ChatMessage(
      text: 'Can you check the latest update?',
      time: '10:24 AM',
      isSent: false,
    ),
    const ChatMessage(
      text: 'Sure, I will review it and get back to you.',
      time: '10:25 AM',
      isSent: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final conversationId = widget.conversationId;
    if (conversationId != null) {
      _messagesStream = _chatAdapter.watchMessages(conversationId);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: widget.avatarColor,
              child: widget.isGroup
                  ? const Icon(Icons.groups_rounded, color: _blue, size: 21)
                  : Text(
                      widget.initials,
                      style: const TextStyle(
                        color: Color(0xFF394B5E),
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    widget.isGroup ? 'Group conversation' : 'Contact info',
                    style: const TextStyle(
                      color: Color(0xFFD6E8FA),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Video call',
            onPressed: () {},
            icon: const Icon(Icons.videocam_outlined),
          ),
          IconButton(
            tooltip: 'Call',
            onPressed: () {},
            icon: const Icon(Icons.call_outlined),
          ),
          PopupMenuButton<String>(
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'Contact info', child: Text('Contact info')),
              PopupMenuItem(value: 'Search messages', child: Text('Search messages')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessages()),
          _buildComposer(context),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    final stream = _messagesStream;
    if (stream == null) return _buildMessageList(_messages);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Could not load messages. Check that the latest Firestore rules are published.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF78889A), height: 1.4),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF1764B1)),
          );
        }

        final currentUid = FirebaseAuth.instance.currentUser?.uid;
        final messages = snapshot.data!.docs.map((document) {
          final data = document.data();
          final timestamp = data['createdAt'];
          final time = timestamp is Timestamp
              ? TimeOfDay.fromDateTime(timestamp.toDate()).format(context)
              : '';
          return ChatMessage(
            text: data['text'] as String? ?? '',
            time: time,
            isSent: data['senderUid'] == currentUid,
          );
        }).toList();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_scrollController.hasClients) return;
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        });
        return _buildMessageList(messages);
      },
    );
  }

  Widget _buildMessageList(List<ChatMessage> messages) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      itemCount: messages.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  child: Text(
                    'Today',
                    style: TextStyle(
                      color: Color(0xFF78889A),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return _buildMessageBubble(context, messages[index - 1]);
      },
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessage message) {
    final alignment = message.isSent ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor = message.isSent ? _blue : Colors.white;
    final textColor = message.isSent ? Colors.white : const Color(0xFF202637);
    final timeColor = message.isSent
        ? const Color(0xFFD6E8FA)
        : const Color(0xFF858BA0);

    return Align(
      alignment: alignment,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(13, 9, 11, 7),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isSent ? 16 : 4),
            bottomRight: Radius.circular(message.isSent ? 4 : 16),
          ),
          boxShadow: message.isSent
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                message.text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.time,
                  style: TextStyle(color: timeColor, fontSize: 10),
                ),
                if (message.isSent) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all_rounded,
                    color: Color(0xFFD6E8FA),
                    size: 15,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposer(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Emoji',
              onPressed: () {},
              icon: const Icon(Icons.emoji_emotions_outlined),
              color: const Color(0xFF626A83),
            ),
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Message',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            IconButton(
              tooltip: 'Attach file',
              onPressed: () {},
              icon: const Icon(Icons.attach_file_rounded),
              color: const Color(0xFF626A83),
            ),
            Material(
              color: _blue,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: _messageController.text.trim().isEmpty
                    ? 'Voice message'
                    : 'Send',
                onPressed: _sending || _messageController.text.trim().isEmpty
                    ? () {}
                    : _sendMessage,
                icon: _sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        _messageController.text.trim().isEmpty
                            ? Icons.mic_none_rounded
                            : Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _sending) return;

    final conversationId = widget.conversationId;
    if (conversationId != null) {
      setState(() => _sending = true);
      try {
        await _chatAdapter.sendMessage(
          conversationId: conversationId,
          text: text,
        );
        if (!mounted) return;
        _messageController.clear();
        setState(() {});
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not send this message. Try again.')),
        );
      } finally {
        if (mounted) setState(() => _sending = false);
      }
      return;
    }

    setState(() {
      _messages.add(
        ChatMessage(
          text: text,
          time: TimeOfDay.now().format(context),
          isSent: true,
        ),
      );
      _messageController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

}

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.time,
    required this.isSent,
  });

  final String text;
  final String time;
  final bool isSent;
}
