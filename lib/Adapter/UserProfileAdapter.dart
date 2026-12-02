import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UsernameAlreadyTakenException implements Exception {
  const UsernameAlreadyTakenException();
}

class PhoneNumberRequiredException implements Exception {
  const PhoneNumberRequiredException();
}

class UserProfileAdapter {
  static const Duration _operationTimeout = Duration(seconds: 15);

  UserProfileAdapter({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _privateUsers =>
      _firestore.collection('user_private');

  CollectionReference<Map<String, dynamic>> get _usernames =>
      _firestore.collection('usernames');

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchPublicProfile(
    String uid,
  ) => _users.doc(uid).snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchPrivateProfile(
    String uid,
  ) => _privateUsers.doc(uid).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUsers() =>
      _users.orderBy('displayName').snapshots();

  Future<void> saveInitialProfile({
    required String uid,
    required String displayName,
    required String email,
    required String phoneNumber,
  }) async {
    final batch = _firestore.batch();
    final now = FieldValue.serverTimestamp();

    batch.set(_users.doc(uid), {
      'uid': uid,
      'displayName': displayName.trim(),
      'username': '',
      'usernameLower': '',
      'createdAt': now,
      'updatedAt': now,
    });
    batch.set(_privateUsers.doc(uid), {
      'uid': uid,
      'email': email.trim().toLowerCase(),
      'phoneNumber': normalizePhoneNumber(phoneNumber),
      'createdAt': now,
      'updatedAt': now,
    });
    await batch.commit().timeout(_operationTimeout);
  }

  Future<void> claimUsername({
    required User user,
    required String username,
    required String displayName,
    required String phoneNumber,
  }) async {
    final cleanUsername = username.trim().toLowerCase();
    final validationError = validateUsername(cleanUsername);
    if (validationError != null) throw ArgumentError(validationError);

    final cleanName = displayName.trim();
    if (cleanName.isEmpty) throw ArgumentError('Enter your name.');

    final userRef = _users.doc(user.uid);
    final privateRef = _privateUsers.doc(user.uid);
    final usernameRef = _usernames.doc(cleanUsername);

    await _firestore.runTransaction<void>((transaction) async {
      final usernameSnapshot = await transaction.get(usernameRef);
      final profileSnapshot = await transaction.get(userRef);
      final privateSnapshot = await transaction.get(privateRef);

      final usernameOwner = usernameSnapshot.data()?['uid'] as String?;
      if (usernameSnapshot.exists && usernameOwner != user.uid) {
        throw const UsernameAlreadyTakenException();
      }

      final privateData = privateSnapshot.data();
      final savedPhone = privateData?['phoneNumber'] as String? ?? '';
      final phone = normalizePhoneNumber(
        phoneNumber.trim().isNotEmpty ? phoneNumber : savedPhone,
      );
      if (validatePhoneNumber(phone) != null) {
        throw const PhoneNumberRequiredException();
      }

      final profileData = <String, dynamic>{
        'uid': user.uid,
        'displayName': cleanName,
        'username': cleanUsername,
        'usernameLower': cleanUsername,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (!profileSnapshot.exists) {
        profileData['createdAt'] = FieldValue.serverTimestamp();
      }
      transaction.set(userRef, profileData, SetOptions(merge: true));
      if (!usernameSnapshot.exists) {
        transaction.set(usernameRef, {'uid': user.uid});
      }

      final privateProfile = <String, dynamic>{
        'uid': user.uid,
        'email': user.email?.trim().toLowerCase() ?? '',
        'phoneNumber': phone,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (!privateSnapshot.exists) {
        privateProfile['createdAt'] = FieldValue.serverTimestamp();
      }
      transaction.set(privateRef, privateProfile, SetOptions(merge: true));
    }).timeout(_operationTimeout);
  }

  static String normalizePhoneNumber(String value) =>
      value.trim().replaceAll(RegExp(r'[\s().-]'), '');

  static String? validatePhoneNumber(String? value) {
    final phone = normalizePhoneNumber(value ?? '');
    if (phone.isEmpty) return 'Enter your phone number.';
    if (!RegExp(r'^\+?\d{7,15}$').hasMatch(phone)) {
      return 'Enter a valid phone number with 7–15 digits.';
    }
    return null;
  }

  static String? validateUsername(String? value) {
    final username = (value ?? '').trim().toLowerCase();
    if (username.isEmpty) return 'Choose a username.';
    if (username.length < 3 || username.length > 20) {
      return 'Username must be 3–20 characters.';
    }
    if (!RegExp(r'^[a-z0-9._]+$').hasMatch(username)) {
      return 'Use letters, numbers, dots, or underscores only.';
    }
    if (username.startsWith('.') ||
        username.endsWith('.') ||
        username.contains('..')) {
      return 'Username cannot start/end with a dot or contain two dots together.';
    }
    return null;
  }
}
