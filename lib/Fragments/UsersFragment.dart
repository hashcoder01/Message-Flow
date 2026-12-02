import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:messageflow/Adapter/UserProfileAdapter.dart';
import 'package:messageflow/Adapter/FriendRequestAdapter.dart';
import 'package:messageflow/Adapter/ChatAdapter.dart';
import 'package:messageflow/Models/UserContact.dart';
import 'package:messageflow/Screens/FriendRequestsScreen.dart';
import 'package:messageflow/Screens/ConversationScreen.dart';

class UsersFragment extends StatefulWidget {
  static const List<UserContact> sampleUsers = [
    UserContact(
      name: 'David Wayne',
      email: 'david.wayne@example.com',
      initials: 'DW',
      color: Color(0xFFE9C8B7),
    ),
    UserContact(
      name: 'Edward Davidson',
      email: 'edward.davidson@example.com',
      initials: 'ED',
      color: Color(0xFFD8E3C5),
    ),
    UserContact(
      name: 'Angela Kelly',
      email: 'angela.kelly@example.com',
      initials: 'AK',
      color: Color(0xFFE8D2D0),
    ),
    UserContact(
      name: 'Jean Dare',
      email: 'jean.dare@example.com',
      initials: 'JD',
      color: Color(0xFFD6E3E4),
    ),
    UserContact(
      name: 'Dennis Borer',
      email: 'dennis.borer@example.com',
      initials: 'DB',
      color: Color(0xFFE7DCCB),
    ),
    UserContact(
      name: 'Cayla Rath',
      email: 'cayla.rath@example.com',
      initials: 'CR',
      color: Color(0xFFD9D6E9),
    ),
    UserContact(
      name: 'Erin Turcotte',
      email: 'erin.turcotte@example.com',
      initials: 'ET',
      color: Color(0xFFE7D0BC),
    ),
    UserContact(
      name: 'Rodolfo Walter',
      email: 'rodolfo.walter@example.com',
      initials: 'RW',
      color: Color(0xFFD5E2D9),
    ),
  ];

  const UsersFragment({super.key, this.searchQuery = ''});
  final String searchQuery;
  @override
  State<UsersFragment> createState() => _UsersFragmentState();
}

class _UsersFragmentState extends State<UsersFragment> {
  static const Color _blue = Color(0xFF1764B1);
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
  final _requestAdapter = FriendRequestAdapter();
  final Set<String> _requestActionsInProgress = {};
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _usersStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>>
  _outgoingRequestsStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _friendshipsStream;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _usersStream = UserProfileAdapter().watchUsers();
    _outgoingRequestsStream = _requestAdapter.watchOutgoingRequests();
    _friendshipsStream = _requestAdapter.watchFriendships();
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.searchQuery.trim().toLowerCase();
    return Scaffold(
      backgroundColor: const Color(0xFFF1F7FC),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5EEF7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _tabButton('All Users', 0),
                        _tabButton('My Friends', 1),
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _openFriendRequests,
                  style: TextButton.styleFrom(
                    foregroundColor: _blue,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Requests',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _usersStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Could not load Firebase users. Check that Cloud Firestore is enabled and its rules allow signed-in users to read public profiles.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF858BA0),
                            height: 1.4,
                          ),
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData)
                    return const Center(
                      child: CircularProgressIndicator(color: _blue),
                    );

