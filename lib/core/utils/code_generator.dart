import 'dart:math';

class CodeGenerator {
  CodeGenerator._();

  static final Random _random = Random();

  /// Generates a 4-digit booking verification code (1000..9999).
  static String generate4DigitCode() {
    final value = 1000 + _random.nextInt(9000);
    return value.toString();
  }
}
