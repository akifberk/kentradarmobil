import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../core/validators.dart';
import '../../widgets/app_scope.dart';
import '../../widgets/auth_scaffold.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AuthScaffold(
      title: 'Şifremi Unuttum',
      subtitle: 'Kayıtlı e-posta adresinize sıfırlama bağlantısı gönderilir',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'E-posta', prefixIcon: Icon(Icons.mail)),
              keyboardType: TextInputType.emailAddress,
              validator: FormValidators.email,
            ),
            if (controller.error != null) ...[
              const SizedBox(height: 12),
              Text(controller.error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: controller.loading ? null : () => _submit(controller),
              child: Text(controller.loading ? 'Gönderiliyor...' : 'Sıfırlama İsteği Gönder'),
            ),
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Giriş ekranına dön')),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(AppController controller) async {
    if (!_formKey.currentState!.validate()) return;
    await controller.resetPassword(_email.text.trim());
    if (!mounted) return;
    if (controller.error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Şifre sıfırlama isteği gönderildi. E-postanızı kontrol edin.')),
      );
      Navigator.of(context).pop();
    }
  }
}
