import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import 'brand.dart';                       // const kBrand
import 'firebase_options.dart';
import 'pages/splash_page.dart';
import 'pages/sign_in_page.dart';
import 'pages/sign_up_page.dart';
import 'pages/forgot_password_page.dart';
import 'pages/verify_email_page.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const TraderMgrApp());
}

class TraderMgrApp extends StatelessWidget {
  const TraderMgrApp({super.key});

  @override
  Widget build(BuildContext context) {
    // colour palette
    const primary   = Color(0xFF006684);
    const secondary = Color(0xFF38A169);
    const tertiary  = Color(0xFFFFB547);

    final lightScheme = ColorScheme.fromSeed(
      seedColor : primary,
      secondary : secondary,
      tertiary  : tertiary,
      brightness: Brightness.light,
    );
    final darkScheme  = lightScheme.copyWith(brightness: Brightness.dark);

    return MaterialApp(
      title: kBrand,
      debugShowCheckedModeBanner: !kReleaseMode,
      theme: _theme(lightScheme),
      darkTheme: _theme(darkScheme),

      // Named routes you already have
      routes: {
        SplashPage.route        : (_) => const SplashPage(),
        SignInPage.route        : (_) => const SignInPage(),
        SignUpPage.route        : (_) => const SignUpPage(),
        ForgotPasswordPage.route: (_) => const ForgotPasswordPage(),
      },

      // ← Change this line so we start on SplashPage
      home: const SplashPage(),
    );
  }

  ThemeData _theme(ColorScheme scheme) => ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme()
            .copyWith(bodyLarge: GoogleFonts.roboto(),
                       bodyMedium: GoogleFonts.roboto()),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape      : const StadiumBorder(),
            minimumSize: const Size.fromHeight(48),
            textStyle  : const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      );
}

/// Re-add this AuthGate so SplashPage can hand off to it
class AuthGate extends StatelessWidget {
  const AuthGate({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator())
          );
        }
        if (snap.hasError) {
          return Scaffold(
            body: Center(child: Text('Auth error:\n${snap.error}'))
          );
        }
        final user = snap.data;
        if (user == null) {
          return const SignInPage();
        }
        if (!user.emailVerified && kReleaseMode) {
          return const VerifyEmailPage();
        }
        return HomePage(user: user);
      },
    );
  }
}
