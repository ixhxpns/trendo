import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/localizations/app_localisation_singleton.dart';

mixin PasswordValidatorMixin {
  String? validatePassword(String? value, {String? confirmPassword}) {
    final l10n = AppLocalisationSingleton.l10n!;
    if (value == null || value.isEmpty) {
      return l10n.requiredField;
    }
    if (value.length < GeneralConstants.minPasswordLength) {
      return l10n.passwordMustBeCharactersLong(GeneralConstants.minPasswordLength);
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return l10n.passwordShouldIncludeOneUppercaseLetter;
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return l10n.passwordShouldIncludeOneLowercaseLetter;
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return l10n.passwordShouldIncludeOneNumber;
    }
    if (!RegExp(r'[!@#\$%\^&\*]').hasMatch(value)) {
      return l10n.passwordShouldIncludeOneSpecialCharacter;
    }
    if (confirmPassword != null && confirmPassword != value) {
      return l10n.passwordsDoNotMatch;
    }
    return null;
  }
}