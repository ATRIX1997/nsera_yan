/// Validation des formulaires auth (testable sans UI).
abstract final class AuthValidators {
  static final RegExp _emailLoose = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Pseudo affiché (métadonnées profil).
  static String? displayNameError(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return 'Le pseudo est requis';
    }
    if (v.length < 2) {
      return 'Au moins 2 caractères';
    }
    if (v.length > 32) {
      return '32 caractères maximum';
    }
    if (RegExp(r'[<>]').hasMatch(v)) {
      return 'Caractères < et > interdits';
    }
    return null;
  }

  /// Téléphone (stocké en métadonnée ; chiffres et espaces + + autorisés).
  static String? phoneError(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Le numéro est requis';
    }
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8 || digits.length > 15) {
      return 'Numéro invalide (8 à 15 chiffres)';
    }
    return null;
  }

  /// Téléphone si renseigné (champ optionnel).
  static String? phoneErrorOptional(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return null;
    }
    return phoneError(value);
  }

  /// Pseudo si renseigné (champ optionnel).
  static String? displayNameErrorOptional(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return null;
    }
    return displayNameError(value);
  }

  /// `null` si valide, sinon message d’erreur court.
  static String? emailError(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return 'L’email est requis';
    }
    if (!_emailLoose.hasMatch(v)) {
      return 'Format d’email invalide';
    }
    return null;
  }

  static String? passwordError(String? value, {int minLength = 8}) {
    final v = value ?? '';
    if (v.isEmpty) {
      return 'Le mot de passe est requis';
    }
    if (v.length < minLength) {
      return 'Au moins $minLength caractères';
    }
    return null;
  }

  static String? confirmPasswordError(String? password, String? confirm) {
    final p = password ?? '';
    final c = confirm ?? '';
    if (c.isEmpty) {
      return 'Confirmez le mot de passe';
    }
    if (p != c) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }
}
