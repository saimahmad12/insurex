abstract final class DecisionReasonValidator {
  static const int minimumLength = 10;

  static String? validate(String? value) {
    final String reason = value?.trim() ?? '';
    if (reason.isEmpty) {
      return 'Enter a reason.';
    }
    if (reason.length < minimumLength) {
      return 'Reason must contain at least $minimumLength characters.';
    }
    return null;
  }
}
