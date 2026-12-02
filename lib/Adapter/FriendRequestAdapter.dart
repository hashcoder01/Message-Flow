import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FriendRequestAdapter {
  FriendRequestAdapter({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('friend_requests');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _friendships =>
      _firestore.collection('friendships');

  Stream<QuerySnapshot<Map<String, dynamic>>> watchIncomingRequests() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _requests
        .where('toUid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchOutgoingRequests() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _requests
        .where('fromUid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchFriendships() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _friendships.where('memberUids', arrayContains: uid).snapshots();
  }

  Future<void> sendRequest({required String toUid}) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before sending a request.');
    if (toUid == user.uid) throw ArgumentError('You cannot add yourself.');

    final requestRef = _requests.doc(user.uid + '_' + toUid);
    final senderRef = _users.doc(user.uid);
    final recipientRef = _users.doc(toUid);

    await _firestore.runTransaction<void>((transaction) async {
      final senderSnapshot = await transaction.get(senderRef);
      final recipientSnapshot = await transaction.get(recipientRef);

      final senderProfile = senderSnapshot.data();
      if (senderProfile == null || !recipientSnapshot.exists) {
        throw StateError('Could not find the user profile.');
      }

      final displayName = (senderProfile['displayName'] as String? ?? '')
          .trim();
      final username = (senderProfile['usernameLower'] as String? ?? '').trim();
      if (displayName.isEmpty || username.isEmpty) {
        throw StateError('Complete your profile before sending requests.');
      }

      transaction.set(requestRef, {
        'fromUid': user.uid,
        'toUid': toUid,
        'fromName': displayName,
        'fromUsername': username,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> cancelOutgoingRequest({required String toUid}) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before cancelling a request.');

    final requestRef = _requests.doc(user.uid + '_' + toUid);
    await _firestore.runTransaction<void>((transaction) async {
      final requestSnapshot = await transaction.get(requestRef);
      if (!requestSnapshot.exists) return;
      final request = requestSnapshot.data();
      if (request?['fromUid'] != user.uid ||
          request?['toUid'] != toUid ||
          request?['status'] != 'pending') {
        throw StateError('This request can no longer be cancelled.');
      }
      transaction.delete(requestRef);
    });
  }

  Future<void> respondToRequest({
    required String requestId,
    required bool accepted,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before responding.');

    final requestRef = _requests.doc(requestId);
    await _firestore.runTransaction<void>((transaction) async {
      final requestSnapshot = await transaction.get(requestRef);
      if (!requestSnapshot.exists) {
        throw StateError('This request is no longer available.');
      }
      final request = requestSnapshot.data();
      if (request?['toUid'] != user.uid || request?['status'] != 'pending') {
        throw StateError('This request is no longer available.');
      }

      if (accepted) {
        final fromUid = request?['fromUid'] as String?;
        if (fromUid == null || fromUid == user.uid) {
          throw StateError('This request is no longer available.');
        }
        final memberUids = [fromUid, user.uid]..sort();
        final friendshipId = '${memberUids[0]}_${memberUids[1]}';
        final friendshipRef = _friendships.doc(friendshipId);
        final friendshipSnapshot = await transaction.get(friendshipRef);
        if (!friendshipSnapshot.exists) {
          transaction.set(friendshipRef, {
            'friendshipId': friendshipId,
            'memberUids': memberUids,
            'acceptedBy': user.uid,
            'acceptedRequestId': requestId,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
      transaction.delete(requestRef);
    });
  }
}
