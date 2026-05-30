import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../core/validators.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/auth_scaffold.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirm = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _passwordConfirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AuthScaffold(
      title: 'Kayıt Ol',
      subtitle: 'KentRadar hesabı oluşturun',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _username,
              decoration: const InputDecoration(labelText: 'Kullanıcı adı', prefixIcon: Icon(Icons.person)),
              validator: FormValidators.username,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'E-posta', prefixIcon: Icon(Icons.mail)),
              keyboardType: TextInputType.emailAddress,
              validator: FormValidators.email,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Telefon (isteğe bağlı)', prefixIcon: Icon(Icons.phone)),
              keyboardType: TextInputType.phone,
              validator: FormValidators.phone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Şifre', prefixIcon: Icon(Icons.lock)),
              obscureText: true,
              validator: FormValidators.password,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordConfirm,
              decoration: const InputDecoration(labelText: 'Şifre tekrar', prefixIcon: Icon(Icons.lock_outline)),
              obscureText: true,
              validator: (value) {
                if (value != _password.text) return 'Şifreler eşleşmiyor';
                return FormValidators.password(value);
              },
            ),
            if (controller.error != null) ...[
              const SizedBox(height: 12),
              Text(controller.error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: controller.loading ? null : () => _submit(controller),
              child: Text(controller.loading ? 'Kaydediliyor...' : 'Kayıt Ol'),
            ),
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Giriş ekranına dön')),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(AppController controller) async {
    if (!_formKey.currentState!.validate()) return;
    await controller.register(
      _username.text.trim(),
      _email.text.trim(),
      _password.text,
      _phone.text.trim(),
    );
    if (!mounted) return;
    if (controller.isLoggedIn) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}