                  final currentUid = FirebaseAuth.instance.currentUser?.uid;
                  final users = snapshot.data!.docs.where((document) {
                    if (document.id == currentUid) return false;
                    final data = document.data();
                    final name = (data['displayName'] as String? ?? '').trim();
                    final username = (data['usernameLower'] as String? ?? '')
                        .trim();
                    if (username.isEmpty) return false;
                    if (query.isEmpty) return true;
                    return name.toLowerCase().contains(query) ||
                        username.contains(query);
                  }).toList();

                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _friendshipsStream,
                    builder: (context, friendshipSnapshot) {
                      if (friendshipSnapshot.hasError) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'Could not load your friends. Publish the latest Firestore rules and try again.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFF858BA0)),
                            ),
                          ),
                        );
                      }
                      if (!friendshipSnapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(color: _blue),
                        );
                      }

                      final currentUid = FirebaseAuth.instance.currentUser?.uid;
                      final friendUids = friendshipSnapshot.data!.docs.expand((
                        document,
                      ) {
                        final members = List<String>.from(
                          document.data()['memberUids'] as List? ?? const [],
                        );
                        return members.where((uid) => uid != currentUid);
                      }).toSet();
                      final matchingUsers = users.where((document) {
                        if (_selectedTab == 1 &&
                            !friendUids.contains(document.id)) {
                          return false;
                        }
                        return true;
                      }).toList();

                      if (_selectedTab == 1) {
                        if (matchingUsers.isEmpty) {
                          return const Center(
                            child: Text(
                              'Accepted friends will appear here.',
                              style: TextStyle(color: Color(0xFF858BA0)),
                            ),
                          );
                        }
                        return ListView.builder(
                          itemCount: matchingUsers.length,
                          itemBuilder: (context, index) {
                            final document = matchingUsers[index];
                            final data = document.data();
                            final name =
                                (data['displayName'] as String? ??
                                        'Message Flow user')
                                    .trim();
                            final username =
                                (data['username'] as String? ??
                                        data['usernameLower'] as String? ??
                                        '')
                                    .trim();
                            return _userTile(
                              document.id,
                              name,
                              username,
                              isFriend: true,
                              requestSent: false,
                              onTap: () => _openFriendChat(document.id, name),
                            );
                          },
                        );
                      }

                      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: _outgoingRequestsStream,
                        builder: (context, outgoingSnapshot) {
                          if (outgoingSnapshot.hasError) {
                            return const Center(
                              child: Text(
                                'Could not load your outgoing requests.',
                                style: TextStyle(color: Color(0xFF858BA0)),
                              ),
                            );
                          }
                          if (!outgoingSnapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(color: _blue),
                            );
                          }

                          final requestedUsers = outgoingSnapshot.data!.docs
                              .map(
                                (document) =>
                                    document.data()['toUid'] as String?,
                              )
                              .whereType<String>()
                              .toSet();
                          if (matchingUsers.isEmpty) {
                            return Center(
                              child: Text(
                                query.isEmpty
                                    ? 'No other users have joined yet'
                                    : 'No users found',
                                style: const TextStyle(
                                  color: Color(0xFF858BA0),
                                ),
                              ),
                            );
                          }

                          return ListView.builder(
                            itemCount: matchingUsers.length,
                            itemBuilder: (context, index) {
                              final document = matchingUsers[index];
                              final data = document.data();
                              final name =
                                  (data['displayName'] as String? ??
                                          'Message Flow user')
                                      .trim();
                              final username =
                                  (data['username'] as String? ??
                                          data['usernameLower'] as String? ??
                                          '')
                                      .trim();
                              final isFriend = friendUids.contains(document.id);
                              return _userTile(
                                document.id,
                                name,
                                username,
                                isFriend: isFriend,
                                requestSent:
                                    !isFriend &&
                                    requestedUsers.contains(document.id),
                                onTap: isFriend
                                    ? () => _openFriendChat(document.id, name)
                                    : null,
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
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
            label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF202B39)
                  : const Color(0xFF78889A),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _userTile(
    String uid,
    String name,
    String username, {
    required bool requestSent,
    required bool isFriend,
    VoidCallback? onTap,
  }) {
    final requestBusy = _requestActionsInProgress.contains(uid);
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.substring(0, 1).toUpperCase())
        .join();
    final color = _avatarColors[uid.hashCode.abs() % _avatarColors.length];

    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          leading: CircleAvatar(
            radius: 23,
            backgroundColor: color,
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: const TextStyle(
                color: Color(0xFF394B5E),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          title: Text(
            name,
            style: const TextStyle(
              color: Color(0xFF202637),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '@' + username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF858BA0), fontSize: 12),
            ),
          ),
          trailing: Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: Color(0xFFE5EEF7),
              shape: BoxShape.circle,
            ),
            child: isFriend
                ? IconButton(
                    tooltip: 'Open chat',
                    onPressed: onTap,
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: _blue,
                      size: 21,
                    ),
                  )
                : IconButton(
                    tooltip: requestSent
                        ? 'Cancel request'
                        : 'Send friend request',
                    onPressed: requestBusy
                        ? null
                        : () => _toggleFriendRequest(uid, requestSent),
                    icon: requestBusy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            requestSent
                                ? Icons.check_rounded
                                : Icons.person_add_alt_1_rounded,
                            color: _blue,
                            size: 22,
                          ),
                  ),
          ),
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

  Future<void> _openFriendChat(String uid, String name) async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null) return;
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.substring(0, 1).toUpperCase())
        .join();
    final color = _avatarColors[uid.hashCode.abs() % _avatarColors.length];

    try {
      final chats = ChatAdapter();
      final id = ChatAdapter.conversationId(currentUid, uid);
      await chats.ensureConversation(peerUid: uid, peerName: name);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => ConversationScreen(
            name: name,
            initials: initials.isEmpty ? '?' : initials,
            avatarColor: color,
            peerUid: uid,
            conversationId: id,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this chat. Try again.')),
      );
    }
  }

  Future<void> _toggleFriendRequest(String uid, bool requestSent) async {
    if (!_requestActionsInProgress.add(uid)) return;
    setState(() {});

    try {
      if (requestSent) {
        await _requestAdapter.cancelOutgoingRequest(toUid: uid);
      } else {
        await _requestAdapter.sendRequest(toUid: uid);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            requestSent ? 'Friend request cancelled.' : 'Friend request sent.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update this friend request.')),
      );
    } finally {
      if (mounted) setState(() => _requestActionsInProgress.remove(uid));
    }
  }

  void _openFriendRequests() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const FriendRequestsScreen(),
      ),
    );
  }
}
