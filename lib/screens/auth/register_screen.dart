import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fx.dart';
import 'auth_form.dart';
import 'login_screen.dart';
import '../../widgets/app_icons.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await SessionScope.of(context, listen: false).register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
        passwordConfirmation: _confirm.text,
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldErrors = _error?.errors ?? const {};
    final showBanner = _error != null && fieldErrors.isEmpty;

    return AuthFrame(
      title: 'Hisob ochish',
      subtitle: 'Bir daqiqa: ism, email va parol. Keyin til, davlat va kasbingizni tanlaysiz.',
      form: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showBanner) FormErrorBanner(message: _error!.message),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(
                  labelText: 'Ismingiz',
                  errorText: _error?.fieldError('name'),
                  prefixIcon: Glyph(AppIcons.userDuotone),
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Ismingizni kiriting.' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: 'Email',
                  errorText: _error?.fieldError('email'),
                  prefixIcon: Glyph(AppIcons.envelopeSimpleDuotone),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Email manzilini kiriting.';
                  if (!emailPattern.hasMatch(value.trim())) return 'Email manzili noto‘g‘ri.';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _password,
                label: 'Parol (kamida 8 ta belgi)',
                errorText: _error?.fieldError('password'),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: (value) =>
                    value == null || value.length < 8 ? 'Parol kamida 8 ta belgidan iborat bo‘lsin.' : null,
              ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _confirm,
                label: 'Parolni takrorlang',
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (value) => value != _password.text ? 'Parol tasdig‘i mos kelmadi.' : null,
              ),
              const SizedBox(height: 22),
              GradientButton(
                label: 'Ro‘yxatdan o‘tish',
                busy: _busy,
                gradient: AppGradients.navy,
                foreground: Colors.white,
                icon: AppIcons.arrowRightBold,
                iconAfter: true,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Hisobingiz bormi?'),
          TextButton(
            onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen())),
            child: const Text('Kirish'),
          ),
        ],
      ),
    );
  }
}
