String? validateEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Email wajib diisi';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
    return 'Format email belum benar';
  }
  return null;
}

String? validatePassword(String? v) =>
    (v == null || v.length < 8) ? 'Kata sandi minimal 8 karakter' : null;

String? validateName(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Nama lengkap wajib diisi';
  if (s.length < 2) return 'Nama terlalu pendek';
  return null;
}

String? validateConfirmPassword(String? v, String password) {
  if (v == null || v.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
  if (v != password) return 'Kata sandi tidak cocok';
  return null;
}

/// Wrapper class jika ada file yang memanggil memakai prefix `Validators.`
class Validators {
  Validators._();

  static String? email(String? v) => validateEmail(v);
  static String? password(String? v) => validatePassword(v);
  static String? name(String? v) => validateName(v);
  static String? confirmPassword(String? v, String password) =>
      validateConfirmPassword(v, password);
}