import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../core/validators.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/auth_scaffold.dart';
import 'forgot_password_view.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AuthScaffold(
      title: 'KentRadar',
      subtitle: 'Hesabınıza giriş yapın',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _username,
              decoration: const InputDecoration(
                labelText: 'Kullanıcı adı',
                prefixIcon: Icon(Icons.person),
              ),
              validator: FormValidators.username,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(
                labelText: 'Şifre',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
              validator: FormValidators.password,
            ),
            if (controller.error != null) ...[
              const SizedBox(height: 12),
              SelectableText(
                controller.error!,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: controller.loading ? null : () => _submit(controller),
              child: Text(controller.loading ? 'Bekleyin...' : 'Giriş Yap'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ForgotPasswordView()),
              ),
              child: const Text('Şifremi unuttum'),
            ),
            TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const RegisterView())),
              child: const Text('Yeni hesap oluştur'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(AppController controller) async {
    if (!_formKey.currentState!.validate()) return;
    await controller.login(_username.text.trim(), _password.text);
  }
}
