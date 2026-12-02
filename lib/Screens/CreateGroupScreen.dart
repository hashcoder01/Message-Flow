import 'package:flutter/material.dart';
import 'package:messageflow/Models/ChatConversation.dart';
import 'package:messageflow/Models/UserContact.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key, required this.users});

  final List<UserContact> users;

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  static const Color _blue = Color(0xFF1764B1);
  static const Color _cyan = Color(0xFF14B8F3);
  static const Color _background = Color(0xFFF1F7FC);

  final _groupNameController = TextEditingController();
  Set<String> _selectedEmails = {};
  String? _errorMessage;

  List<UserContact> get _selectedUsers => widget.users
      .where((user) => _selectedEmails.contains(user.email))
      .toList();

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _openMemberPicker() async {
    final selected = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MemberPickerSheet(
        users: widget.users,
        selectedEmails: _selectedEmails,
      ),
    );

    if (!mounted || selected == null) return;
    setState(() {
      _selectedEmails = selected;
      _errorMessage = null;
    });
  }

  void _createGroup() {
    final name = _groupNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Enter a group name.');
      return;
    }
    if (_selectedUsers.isEmpty) {
      setState(() => _errorMessage = 'Add at least one member.');
      return;
    }

    final now = DateTime.now();
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.substring(0, 1))
        .join()
        .toUpperCase();

    Navigator.of(context).pop(
      ChatConversation(
        name: name,
        message: _selectedUsers.length.toString() + ' members',
        time:
            now.hour.toString().padLeft(2, '0') +
            ':' +
            now.minute.toString().padLeft(2, '0'),
        date: 'Today',
        unread: 0,
        initials: initials,
        color: const Color(0xFFD9E7F7),
        isGroup: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedUsers = _selectedUsers;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _blue,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 58,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Create Group',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Name Group',
                        style: TextStyle(
                          color: Color(0xFF69758A),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 7),
                      TextField(
                        controller: _groupNameController,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (_) {
                          if (_errorMessage != null) {
                            setState(() => _errorMessage = null);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Enter Name Group',
                          hintStyle: const TextStyle(
                            color: Color(0xFFB6BFCA),
                            fontSize: 13,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 13,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: const BorderSide(
                              color: Color(0xFFDCE4EC),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: const BorderSide(
                              color: Color(0xFFDCE4EC),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: const BorderSide(
                              color: _blue,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text(
                            'Members',
                            style: TextStyle(
                              color: Color(0xFF69758A),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          if (selectedUsers.isNotEmpty)
                            Text(
                              selectedUsers.length.toString() + ' selected',
                              style: const TextStyle(
                                color: _blue,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        height: 42,
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _openMemberPicker,
                          icon: const Icon(
                            Icons.add_rounded,
                            color: _cyan,
                            size: 19,
                          ),
                          label: Text(
                            selectedUsers.isEmpty
                                ? 'Add members to group'
                                : 'Change group members',
                            style: const TextStyle(
                              color: _blue,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFEAF8FE),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                      ),
                      if (selectedUsers.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Column(
                          children: selectedUsers
                              .map(_selectedMemberRow)
                              .toList(),
                        ),
                      ],
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFFD94A5B),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_cyan, Color(0xFF079EEB)],
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(26),
                      onTap: _createGroup,
                      child: const Center(
                        child: Text(
                          'Create Group',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selectedMemberRow(UserContact user) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: user.color,
            child: Text(
              user.initials,
              style: const TextStyle(
                color: Color(0xFF394B5E),
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF202637),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF69758A), fontSize: 8),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 30,
            height: 30,
            child: IconButton(
              tooltip: 'Remove ${user.name}',
              padding: EdgeInsets.zero,
              onPressed: () {
                setState(() {
                  _selectedEmails.remove(user.email);
                });
              },
              icon: const Icon(
                Icons.close_rounded,
                color: Color(0xFFFF4D4F),
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberPickerSheet extends StatefulWidget {
  const _MemberPickerSheet({required this.users, required this.selectedEmails});

  final List<UserContact> users;
  final Set<String> selectedEmails;

  @override
  State<_MemberPickerSheet> createState() => _MemberPickerSheetState();
}

class _MemberPickerSheetState extends State<_MemberPickerSheet> {
  static const Color _blue = Color(0xFF1764B1);
  static const Color _cyan = Color(0xFF14B8F3);

  late final TextEditingController _searchController;
  late final Set<String> _selectedEmails;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedEmails = Set<String>.from(widget.selectedEmails);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final users = widget.users.where((user) {
      return user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: FractionallySizedBox(
        heightFactor: .88,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 9),
              Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD3D9E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 13),
              const Text(
                'Add members to group',
                style: TextStyle(
                  color: Color(0xFF202637),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: const TextStyle(
                      color: Color(0xFF9AA5B3),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF9AA5B3),
                      size: 20,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: Color(0xFFDCE4EC)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: Color(0xFFDCE4EC)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: _blue, width: 1.4),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: users.isEmpty
                    ? const Center(
                        child: Text(
                          'No users found',
                          style: TextStyle(
                            color: Color(0xFF858BA0),
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 1),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          final selected = _selectedEmails.contains(user.email);
                          return InkWell(
                            onTap: () => _toggleUser(user),
                            child: SizedBox(
                              height: 54,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 17,
                                    backgroundColor: user.color,
                                    child: Text(
                                      user.initials,
                                      style: const TextStyle(
                                        color: Color(0xFF394B5E),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF202637),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          user.email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF67758A),
                                            fontSize: 9,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Checkbox(
                                    value: selected,
                                    onChanged: (_) => _toggleUser(user),
                                    activeColor: _blue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: _blue,
                              backgroundColor: const Color(0xFFEAF8FE),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(
                              context,
                            ).pop(Set<String>.from(_selectedEmails)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _cyan,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Text(
                              'Add',
                              style: TextStyle(fontWeight: FontWeight.w700),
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
      ),
    );
  }

  void _toggleUser(UserContact user) {
    setState(() {
      if (_selectedEmails.contains(user.email)) {
        _selectedEmails.remove(user.email);
      } else {
        _selectedEmails.add(user.email);
      }
    });
  }
}
