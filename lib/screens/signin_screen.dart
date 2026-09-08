import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textformfield.dart';
import 'signup_screen.dart';

class SignInScreen extends StatefulWidget {
  final VoidCallback onLoggedIn;
  const SignInScreen({super.key, required this.onLoggedIn});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _service = UserService();
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      await _service.login(_username.text.trim(), _password.text);
      if (mounted) widget.onLoggedIn();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openSignUp() async {
    if (_loading) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SignUpScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(Icons.facebook, size: 46, color: Theme.of(context).colorScheme.primary),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Welcome Back',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('Sign in to continue to your feed'),
                    const SizedBox(height: 28),
                    CustomTextFormField(
                      controller: _username,
                      label: 'Username',
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter username'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    CustomTextFormField(
                      controller: _password,
                      label: 'Password',
                      obscureText: true,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Enter password'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'Sign In',
                      loading: _loading,
                      onPressed: _login,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _loading ? null : _openSignUp,
                      child: const Text("Don't have an account? Sign Up"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}