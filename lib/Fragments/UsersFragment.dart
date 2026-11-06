import 'package:flutter/material.dart';
import 'package:messageflow/Screens/FriendRequestsScreen.dart';

class UsersFragment extends StatefulWidget {
  const UsersFragment({
    super.key,
    this.searchQuery = '',
  });

  final String searchQuery;

  @override
  State<UsersFragment> createState() => _UsersFragmentState();
}

class _UsersFragmentState extends State<UsersFragment> {
  static const Color _blue = Color(0xFF1764B1);

  final Set<String> _requestedUsers = {};

  static const List<UserContact> _users = [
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

  @override
  Widget build(BuildContext context) {
    final query = widget.searchQuery.trim().toLowerCase();
    final users = _users
        .where(
          (user) =>
              user.name.toLowerCase().contains(query) ||
              user.email.toLowerCase().contains(query),
        )
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7FC),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 14, 8),
            child: Row(
              children: [
                const Text(
                  'All users',
                  style: TextStyle(
                    color: Color(0xFF202637),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _openFriendRequests,
                  style: TextButton.styleFrom(
                    foregroundColor: _blue,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Request',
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
              child: users.isEmpty
                  ? const Center(
                      child: Text(
                        'No users found',
                        style: TextStyle(color: Color(0xFF858BA0)),
                      ),
                    )
                  : ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        return _userTile(users[index]);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _userTile(UserContact user) {
    final requestSent = _requestedUsers.contains(user.name);

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: CircleAvatar(
            radius: 23,
            backgroundColor: user.color,
            child: Text(
              user.initials,
              style: const TextStyle(
                color: Color(0xFF394B5E),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          title: Text(
            user.name,
            style: const TextStyle(
              color: Color(0xFF202637),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              user.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF858BA0),
                fontSize: 12,
              ),
            ),
          ),
          trailing: Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: Color(0xFFE5EEF7),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              tooltip: requestSent ? 'Cancel request' : 'Send friend request',
              onPressed: () {
                setState(() {
                  if (requestSent) {
                    _requestedUsers.remove(user.name);
                  } else {
                    _requestedUsers.add(user.name);
                  }
                });
              },
              icon: Icon(
                requestSent ? Icons.check_rounded : Icons.person_add_alt_1_rounded,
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

  void _openFriendRequests() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const FriendRequestsScreen(),
      ),
    );
  }
}

class UserContact {
  const UserContact({
    required this.name,
    required this.email,
    required this.initials,
    required this.color,
  });

  final String name;
  final String email;
  final String initials;
  final Color color;
}
