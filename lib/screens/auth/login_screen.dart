import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fx.dart';
import 'auth_form.dart';
import 'register_screen.dart';
import '../../widgets/app_icons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await SessionScope.of(context, listen: false).login(email: _email.text, password: _password.text);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final emailError = _error?.fieldError('email');

    return AuthFrame(
      title: 'Qaytganingiz bilan',
      subtitle: 'Darslaringiz kutib turibdi. Hisobingizga kiring.',
      form: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null && emailError == null) FormErrorBanner(message: _error!.message),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: 'Email',
                  errorText: emailError,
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
                label: 'Parol',
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                validator: (value) => value == null || value.isEmpty ? 'Parolni kiriting.' : null,
              ),
              const SizedBox(height: 22),
              GradientButton(
                label: 'Kirish',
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
          const Text('Hisobingiz yo‘qmi?'),
          TextButton(
            onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RegisterScreen())),
            child: const Text('Ro‘yxatdan o‘ting'),
          ),
        ],
      ),
    );
  }
}
