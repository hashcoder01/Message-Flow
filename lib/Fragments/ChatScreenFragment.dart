import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:messageflow/Adapter/ChatAdapter.dart';
import 'package:messageflow/Models/ChatConversation.dart';
import 'package:messageflow/Screens/ConversationScreen.dart';

class ChatScreenFragment extends StatefulWidget {
  const ChatScreenFragment({
    super.key,
    this.searchQuery = '',
    this.initialTab = 0,
    this.createdGroups = const [],
    this.onTabChanged,
  });

  final String searchQuery;
  final int initialTab;
  final List<ChatConversation> createdGroups;
  final ValueChanged<int>? onTabChanged;

  @override
  State<ChatScreenFragment> createState() => _ChatScreenFragmentState();
}

class _ChatScreenFragmentState extends State<ChatScreenFragment> {
  late int _selectedTab;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _conversationsStream;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _conversationsStream = ChatAdapter().watchConversations();
  }

  @override
  void didUpdateWidget(covariant ChatScreenFragment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedTab = widget.initialTab;
    }
  }

  static const List<ChatConversation> _groups = [
    ChatConversation(
      name: 'AI Experience',
      message: 'Great, thanks so much! 👋',
      time: '09:05',
      date: 'Today',
      unread: 12,
      initials: 'AI',
      color: Color(0xFFD9E7F7),
      isGroup: true,
    ),
    ChatConversation(
      name: 'My charity group',
      message: 'Appreciate it! See you soon! 🚀',
      time: '08:30',
      date: '08/05',
      unread: 1,
      initials: 'MC',
      color: Color(0xFFE8D9C8),
      isGroup: true,
    ),
    ChatConversation(
      name: '🎮 Game 🎮',
      message: 'Hooray! 🎉',
      time: '20:10',
      date: '05/05',
      unread: 0,
      initials: '🎮',
      color: Color(0xFFE4D8F3),
      isGroup: true,
    ),
    ChatConversation(
      name: 'Delivery',
      message: 'Your order has been successfully delivered',
      time: '17:02',
      date: '05/05',
      unread: 0,
      initials: 'DL',
      color: Color(0xFFD9E9E3),
      isGroup: true,
    ),
    ChatConversation(
      name: 'Sky-diving Lion Team',
      message: 'See you soon!',
      time: '12:15',
      date: '05/05',
      unread: 0,
      initials: 'SL',
      color: Color(0xFFF0DDC7),
      isGroup: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final query = widget.searchQuery.trim().toLowerCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7FC),
      body: Column(
        children: [
          const SizedBox(height: 12),
          _buildConversationSwitcher(),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: _selectedTab == 0
                  ? _buildChatList(query)
                  : _buildGroupList(query),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatList(String query) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _conversationsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Could not load your chats. Publish the latest Firestore rules and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF7C8795), height: 1.4),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF1764B1)),
          );
        }

        final conversations = snapshot.data!.docs
            .map(_conversationFromDocument)
            .where((conversation) {
              return conversation.name.toLowerCase().contains(query) ||
                  conversation.message.toLowerCase().contains(query);
            })
            .toList()
          ..sort((first, second) {
            return (second.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(
              first.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
          });

        if (conversations.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                query.isEmpty
                    ? 'No chats yet. Open an accepted friend to start chatting.'
                    : 'No conversations found',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF7C8795)),
              ),
            ),
          );
        }
        return _buildConversationList(conversations);
      },
    );
  }

  ChatConversation _conversationFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final memberUids = List<String>.from(data['memberUids'] as List? ?? const []);
    final peerUid = memberUids.firstWhere(
      (uid) => uid != currentUid,
      orElse: () => '',
    );
    final names = Map<String, dynamic>.from(data['memberNames'] as Map? ?? const {});
    final name = (names[peerUid] as String? ?? 'Message Flow user').trim();
    final timestamp = data['lastMessageAt'];
    final lastMessageAt = timestamp is Timestamp ? timestamp.toDate() : null;
    final message = (data['lastMessage'] as String? ?? '').trim();
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.substring(0, 1).toUpperCase())
        .join();
    return ChatConversation(
      name: name,
      message: message.isEmpty ? 'Start a conversation' : message,
      time: lastMessageAt == null
          ? ''
          : TimeOfDay.fromDateTime(lastMessageAt).format(context),
      date: lastMessageAt == null
          ? ''
          : DateUtils.isSameDay(lastMessageAt, DateTime.now())
          ? 'Today'
          : '${lastMessageAt.day.toString().padLeft(2, '0')}/${lastMessageAt.month.toString().padLeft(2, '0')}',
      unread: 0,
      initials: initials.isEmpty ? '?' : initials,
      color: _avatarColors[peerUid.hashCode.abs() % _avatarColors.length],
      conversationId: document.id,
      peerUid: peerUid,
      lastMessageAt: lastMessageAt,
    );
  }

  static const List<Color> _avatarColors = [
    Color(0xFFE9C8B7),
    Color(0xFFD8E3C5),
    Color(0xFFE8D2D0),
    Color(0xFFD6E3E4),
    Color(0xFFE7DCCB),
    Color(0xFFD9D6E9),
    Color(0xFFE7D0BC),
    Color(0xFFD5E2D9),
  ];

  Widget _buildGroupList(String query) {
    final conversations = [..._groups, ...widget.createdGroups].where((item) {
      return item.name.toLowerCase().contains(query) ||
          item.message.toLowerCase().contains(query);
    }).toList();
    if (conversations.isEmpty) {
      return const Center(
        child: Text(
          'No conversations found',
          style: TextStyle(color: Color(0xFF7C8795)),
        ),
      );
    }
    return _buildConversationList(conversations);
  }

  Widget _buildConversationList(List<ChatConversation> conversations) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: conversations.length,
      itemBuilder: (context, index) {
        return _buildConversationTile(context, conversations[index]);
      },
    );
  }

  Widget _buildConversationSwitcher() {
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE5EEF7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _switcherButton('Chats', 0),
          _switcherButton('Groups', 1),
        ],
      ),
    );
  }

  Widget _switcherButton(String title, int index) {
    final selected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: () {
          setState(() => _selectedTab = index);
          widget.onTabChanged?.call(index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF202B39)
                  : const Color(0xFF78889A),
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConversationTile(
    BuildContext context,
    ChatConversation conversation,
  ) {
    return Column(
      children: [
        ListTile(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => ConversationScreen(
                  name: conversation.name,
                  initials: conversation.initials,
                  avatarColor: conversation.color,
                  isGroup: conversation.isGroup,
                  peerUid: conversation.peerUid,
                  conversationId: conversation.conversationId,
                ),
              ),
            );
          },
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          minLeadingWidth: 0,
          minVerticalPadding: 8,
          leading: CircleAvatar(
            radius: 22,
            backgroundColor: conversation.color,
            child: conversation.isGroup
                ? const Icon(
                    Icons.groups_rounded,
                    color: Color(0xFF1764B1),
                    size: 22,
                  )
                : Text(
                    conversation.initials,
                    style: const TextStyle(
                      color: Color(0xFF394B5E),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          title: Text(
            conversation.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF202637),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              conversation.message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF858BA0), fontSize: 11),
            ),
          ),
          trailing: _conversationMeta(conversation),
        ),
        const Divider(
          height: 1,
          indent: 72,
          endIndent: 12,
          color: Color(0xFFF0F2F5),
        ),
      ],
    );
  }

  Widget _conversationMeta(ChatConversation conversation) {
    return SizedBox(
      width: 56,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            conversation.time,
            style: const TextStyle(color: Color(0xFF53657A), fontSize: 9),
          ),
          const SizedBox(height: 3),
          Text(
            conversation.date,
            style: const TextStyle(color: Color(0xFF8792A0), fontSize: 8),
          ),
          if (conversation.unread > 0) ...[
            const SizedBox(height: 4),
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF2AA7EB),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${conversation.unread}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
