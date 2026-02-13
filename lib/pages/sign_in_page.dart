import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'sign_up_page.dart';
import 'forgot_password_page.dart';
import 'home_page.dart';

class SignInPage extends StatefulWidget {
  static const route = '/signin';
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController();
  final _pwd   = TextEditingController();
  bool _busy   = false;

  @override
  void dispose() {
    _email.dispose();
    _pwd.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await AuthService.signIn(
        email: _email.text.trim(),
        password: _pwd.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                HomePage(user: FirebaseAuth.instance.currentUser!),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'invalid-email'  => 'Invalid address',
        'user-not-found' => 'No account found',
        'wrong-password' => 'Incorrect password',
        'user-disabled'  => 'Account disabled',
        _                => e.message ?? 'Error',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.background;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              children: [
                const SizedBox(height: 48),
                CircleAvatar(
                  backgroundColor: bg,
                  radius: 70,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/teamwork_logo.png',
                      width: 140,
                      height: 140,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                TextField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'E-mail'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pwd,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _busy ? null : _login,
                  child: const Text('Sign in'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () =>
                          Navigator.pushNamed(context, ForgotPasswordPage.route),
                  child: const Text('Forgot password?'),
                ),
                const Divider(),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => Navigator.pushNamed(context, SignUpPage.route),
                  child: const Text('Need an account? Sign up'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
