import 'package:flutter/material.dart';
import 'package:messageflow/Screens/ConversationScreen.dart';

class ChatScreenFragment extends StatefulWidget {
  const ChatScreenFragment({
    super.key,
    this.searchQuery = '',
  });

  final String searchQuery;

  @override
  State<ChatScreenFragment> createState() => _ChatScreenFragmentState();
}

class _ChatScreenFragmentState extends State<ChatScreenFragment> {
  int _selectedTab = 0;

  static const List<ChatConversation> _chats = [
    ChatConversation(
      name: 'David Wayne',
      message: 'Thanks a bunch! Have a great day! 😊',
      time: '10:25',
      date: 'Today',
      unread: 5,
      initials: 'DW',
      color: Color(0xFFE9C8B7),
    ),
    ChatConversation(
      name: 'Edward Davidson',
      message: 'Great, thanks so much! 👋',
      time: '22:20',
      date: '09/05',
      unread: 12,
      initials: 'ED',
      color: Color(0xFFD8E3C5),
    ),
    ChatConversation(
      name: 'Angela Kelly',
      message: 'Appreciate it! See you soon! 🚀',
      time: '10:45',
      date: '08/05',
      unread: 1,
      initials: 'AK',
      color: Color(0xFFE8D2D0),
    ),
    ChatConversation(
      name: 'Jean Dare',
      message: 'Hooray! 🎉',
      time: '20:10',
      date: '05/05',
      unread: 0,
      initials: 'JD',
      color: Color(0xFFD6E3E4),
    ),
    ChatConversation(
      name: 'Dennis Borer',
      message: 'Your order has been successfully delivered',
      time: '17:02',
      date: '05/05',
      unread: 0,
      initials: 'DB',
      color: Color(0xFFE7DCCB),
    ),
    ChatConversation(
      name: 'Cayla Rath',
      message: 'See you soon!',
      time: '11:20',
      date: '05/05',
      unread: 0,
      initials: 'CR',
      color: Color(0xFFD9D6E9),
    ),
    ChatConversation(
      name: 'Erin Turcotte',
      message: "I'm ready to drop off your delivery 👍",
      time: '19:35',
      date: '02/05',
      unread: 0,
      initials: 'ET',
      color: Color(0xFFE7D0BC),
    ),
    ChatConversation(
      name: 'Rodolfo Walter',
      message: 'Appreciate it! Hope you enjoy it!',
      time: '07:55',
      date: '01/05',
      unread: 0,
      initials: 'RW',
      color: Color(0xFFD5E2D9),
    ),
  ];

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
    final source = _selectedTab == 0 ? _chats : _groups;
    final query = widget.searchQuery.trim().toLowerCase();
    final conversations = source.where((conversation) {
      return conversation.name.toLowerCase().contains(query) ||
          conversation.message.toLowerCase().contains(query);
    }).toList();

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
              child: conversations.isEmpty
                  ? const Center(
                      child: Text(
                        'No conversations found',
                        style: TextStyle(color: Color(0xFF7C8795)),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: conversations.length,
                      itemBuilder: (context, index) {
                        return _buildConversationTile(
                          context,
                          conversations[index],
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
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
        onTap: () => setState(() => _selectedTab = index),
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
              style: const TextStyle(
                color: Color(0xFF858BA0),
                fontSize: 11,
              ),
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
            style: const TextStyle(
              color: Color(0xFF53657A),
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            conversation.date,
            style: const TextStyle(
              color: Color(0xFF8792A0),
              fontSize: 8,
            ),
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

class ChatConversation {
  const ChatConversation({
    required this.name,
    required this.message,
    required this.time,
    required this.date,
    required this.unread,
    required this.initials,
    required this.color,
    this.isGroup = false,
  });

  final String name;
  final String message;
  final String time;
  final String date;
  final int unread;
  final String initials;
  final Color color;
  final bool isGroup;
}
