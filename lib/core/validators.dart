class FormValidators {
  static String? required(String? value, {String label = 'Bu alan'}) {
    if (value == null || value.trim().isEmpty) return '$label zorunlu';
    return null;
  }

  static String? username(String? value) {
    final requiredError = required(value, label: 'Kullanıcı adı');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 3) return 'Kullanıcı adı en az 3 karakter olmalı';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, label: 'E-posta');
    if (requiredError != null) return requiredError;
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(value!.trim())) return 'Geçerli bir e-posta yazın';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Şifre zorunlu';
    if (value.length < 8) return 'Şifre en az 8 karakter olmalı';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Geçerli bir telefon numarası yazın';
    return null;
  }
}
