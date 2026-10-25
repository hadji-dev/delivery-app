import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'customer/location_picker_screen.dart';

// Profile screen, used by both customers and drivers:
//  - change name
//  - change password
//  - (customers) change delivery location
//  - log out
class ProfileScreen extends StatefulWidget {
  final AppUser user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Listen to the profile so changes (name, location) show right away.
  // Created once here, not in build(), so redraws don't restart it.
  late final Stream<AppUser?> _profile =
      AuthService.profileStream(FirebaseAuth.instance.currentUser!);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _profile,
      initialData: widget.user,
      builder: (context, snap) {
        final u = snap.data ?? widget.user;
        return Scaffold(
          appBar: AppBar(title: const Text('My profile')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Header(u),
              const SizedBox(height: 24),
              _NameSection(u),
              const SizedBox(height: 16),
              if (!u.isDriver && !u.isAdmin) ...[
                _LocationSection(u),
                const SizedBox(height: 16),
              ],
              const _PasswordSection(),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                onPressed: () {
                  // Close this screen (and any other) before logging out,
                  // so the login screen is shown underneath.
                  Navigator.popUntil(context, (route) => route.isFirst);
                  AuthService.logout();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// Avatar with the first letter of the name, name, email and role.
class _Header extends StatelessWidget {
  final AppUser u;
  const _Header(this.u);

  @override
  Widget build(BuildContext context) {
    final initial = u.name.isNotEmpty ? u.name[0].toUpperCase() : '?';
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          child: Text(initial, style: const TextStyle(fontSize: 32)),
        ),
        const SizedBox(height: 8),
        Text(u.name, style: Theme.of(context).textTheme.headlineSmall),
        Text(u.email, style: TextStyle(color: Colors.grey.shade700)),
        const SizedBox(height: 6),
        Chip(
          avatar: Icon(
              u.isAdmin
                  ? Icons.admin_panel_settings
                  : u.isDriver
                      ? Icons.delivery_dining
                      : Icons.person,
              size: 18),
          label: Text(u.isAdmin
              ? 'Admin'
              : u.isDriver
                  ? 'Driver'
                  : 'Customer'),
        ),
      ],
    );
  }
}

// A titled card used for each section.
class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

void _showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

// ---------- Name ----------

class _NameSection extends StatefulWidget {
  final AppUser user;
  const _NameSection(this.user);

  @override
  State<_NameSection> createState() => _NameSectionState();
}

class _NameSectionState extends State<_NameSection> {
  late final _name = TextEditingController(text: widget.user.name);
  bool _saving = false;

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      _showMessage(context, 'Please enter a name.');
      return;
    }
    setState(() => _saving = true);
    try {
      await AuthService.updateName(widget.user, name);
      if (mounted) _showMessage(context, 'Name updated ✅');
    } catch (e) {
      if (mounted) _showMessage(context, 'Could not update the name.');
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Name',
      children: [
        TextField(
          controller: _name,
          decoration: const InputDecoration(
              labelText: 'Full name', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Save name'),
        ),
      ],
    );
  }
}

// ---------- Delivery location (customers) ----------

class _LocationSection extends StatelessWidget {
  final AppUser user;
  const _LocationSection(this.user);

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Delivery location',
      children: [
        Text(user.hasDeliveryLocation
            ? user.deliveryAddress ?? 'Pinned location'
            : 'No delivery location yet'),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.map),
          label: Text(user.hasDeliveryLocation ? 'Change on map' : 'Choose on map'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => LocationPickerScreen(customer: user)),
          ),
        ),
      ],
    );
  }
}

// ---------- Password ----------

class _PasswordSection extends StatefulWidget {
  const _PasswordSection();

  @override
  State<_PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends State<_PasswordSection> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    if (_current.text.isEmpty || _new.text.isEmpty || _confirm.text.isEmpty) {
      _showMessage(context, 'Please fill in the 3 password fields.');
      return;
    }
    if (_new.text.length < 6) {
      _showMessage(context, 'The new password must be at least 6 characters.');
      return;
    }
    if (_new.text != _confirm.text) {
      _showMessage(context, 'The two new passwords are not the same.');
      return;
    }
    setState(() => _saving = true);
    try {
      await AuthService.changePassword(_current.text, _new.text);
      _current.clear();
      _new.clear();
      _confirm.clear();
      if (mounted) _showMessage(context, 'Password changed ✅');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      // Here "wrong credentials" means the CURRENT password is wrong.
      final wrongCurrent =
          e.code == 'invalid-credential' || e.code == 'wrong-password';
      _showMessage(
          context,
          wrongCurrent
              ? 'Your current password is wrong.'
              : AuthService.friendlyError(e));
    } catch (e) {
      if (mounted) _showMessage(context, AuthService.friendlyError(e));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          obscureText: true,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Change password',
      children: [
        _field(_current, 'Current password'),
        _field(_new, 'New password (min. 6 characters)'),
        _field(_confirm, 'Confirm new password'),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Change password'),
        ),
      ],
    );
  }
}
