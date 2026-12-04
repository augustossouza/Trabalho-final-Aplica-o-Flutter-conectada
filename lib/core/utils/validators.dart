class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Informe o e-mail.';
    if (!RegExp(r'^.+@.+\..+$').hasMatch(value.trim())) {
      return 'E-mail inválido.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Informe a senha.';
    if (value.length < 6) return 'A senha deve ter pelo menos 6 caracteres.';
    return null;
  }

  static String? requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Informe $label.';
    return null;
  }

  static bool isValidYear(String value) {
    if (value.isEmpty) return true;
    final year = int.tryParse(value);
    return year != null && year >= 0 && year <= DateTime.now().year + 1;
  }
}
