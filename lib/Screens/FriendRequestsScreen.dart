import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:messageflow/Adapter/FriendRequestAdapter.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  static const Color _blue = Color(0xFF1764B1);
  static const Color _background = Color(0xFFF1F7FC);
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
  final Set<String> _busyRequests = {};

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
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _requestAdapter.watchIncomingRequests(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Could not load friend requests. Check that Cloud Firestore is enabled and its rules are published.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF78889A), height: 1.4),
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: _blue));
          }

          final requests = snapshot.data!.docs;
          if (requests.isEmpty) {
            return const Center(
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
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            itemCount: requests.length,
            itemBuilder: (context, index) => _requestTile(requests[index]),
          );
        },
      ),
    );
  }

  Widget _requestTile(QueryDocumentSnapshot<Map<String, dynamic>> document) {
    final request = document.data();
    final name = (request['fromName'] as String? ?? 'Message Flow user').trim();
    final username = (request['fromUsername'] as String? ?? '').trim();
    final senderUid = request['fromUid'] as String? ?? document.id;
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.substring(0, 1).toUpperCase())
        .join();
    final color =
        _avatarColors[(senderUid.hashCode & 0x7fffffff) % _avatarColors.length];
    final busy = _busyRequests.contains(document.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minLeadingWidth: 0,
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color,
          child: Text(
            initials.isEmpty ? '?' : initials,
            style: const TextStyle(
              color: Color(0xFF394B5E),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: Color(0xFF202637),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            username.isEmpty ? 'Wants to be your friend' : '@' + username,
            style: const TextStyle(color: Color(0xFF858BA0), fontSize: 12),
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
              busy: busy,
              onPressed: () => _respond(document.id, accepted: false),
            ),
            const SizedBox(width: 10),
            _requestAction(
              icon: Icons.check_rounded,
              color: _blue,
              background: const Color(0xFFE5EEF7),
              tooltip: 'Accept request',
              busy: busy,
              onPressed: () => _respond(document.id, accepted: true),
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
    required bool busy,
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
          onTap: busy ? null : onPressed,
          child: SizedBox.square(
            dimension: 38,
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, color: color, size: 21),
          ),
        ),
      ),
    );
  }

  Future<void> _respond(String requestId, {required bool accepted}) async {
    if (!_busyRequests.add(requestId)) return;
    setState(() {});
    try {
      await _requestAdapter.respondToRequest(
        requestId: requestId,
        accepted: accepted,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accepted ? 'Friend request accepted.' : 'Friend request declined.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update this friend request.')),
      );
    } finally {
      if (mounted) setState(() => _busyRequests.remove(requestId));
    }
  }
}
