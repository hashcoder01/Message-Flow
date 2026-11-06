import 'package:flutter/material.dart';
import 'package:messageflow/Fragments/CallScreenFragment.dart';
import 'package:messageflow/Fragments/ChatScreenFragment.dart';
import 'package:messageflow/Fragments/ProfileScreenFragments.dart';
import 'package:messageflow/Fragments/UsersFragment.dart';

class ChatHomeScreen extends StatefulWidget {
  const ChatHomeScreen({super.key});

  @override
  State<ChatHomeScreen> createState() => _ChatHomeScreenState();
}

class _ChatHomeScreenState extends State<ChatHomeScreen> {
  static const Color _blue = Color(0xFF1764B1);

  int _selectedIndex = 0;
  bool _searchOpen = false;
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            ChatScreenFragment(searchQuery: _searchQuery),
            UsersFragment(searchQuery: _searchQuery),
            CallScreenFragment(searchQuery: _searchQuery),
            const ProfileScreenFragments(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
            _searchOpen = false;
            _searchQuery = '';
            _searchController.clear();
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            selectedIcon: Icon(Icons.call),
            label: 'Calls',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final canSearch = _selectedIndex < 3;
    final title = switch (_selectedIndex) {
      0 => 'Message Flow',
      1 => 'Users',
      2 => 'Calls',
      _ => 'Profile',
    };

    return AppBar(
      backgroundColor: _blue,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 16,
      title: _searchOpen
          ? TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (value) => setState(() => _searchQuery = value),
              style: const TextStyle(color: Colors.white),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                hintText: 'Search $title',
                hintStyle: const TextStyle(color: Color(0xFFD6E8FA)),
                border: InputBorder.none,
                isDense: true,
              ),
            )
          : _selectedIndex == 0
              ? const Row(
                  children: [
                    Icon(Icons.forum_rounded, size: 25),
                    SizedBox(width: 10),
                    Text(
                      'Message Flow',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                )
              : Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                  ),
                ),
      actions: [
        if (canSearch)
          IconButton(
            tooltip: _searchOpen ? 'Close search' : 'Search',
            onPressed: _toggleSearch,
            icon: Icon(_searchOpen ? Icons.close : Icons.search),
          ),
        if (_selectedIndex == 0)
          IconButton(
            tooltip: 'Find a user to chat with',
            onPressed: () {
              setState(() {
                _selectedIndex = 1;
                _searchOpen = false;
                _searchQuery = '';
                _searchController.clear();
              });
            },
            icon: const Icon(Icons.add),
          ),
        if (_selectedIndex == 2)
          PopupMenuButton<String>(
            tooltip: 'More call options',
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'Call settings', child: Text('Call settings')),
              PopupMenuItem(value: 'Help', child: Text('Help')),
            ],
          ),
      ],
    );
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }
}
