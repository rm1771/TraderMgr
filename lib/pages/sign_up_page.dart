import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:country_picker/country_picker.dart';
import '../services/auth_service.dart';
import 'home_page.dart';

class SignUpPage extends StatefulWidget {
  static const route = '/signup';
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  // ── keep all your existing fields here ──
  final _form    = GlobalKey<FormState>();
  final _email   = TextEditingController();
  final _pwd     = TextEditingController();
  final _confirm = TextEditingController();
  final _phone   = TextEditingController();
  final _otp     = TextEditingController();

  Country _country = Country.parse('IN');      // ← this is where _country comes from
  bool    _codeSent = false;
  String? _verId;
  bool    _busy     = false;
  int     _seconds  = 0;
  Timer?  _tick;

  // ── validators ──
  String? _emailV(String? v) =>
      v == null || !v.contains('@') ? 'Enter a valid e-mail' : null;
  String? _pwdV(String? v) {
    if (v == null || v.length < 8) return 'Min 8 chars';
    if (!RegExp(r'\d').hasMatch(v)) return 'Add a number';
    return null;
  }
  String? _confirmV(String? v) => v != _pwd.text ? 'Passwords don’t match' : null;
  String? _phoneV(String? v) =>
      v == null || v.replaceAll(RegExp(r'\D'), '').length < 5
          ? 'Digits only'
          : null;

  ScaffoldMessengerState get _mess => ScaffoldMessenger.of(context);
  void _snack(String m) => _mess.showSnackBar(SnackBar(content: Text(m)));

  // ── OTP methods ──
  Future<void> _sendCode() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final phone = '+${_country.phoneCode}${_phone.text.trim()}';
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (_) {},
        verificationFailed: (e) => _snack(e.message ?? 'SMS failed'),
        codeSent: (id, _) {
          setState(() {
            _verId = id;
            _codeSent = true;
            _startCooldown();
          });
          _snack('OTP sent!');
        },
        codeAutoRetrievalTimeout: (id) => _verId = id,
      );
    } catch (e) {
      _snack('Error: $e');
    } finally {
      setState(() => _busy = false);
    }
  }
  void _startCooldown() {
    _seconds = 10;
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _seconds--);
      if (_seconds == 0) t.cancel();
    });
  }

  // ── create account ──
  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    if (!_codeSent || _verId == null) {
      _snack('Send OTP first');
      return;
    }
    setState(() => _busy = true);
    UserCredential? emailCred;
    try {
      emailCred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pwd.text.trim(),
      );
      final smsCred = PhoneAuthProvider.credential(
        verificationId: _verId!,
        smsCode: _otp.text.trim(),
      );
      await emailCred.user!.linkWithCredential(smsCred);
      await emailCred.user!.sendEmailVerification();
      _snack('Account created 🎉');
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
      if (e.code == 'credential-already-in-use' ||
          e.code == 'phone-number-already-linked') {
        await emailCred?.user?.delete();
        _snack('Phone already linked, use Sign-in.');
      } else {
        _snack(e.message ?? 'Error');
      }
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _email.dispose();
    _pwd.dispose();
    _confirm.dispose();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.background;
    final dial = '+${_country.phoneCode}';

    return Scaffold(
      // ── this AppBar gives you the back arrow ──
      appBar: AppBar(
        title: const Text('Create account'),
      ),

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
                Form(
                  key: _form,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _email,
                        decoration:
                            const InputDecoration(labelText: 'E-mail'),
                        validator: _emailV,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _pwd,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                        obscureText: true,
                        validator: _pwdV,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirm,
                        decoration: const InputDecoration(
                            labelText: 'Confirm password'),
                        obscureText: true,
                        validator: _confirmV,
                      ),
                      const Divider(height: 32),
                      Row(
                        children: [
                          InkWell(
                            onTap: _busy
                                ? null
                                : () => showCountryPicker(
                                      context: context,
                                      favorite: const ['IN', 'US'],
                                      showPhoneCode: true,
                                      onSelect: (c) =>
                                          setState(() => _country = c),
                                    ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Theme.of(context).dividerColor),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_country.flagEmoji,
                                      style: const TextStyle(fontSize: 20)),
                                  const SizedBox(width: 6),
                                  Text(dial,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  const Icon(Icons.keyboard_arrow_down,
                                      size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: _phone,
                              decoration: const InputDecoration(
                                  labelText: 'Phone number'),
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              validator: _phoneV,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _busy || _seconds > 0 ? null : _sendCode,
                        child: Text(_codeSent
                            ? _seconds > 0
                                ? 'Resend OTP ($_seconds s)'
                                : 'Resend OTP'
                            : 'Send OTP'),
                      ),
                      if (_codeSent) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _otp,
                          decoration:
                              const InputDecoration(labelText: '6-digit OTP'),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          validator: (v) =>
                              v == null || v.length != 6 ? 'Enter OTP' : null,
                        ),
                      ],
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _busy ? null : _create,
                        child: const Text('Create account'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
