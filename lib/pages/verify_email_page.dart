import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({Key? key}) : super(key: key);
  static const route = '/verify-email';

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool _emailSent = false;
  User? _user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _emailSent
                ? '✅ Check your inbox for the link.'
                : '📧 Please verify your email to continue.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _user?.sendEmailVerification();
                  setState(() => _emailSent = true);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: Text(
                _emailSent
                  ? 'Resend verification email'
                  : 'Send verification email',
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () async {
                await _user?.reload();
                if (FirebaseAuth.instance.currentUser?.emailVerified ?? false) {
                  // rebuild StreamBuilder in main.dart
                  setState(() {});
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Still not verified.')),
                  );
                }
              },
              child: const Text("I've verified—let me in"),
            ),
          ],
        ),
      ),
    );
  }
}
