import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Replace with your own Web client ID from Google Cloud Console.
const String webClientId =
    "697879968585-93o8pnpih88ve5qc7stkttsj9f3pkgfo.apps.googleusercontent.com";

void main() {
  runApp(const MaterialApp(home: GoogleSignInDemo()));
}

class GoogleSignInDemo extends StatefulWidget {
  const GoogleSignInDemo({super.key});

  @override
  State<GoogleSignInDemo> createState() => _GoogleSignInDemoState();
}

class _GoogleSignInDemoState extends State<GoogleSignInDemo> {
  GoogleSignInAccount? _currentUser;
  String? _idToken;

  @override
  void initState() {
    super.initState();

    // Initialize once
    unawaited(
      GoogleSignIn.instance
          .initialize(
        clientId: webClientId,
        serverClientId: webClientId, // same as web client ID for backend
      )
          .then((_) {
        GoogleSignIn.instance.authenticationEvents.listen(
          _handleAuthEvent,
          onError: (e) => print("Auth error: $e"),
        );

        // Try silent sign-in (if the user was already logged in)
        GoogleSignIn.instance.attemptLightweightAuthentication();
      }),
    );
  }

  Future<void> _handleAuthEvent(GoogleSignInAuthenticationEvent event) async {
    final user = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };

    setState(() {
      _currentUser = user;
    });

    if (user != null) {
      final auth = await user.authentication;
      setState(() {
        _idToken = auth.idToken; // send this to backend if needed
      });
    }
  }

  Future<void> _signIn() async {
    try {
      await GoogleSignIn.instance.authenticate();
    } catch (e) {
      print("Sign in failed: $e");
    }
  }

  Future<void> _signOut() async {
    await GoogleSignIn.instance.disconnect();
  }

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Google Sign-In (Latest API)")),
      body: Center(
        child: user == null
            ? ElevatedButton(
          onPressed: _signIn,
          child: const Text("Sign in with Google"),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(user.photoUrl ?? ""),
              radius: 40,
            ),
            const SizedBox(height: 16),
            Text("Name: ${user.displayName}"),
            Text("Email: ${user.email}"),
            const SizedBox(height: 16),
            Text("ID Token:\n${_idToken ?? ''}",
                style: const TextStyle(fontSize: 10)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _signOut,
              child: const Text("Sign Out"),
            ),
          ],
        ),
      ),
    );
  }
}
