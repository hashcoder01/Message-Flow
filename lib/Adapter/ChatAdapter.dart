import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatAdapter {
  ChatAdapter({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection('chats');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _friendships =>
      _firestore.collection('friendships');

  static String conversationId(String firstUid, String secondUid) {
    final members = [firstUid, secondUid]..sort();
    return '${members[0]}_${members[1]}';
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchConversations() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _chats.where('memberUids', arrayContains: uid).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages(
    String conversationId,
  ) => _chats
      .doc(conversationId)
      .collection('messages')
      .orderBy('createdAt')
      .snapshots();

  Future<void> ensureConversation({
    required String peerUid,
    required String peerName,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before opening a chat.');
    if (peerUid == user.uid) throw ArgumentError('You cannot chat with yourself.');

    final id = conversationId(user.uid, peerUid);
    final chatRef = _chats.doc(id);
    final friendshipRef = _friendships.doc(id);
    final myProfileRef = _users.doc(user.uid);

    await _firestore.runTransaction<void>((transaction) async {
      final friendshipSnapshot = await transaction.get(friendshipRef);
      final chatSnapshot = await transaction.get(chatRef);
      final myProfileSnapshot = await transaction.get(myProfileRef);

      final memberUids = [user.uid, peerUid]..sort();
      final friendshipMembers = List<String>.from(
        friendshipSnapshot.data()?['memberUids'] as List? ?? const [],
      );
      if (!friendshipSnapshot.exists ||
          friendshipMembers.length != 2 ||
          !friendshipMembers.contains(user.uid) ||
          !friendshipMembers.contains(peerUid)) {
        throw StateError('You can only chat with an accepted friend.');
      }

      final profile = myProfileSnapshot.data() ?? const <String, dynamic>{};
      final memberNames = Map<String, dynamic>.from(
        chatSnapshot.data()?['memberNames'] as Map? ?? const {},
      );
      memberNames[user.uid] =
          (profile['displayName'] as String? ?? user.displayName ?? 'You')
              .trim();
      memberNames[peerUid] = peerName.trim();

      transaction.set(chatRef, {
        'conversationId': id,
        'memberUids': memberUids,
        'memberNames': memberNames,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!chatSnapshot.exists) ...{
          'createdBy': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
          'lastMessage': '',
          'lastMessageAt': null,
        },
      }, SetOptions(merge: true));
    });
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before sending a message.');
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;
    if (cleanText.length > 4000) {
      throw ArgumentError('Messages must be 4,000 characters or less.');
    }

    final chatRef = _chats.doc(conversationId);
    final friendshipRef = _friendships.doc(conversationId);
    final profileRef = _users.doc(user.uid);
    final messageRef = chatRef.collection('messages').doc();

    await _firestore.runTransaction<void>((transaction) async {
      final friendshipSnapshot = await transaction.get(friendshipRef);
      final chatSnapshot = await transaction.get(chatRef);
      final profileSnapshot = await transaction.get(profileRef);

      final friendshipMembers = List<String>.from(
        friendshipSnapshot.data()?['memberUids'] as List? ?? const [],
      );
      final chatMembers = List<String>.from(
        chatSnapshot.data()?['memberUids'] as List? ?? const [],
      );
      if (!friendshipSnapshot.exists ||
          !chatSnapshot.exists ||
          !friendshipMembers.contains(user.uid) ||
          !chatMembers.contains(user.uid)) {
        throw StateError('This chat is no longer available.');
      }

      final profile = profileSnapshot.data() ?? const <String, dynamic>{};
      final senderName =
          (profile['displayName'] as String? ?? user.displayName ?? 'User')
              .trim();
      final now = FieldValue.serverTimestamp();
      transaction.set(messageRef, {
        'text': cleanText,
        'senderUid': user.uid,
        'senderName': senderName,
        'createdAt': now,
      });
      transaction.set(chatRef, {
        'lastMessage': cleanText,
        'lastMessageAt': now,
        'lastMessageSenderUid': user.uid,
        'updatedAt': now,
      }, SetOptions(merge: true));
    });
  }
}
