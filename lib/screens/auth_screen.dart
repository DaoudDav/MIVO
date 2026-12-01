import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController(),
      _pass = TextEditingController(),
      _user = TextEditingController();
  bool _signup = false, _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_signup) {
        if (_user.text.trim().length < 3)
          throw 'Username must be at least 3 characters';
        await Repo.signUp(_email.text.trim(), _pass.text, _user.text.trim());
      } else {
        await Repo.signIn(_email.text.trim(), _pass.text);
      }
    } catch (e) {
      _error = e
          .toString()
          .replaceAll('AuthException(message: ', '')
          .replaceAll(RegExp(r'[,)].*$'), '');
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _field(TextEditingController c, String hint,
      {bool obscure = false, TextInputType? type}) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: p.field,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                      color: p.ink, borderRadius: BorderRadius.circular(22)),
                  child: const Icon(Icons.mic, color: lime, size: 34),
                ),
                const SizedBox(height: 12),
                const Text('Hotmic',
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('Pick a frequency. Push to talk.',
                    style: TextStyle(color: p.mut)),
                const SizedBox(height: 26),
                if (_signup) _field(_user, 'Username'),
                _field(_email, 'Email', type: TextInputType.emailAddress),
                _field(_pass, 'Password', obscure: true),
                if (_error != null)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(_error!,
                          style: const TextStyle(
                              color: Color(0xFFE5484D), fontSize: 12))),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: p.acc,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18))),
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(_signup ? 'Create account' : 'Log in',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _signup = !_signup;
                    _error = null;
                  }),
                  child: Text(
                      _signup
                          ? 'Have an account? Log in'
                          : 'New here? Create an account',
                      style: TextStyle(color: p.mut)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
