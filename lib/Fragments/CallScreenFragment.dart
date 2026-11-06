import 'package:flutter/material.dart';

class CallScreenFragment extends StatelessWidget {
  const CallScreenFragment({
    super.key,
    this.searchQuery = '',
  });

  final String searchQuery;

  static const Color _background = Color(0xFFF1F7FC);
  static const Color _surface = Colors.white;
  static const Color _primaryText = Color(0xFF202637);
  static const Color _secondaryText = Color(0xFF858BA0);
  static const Color _blue = Color(0xFF1764B1);
  static const Color _incomingColor = Color(0xFF20A96B);
  static const Color _missedColor = Color(0xFFE34E65);

  static const List<RecentCall> _recentCalls = [
    RecentCall(
      name: 'David Wayne',
      initials: 'DW',
      time: 'Today, 10:25 AM',
      direction: CallDirection.outgoing,
      avatarColor: Color(0xFF725548),
    ),
    RecentCall(
      name: 'Angela Kelly',
      initials: 'AK',
      time: 'Yesterday, 8:40 PM',
      direction: CallDirection.incoming,
      avatarColor: Color(0xFF7A5158),
    ),
    RecentCall(
      name: 'Edward Davidson',
      initials: 'ED',
      time: 'Yesterday, 6:15 PM',
      direction: CallDirection.missed,
      avatarColor: Color(0xFF4D6871),
    ),
    RecentCall(
      name: 'Jean Dare',
      initials: 'JD',
      time: 'Monday, 4:32 PM',
      direction: CallDirection.outgoing,
      avatarColor: Color(0xFF6C6448),
    ),
    RecentCall(
      name: 'Dennis Borer',
      initials: 'DB',
      time: 'Monday, 1:08 PM',
      direction: CallDirection.incoming,
      avatarColor: Color(0xFF4F6353),
    ),
    RecentCall(
      name: 'Cayla Rath',
      initials: 'CR',
      time: 'Sunday, 11:20 AM',
      direction: CallDirection.missed,
      avatarColor: Color(0xFF605071),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim().toLowerCase();
    final calls = _recentCalls
        .where((call) => call.name.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      backgroundColor: _background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                _quickAction(
                  icon: Icons.call_outlined,
                  label: 'Call',
                ),
                _quickAction(
                  icon: Icons.calendar_month_outlined,
                  label: 'Schedule',
                ),
                _quickAction(
                  icon: Icons.dialpad_rounded,
                  label: 'Keypad',
                ),
                _quickAction(
                  icon: Icons.favorite_border_rounded,
                  label: 'Favorites',
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 34, 20, 10),
            child: Text(
              'Recent',
              style: TextStyle(
                color: _primaryText,
                fontSize: 23,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: calls.isEmpty
                  ? const Center(
                      child: Text(
                        'No recent calls found',
                        style: TextStyle(color: _secondaryText),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: calls.length,
                      itemBuilder: (context, index) {
                        return _callTile(calls[index]);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              color: Color(0xFFE5EEF7),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: _blue, size: 27),
          ),
          const SizedBox(height: 9),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _secondaryText, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _callTile(RecentCall call) {
    final missed = call.direction == CallDirection.missed;
    final arrowIcon = switch (call.direction) {
      CallDirection.outgoing => Icons.call_made_rounded,
      CallDirection.incoming => Icons.call_received_rounded,
      CallDirection.missed => Icons.call_missed_rounded,
    };
    final arrowColor = missed ? _missedColor : _incomingColor;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          minLeadingWidth: 0,
          leading: CircleAvatar(
            radius: 27,
            backgroundColor: call.avatarColor,
            child: Text(
              call.initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          title: Text(
            call.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: missed ? _missedColor : _primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(
              children: [
                Icon(arrowIcon, color: arrowColor, size: 19),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    call.time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          trailing: IconButton(
            tooltip: 'Call ${call.name}',
            onPressed: () {},
            icon: const Icon(Icons.call_outlined, color: _blue),
          ),
        ),
        const Divider(
          height: 1,
          indent: 84,
          endIndent: 18,
          color: Color(0xFFF0F2F5),
        ),
      ],
    );
  }

}

enum CallDirection { incoming, outgoing, missed }

class RecentCall {
  const RecentCall({
    required this.name,
    required this.initials,
    required this.time,
    required this.direction,
    required this.avatarColor,
  });

  final String name;
  final String initials;
  final String time;
  final CallDirection direction;
  final Color avatarColor;
}
