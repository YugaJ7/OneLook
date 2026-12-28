/// What a new password must contain.
enum PasswordRule {
  length('At least 8 characters'),
  mixedCase('Both uppercase and lowercase characters'),
  numberOrSymbol('At least one number or symbol');

  final String label;

  const PasswordRule(this.label);

  static final _mixedCase = RegExp(r'(?=.*[a-z])(?=.*[A-Z])');
  static final _numberOrSymbol = RegExp(r'[^A-Za-z\s]');

  bool isMetBy(String password) => switch (this) {
        PasswordRule.length => password.length >= 8,
        PasswordRule.mixedCase => _mixedCase.hasMatch(password),
        PasswordRule.numberOrSymbol => _numberOrSymbol.hasMatch(password),
      };

  static bool allMetBy(String password) =>
      values.every((rule) => rule.isMetBy(password));
}
