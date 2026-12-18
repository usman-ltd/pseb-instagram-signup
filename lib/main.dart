import 'package:flutter/material.dart';

void main() => runApp(const SignUpApp());

const brandBlue = Color(0xFF0095F6);
const muted = Color(0xFF595959);

bool isEmailAlreadyRegistered(String email) {
  const existingEmails = {'test@gmail.com'};
  return existingEmails.contains(email.trim().toLowerCase());
}

class SignUpApp extends StatelessWidget {
  const SignUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Instagram Sign Up Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: brandBlue),
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
        useMaterial3: true,
      ),
      home: const SignUpScreen(),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _emailPattern = RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$');
  String? _duplicate;
  bool _hide = true;

  String? _threeChars(String? input, String label) {
    final value = input?.trim() ?? '';
    if (value.isEmpty) return 'Enter your ${label.toLowerCase()}.';
    if (value.length < 3) return '$label must be at least 3 characters.';
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _duplicate = null);
    if (!_form.currentState!.validate()) return;
    if (isEmailAlreadyRegistered(_email.text)) {
      setState(() => _duplicate = 'User already exists');
      _form.currentState!.validate();
      return;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_outline,
          color: Color(0xFF16864A),
          size: 38,
        ),
        title: const Text('Account created'),
        content: const Text('Your account has been created successfully.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String id,
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType? keyboard,
    bool secret = false,
    bool last = false,
    Widget? suffix,
    ValueChanged<String>? onChanged,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(5),
      borderSide: const BorderSide(color: Color(0xFFDBDBDB)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        key: ValueKey(id),
        controller: controller,
        validator: validator,
        keyboardType: keyboard,
        obscureText: secret && _hide,
        autocorrect: !secret,
        enableSuggestions: !secret,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: last ? (_) => _submit() : null,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 14, color: muted),
          errorStyle: const TextStyle(fontSize: 11.5),
          errorMaxLines: 2,
          filled: true,
          fillColor: const Color(0xFFFAFAFA),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 13,
          ),
          border: border,
          enabledBorder: border,
          suffixIcon: suffix,
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in [_name, _username, _email, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFDBDBDB)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 24, 26, 23),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              gradient: const LinearGradient(
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                                colors: [
                                  Color(0xFFF9B344),
                                  Color(0xFFE1306C),
                                  Color(0xFF833AB4),
                                ],
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Instagram',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 42,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.7,
                            color: Color(0xFF141414),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Sign up to see photos and videos\nfrom your friends.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _field(
                          id: 'email',
                          label: 'Email Address',
                          controller: _email,
                          keyboard: TextInputType.emailAddress,
                          onChanged: (_) {
                            if (_duplicate != null) {
                              setState(() => _duplicate = null);
                              _form.currentState!.validate();
                            }
                          },
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (email.isEmpty)
                              return 'Enter your email address.';
                            if (!_emailPattern.hasMatch(email))
                              return 'Enter a valid email address.';
                            return _duplicate;
                          },
                        ),
                        _field(
                          id: 'name',
                          label: 'Full Name',
                          controller: _name,
                          keyboard: TextInputType.name,
                          validator: (text) => _threeChars(text, 'Full name'),
                        ),
                        _field(
                          id: 'username',
                          label: 'Username',
                          controller: _username,
                          validator: (text) => _threeChars(text, 'Username'),
                        ),
                        _field(
                          id: 'password',
                          label: 'Password',
                          controller: _password,
                          secret: true,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty)
                              return 'Enter a password.';
                            if (value.length < 8)
                              return 'Use at least 8 characters.';
                            return null;
                          },
                          suffix: IconButton(
                            tooltip: _hide
                                ? 'Show passwords'
                                : 'Hide passwords',
                            onPressed: () => setState(() => _hide = !_hide),
                            icon: Icon(
                              _hide
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 19,
                            ),
                          ),
                        ),
                        _field(
                          id: 'confirm',
                          label: 'Confirm Password',
                          controller: _confirm,
                          secret: true,
                          last: true,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Confirm your password.';
                            if (value != _password.text)
                              return 'Passwords do not match.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 5),
                        FilledButton(
                          key: const ValueKey('submit'),
                          onPressed: _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: brandBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            minimumSize: const Size.fromHeight(44),
                          ),
                          child: const Text(
                            'Sign up',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'For this demo, no data is sent or saved.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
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
