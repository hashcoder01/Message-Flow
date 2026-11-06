import 'package:flutter/material.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  static const Color _blue = Color(0xFF1764B1);
  static const Color _background = Color(0xFFF1F7FC);

  final List<FriendRequest> _requests = [
    const FriendRequest(
      name: 'Adeel',
      initials: 'A',
      color: Color(0xFFABA1B5),
    ),
    const FriendRequest(
      name: 'Danil',
      initials: 'D',
      color: Color(0xFFA7C5B3),
    ),
    const FriendRequest(
      name: 'Yousaf',
      initials: 'Y',
      color: Color(0x0faa8585),
    ),

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Friend Requests'),
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: _requests.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_add_alt_1_outlined,
                    color: Color(0xFF9AB7D2),
                    size: 48,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No pending requests',
                    style: TextStyle(color: Color(0xFF78889A)),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
              itemCount: _requests.length,
              itemBuilder: (context, index) {
                final request = _requests[index];
                return _requestTile(request, index);
              },
            ),
    );
  }

  Widget _requestTile(FriendRequest request, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minLeadingWidth: 0,
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: request.color,
          child: Text(
            request.initials,
            style: const TextStyle(
              color: Color(0xFF394B5E),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          request.name,
          style: const TextStyle(
            color: Color(0xFF202637),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text(
            'Wants to be your friend',
            style: TextStyle(color: Color(0xFF858BA0), fontSize: 12),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [

            _requestAction(
              icon: Icons.close_rounded,
              color: const Color(0xFFE34E65),
              background: const Color(0xFFFFEEF0),
              tooltip: 'Decline request',
              onPressed: () => _removeRequest(index),
            ),
            const SizedBox(width: 10),

            _requestAction(
              icon: Icons.check_rounded,
              color: _blue,
              background: const Color(0xFFE5EEF7),
              tooltip: 'Accept request',
              onPressed: () => _removeRequest(index),
            ),


          ],
        ),
      ),
    );
  }

  Widget _requestAction({
    required IconData icon,
    required Color color,
    required Color background,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 38,
            child: Icon(icon, color: color, size: 21),
          ),
        ),
      ),
    );
  }

  void _removeRequest(int index) {
    setState(() => _requests.removeAt(index));
  }
}

class FriendRequest {
  const FriendRequest({
    required this.name,
    required this.initials,
    required this.color,
  });

  final String name;
  final String initials;
  final Color color;
}
