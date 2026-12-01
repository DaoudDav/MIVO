import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _otp = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _cleanError(Object error) => error
      .toString()
      .replaceAll('AuthException(message: ', '')
      .replaceAll(RegExp(r'[,)].*$'), '');

  Future<void> _continueWithGoogle() async {
    await _run(() async {
      final launched = await Repo.signInWithGoogle();
      if (!launched) {
        throw 'تعذر فتح تسجيل الدخول عبر Google';
      }
    });
  }

  Future<void> _sendOtp() async {
    final email = _email.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _error = 'اكتب بريدك الإلكتروني بشكل صحيح');
      return;
    }
    await _run(() async {
      await Repo.sendEmailOtp(email, username: _username.text.trim());
      if (!mounted) return;
      setState(() {
        _otpSent = true;
        _notice = 'تم إرسال رمز التحقق إلى بريدك الإلكتروني';
      });
    });
  }

  Future<void> _verifyOtp() async {
    final token = _otp.text.trim();
    if (token.length < 6) {
      setState(() => _error = 'اكتب رمز التحقق المكوّن من 6 أرقام');
      return;
    }
    await _run(() => Repo.verifyEmailOtp(_email.text.trim(), token));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = _cleanError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType? type,
    TextInputAction? action,
  }) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: type,
        textInputAction: action,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: p.field,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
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
              constraints: const BoxConstraints(maxWidth: 390),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: p.ink,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(Icons.mic, color: lime, size: 34),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'MIVO',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ادخل إلى غرفك الصوتية بسرعة وأمان',
                    style: TextStyle(color: p.mut),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _continueWithGoogle,
                      icon: const Icon(Icons.account_circle_outlined),
                      label: const Text(
                        'المتابعة باستخدام Google',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.ink,
                        side: BorderSide(color: p.ink.withValues(alpha: .18)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                          child: Divider(color: p.ink.withValues(alpha: .12))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('أو رمز على البريد',
                            style: TextStyle(color: p.mut)),
                      ),
                      Expanded(
                          child: Divider(color: p.ink.withValues(alpha: .12))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (!_otpSent) ...[
                    _field(
                      _username,
                      'اسم المستخدم (اختياري)',
                      action: TextInputAction.next,
                    ),
                    _field(
                      _email,
                      'البريد الإلكتروني',
                      type: TextInputType.emailAddress,
                      action: TextInputAction.done,
                    ),
                    _authButton(
                      label: 'إرسال رمز OTP إلى Gmail',
                      onPressed: _sendOtp,
                    ),
                  ] else ...[
                    _field(
                      _otp,
                      'رمز OTP المرسل إلى بريدك',
                      type: TextInputType.number,
                      action: TextInputAction.done,
                    ),
                    _authButton(
                      label: 'تأكيد الرمز والدخول',
                      onPressed: _verifyOtp,
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _otpSent = false;
                                _otp.clear();
                                _notice = null;
                              }),
                      child: Text('تغيير البريد أو إعادة الإرسال',
                          style: TextStyle(color: p.mut)),
                    ),
                  ],
                  if (_notice != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _notice!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFF2B8A57), fontSize: 12),
                      ),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFFE5484D), fontSize: 12),
                      ),
                    ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 14),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authButton({required String label, required VoidCallback onPressed}) {
    final p = Pal.of(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: _busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: p.acc,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
