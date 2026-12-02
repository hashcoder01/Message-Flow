import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:messageflow/Adapter/UserProfileAdapter.dart';
import 'package:messageflow/Screens/ChatHome.dart';
import 'package:messageflow/Screens/Login%20Screen.dart';
import 'package:messageflow/Screens/UsernameSetupScreen.dart';
import 'package:messageflow/widgets/AuthWidgets.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<User?> _authChanges;
  final _profiles = UserProfileAdapter();

  @override
  void initState() {
    super.initState();
    _authChanges = FirebaseAuth.instance.authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.hasError) return _profileError();
        if (authSnapshot.connectionState == ConnectionState.waiting &&
            !authSnapshot.hasData) {
          return _loading();
        }
        final user = authSnapshot.data;
        if (user == null) return const LoginScreen();
        return _signedInContent(user);
      },
    );
  }

  Widget _signedInContent(User user) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profiles.watchPublicProfile(user.uid),
      builder: (context, profileSnapshot) {
        if (profileSnapshot.hasError) return _profileError();
        if (!profileSnapshot.hasData) return _loading();
        final profile = profileSnapshot.data!.data();
        final username = (profile?['usernameLower'] as String? ?? '').trim();
        if (username.isNotEmpty) return const ChatHomeScreen();

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _profiles.watchPrivateProfile(user.uid),
          builder: (context, privateSnapshot) {
            if (privateSnapshot.hasError) return _profileError();
            if (!privateSnapshot.hasData) return _loading();
            final privateProfile = privateSnapshot.data!.data();
            final phone = (privateProfile?['phoneNumber'] as String? ?? '')
                .trim();
            final name =
                (profile?['displayName'] as String? ?? user.displayName ?? '')
                    .trim();
            return UsernameSetupScreen(
              key: ValueKey<String>(user.uid),
              user: user,
              initialDisplayName: name,
              initialPhoneNumber: phone,
              needsPhoneNumber: phone.isEmpty,
            );
          },
        );
      },
    );
  }

  Widget _loading() => const Scaffold(
    backgroundColor: AuthColors.background,
    body: Center(child: CircularProgressIndicator(color: AuthColors.blue)),
  );

  Widget _profileError() => Scaffold(
    backgroundColor: AuthColors.background,
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: AuthColors.blue,
              size: 42,
            ),
            const SizedBox(height: 14),
            const Text(
              'Could not load your Firebase profile. Create the default Cloud Firestore database and make sure its rules allow signed-in users to read profiles. Then restart the app or sign in again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AuthColors.text, height: 1.4),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    ),
  );
}
