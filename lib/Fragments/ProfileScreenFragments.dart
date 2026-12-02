import 'package:messageflow/Adapter/FirebaseAuthAdapter.dart';
import 'package:flutter/material.dart';

class ProfileScreenFragments extends StatelessWidget {
  const ProfileScreenFragments({super.key});

  static const Color _blue = Color(0xFF1764B1);
  static const Color _background = Color(0xFFF1F7FC);
  static const Color _titleColor = Color(0xFF202637);
  static const Color _secondaryColor = Color(0xFF858BA0);

  static const List<ProfileOption> _options = [
    ProfileOption(
      icon: Icons.workspace_premium_outlined,
      title: 'Subscriptions',
      subtitle: 'Explore premium benefits',
    ),
    ProfileOption(
      icon: Icons.devices_outlined,
      title: 'Linked devices',
      subtitle: 'Manage your active devices',
    ),
    ProfileOption(
      icon: Icons.key_outlined,
      title: 'Account',
      subtitle: 'Security, notifications and account details',
    ),
    ProfileOption(
      icon: Icons.lock_outline_rounded,
      title: 'Privacy',
      subtitle: 'Blocked contacts and message privacy',
    ),
    ProfileOption(
      icon: Icons.chat_bubble_outline_rounded,
      title: 'Chats',
      subtitle: 'Chat history, backup and display',
    ),
    ProfileOption(
      icon: Icons.palette_outlined,
      title: 'Appearance',
      subtitle: 'Chat theme, app colors and text size',
    ),
    ProfileOption(
      icon: Icons.notifications_none_rounded,
      title: 'Notifications',
      subtitle: 'Message, group and call tones',
    ),
    ProfileOption(
      icon: Icons.call_outlined,
      title: 'Calls',
      subtitle: 'Call preferences and ringtone',
    ),
    ProfileOption(
      icon: Icons.data_usage_outlined,
      title: 'Storage and data',
      subtitle: 'Network usage and downloads',
    ),
    ProfileOption(
      icon: Icons.help_outline_rounded,
      title: 'Help and feedback',
      subtitle: 'Help center and contact support',
    ),
    ProfileOption(
      icon: Icons.person_add_alt_1_outlined,
      title: 'Invite a friend',
      subtitle: 'Share Message Flow with friends',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Column(
        children: [
          _buildProfileHeader(),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: _options.length + 1,
                itemBuilder: (context, index) {
                  if (index == _options.length) return _buildSignOutTile();
                  final option = _options[index];
                  return _buildOptionTile(option);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        SizedBox(
          height: 164,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 132,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFD8ECFC), Color(0xFFEEF6FC)],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(22),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 16,
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mood_outlined,
                          color: _blue,
                          size: 17,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Set a status',
                          style: TextStyle(
                            color: _titleColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 5,
                right: 8,
                child: Row(
                  children: [
                    _headerAction(
                      icon: Icons.search_rounded,
                      label: 'Search profile',
                    ),
                    _headerAction(
                      icon: Icons.share_outlined,
                      label: 'Share profile',
                    ),
                    _headerAction(
                      icon: Icons.edit_outlined,
                      label: 'Edit profile',
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 94,
                        height: 94,
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const CircleAvatar(
                          backgroundColor: _blue,
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Material(
                          color: const Color(0xFF28A86B),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {},
                            child: const SizedBox(
                              width: 30,
                              height: 30,
                              child: Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                FirebaseAuthAdapter().currentUser?.displayName ?? 'Your Name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _titleColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Edit profile name',
              visualDensity: VisualDensity.compact,
              onPressed: () {},
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: _secondaryColor,
              ),
            ),
          ],
        ),
        Text(FirebaseAuthAdapter().currentUser?.email ?? '@messageflow_user',
          style: TextStyle(color: _secondaryColor, fontSize: 13),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _headerAction({
    required IconData icon,
    required String label,
  }) {
    return IconButton(
      tooltip: label,
      onPressed: () {},
      icon: Icon(icon, color: _blue, size: 21),
    );
  }

  Widget _buildOptionTile(ProfileOption option) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          leading: Icon(option.icon, color: const Color(0xFF626A83), size: 22),
          title: Text(
            option.title,
            style: const TextStyle(
              color: _titleColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              option.subtitle,
              style: const TextStyle(
                color: _secondaryColor,
                fontSize: 12,
              ),
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFFADB6C1),
            size: 21,
          ),
        ),
        const Divider(
          height: 1,
          indent: 56,
          endIndent: 12,
          color: Color(0xFFF0F2F5),
        ),
      ],
    );
  }

  Widget _buildSignOutTile() {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      leading: const Icon(
        Icons.logout_rounded,
        color: Color(0xFFD94A5B),
        size: 22,
      ),
      title: const Text(
        'Log out',
        style: TextStyle(
          color: Color(0xFFD94A5B),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: const Padding(
        padding: EdgeInsets.only(top: 3),
        child: Text(
          'Sign out of this device',
          style: TextStyle(color: _secondaryColor, fontSize: 12),
        ),
      ),
      onTap: () async {
        await FirebaseAuthAdapter().signOut();
      },
    );
  }
}

class ProfileOption {
  const ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}
