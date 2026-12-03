import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.firebaseUnavailable = false});
  final bool firebaseUnavailable;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signup = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF5F5F6), Color(0xFFE6E7E9), Color(0xFFFAFAFA)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                elevation: 4,
                shadowColor: const Color(0x242C3960),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: const BorderSide(color: Color(0xFFE2E3E5)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset(
                        'assets/images/ezhuchi_kalam_logo.png',
                        height: 112,
                        fit: BoxFit.contain,
                        semanticLabel: 'EZHUCHI KALAM logo',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppTheme.ink,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('PUBLIC SERVICE / CITIZEN ACCESS',
                              style: Theme.of(context).textTheme.labelMedium),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('EZHUCHI KALAM',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text('SMART PUBLIC COMPLAINT MANAGEMENT',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 24),
                      if (widget.firebaseUnavailable)
                        const Text(
                            'Firebase is not configured. Add platform Firebase files and run again.',
                            style: TextStyle(color: AppTheme.signalRed)),
                      TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined))),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _password,
                          obscureText: true,
                          decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline))),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : () => _run(() => _signup
                                ? AuthService.instance
                                    .signUp(_email.text, _password.text)
                                : AuthService.instance
                                    .signIn(_email.text, _password.text)),
                        child: Text(_signup ? 'Create account' : 'Sign in'),
                      ),
                      OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _run(AuthService.instance.googleSignIn),
                          icon: const Icon(Icons.g_mobiledata),
                          label: const Text('Continue with Google')),
                      TextButton(
                          onPressed: () => setState(() => _signup = !_signup),
                          child: Text(_signup
                              ? 'Already registered? Sign in'
                              : 'New here? Create a citizen account')),
                      if (_busy)
                        const Center(child: CircularProgressIndicator()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
