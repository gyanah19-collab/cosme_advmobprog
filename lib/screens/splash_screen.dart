import 'package:flutter/material.dart';
import '../main.dart';
import '../services/user_service.dart';
import 'home_screen.dart';
import 'signin_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final user = await UserService().getSavedUser();
    if (!mounted) return;
    if (user == null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => SignInScreen(onLoggedIn: _openHome)));
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => HomeScreen(user: user)));
    }
  }

  // NOTE: this is called much later, after SplashScreen itself has already
  // been popped off the stack and disposed - so it must NOT depend on this
  // State's own `context`/`mounted`. Route through the app's root navigator
  // key instead, which stays alive for the whole app lifetime.
  static void _openHome() async {
    final user = await UserService().getSavedUser();
    if (user == null) return;
    rootNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.facebook, size: 76, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 20),
              const CircularProgressIndicator(strokeWidth: 2.5),
            ],
          ),
        ),
      );
}
