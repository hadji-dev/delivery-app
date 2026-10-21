import 'package:flutter/material.dart';

import '../services/auth_service.dart';

// Create an account and choose a role (customer or driver).
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = Roles.customer;
  bool _loading = false;
  String? _error;

  Future<void> _signUp() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your name.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        role: _role,
      );
      // Signed up = logged in. Close this screen; AuthGate shows the home.
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = AuthService.friendlyError(e));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                  labelText: 'Full name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                  labelText: 'Password (min. 6 characters)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            const Text('I am a:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            // Role selection
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                    value: Roles.customer,
                    label: Text('Customer'),
                    icon: Icon(Icons.person)),
                ButtonSegment(
                    value: Roles.driver,
                    label: Text('Driver'),
                    icon: Icon(Icons.delivery_dining)),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _signUp,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Sign up'),
            ),
          ],
        ),
      ),
    );
  }
}
