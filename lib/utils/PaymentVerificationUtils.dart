class PaymentVerificationUtils {
  /// Compares two names, allowing for different word orders and missing middle names.
  static bool doNamesMatch(String? accountName, String? registeredName) {
    if (accountName == null || registeredName == null) return false;

    final accountNameParts = _extractNameParts(accountName);
    final registeredNameParts = _extractNameParts(registeredName);

    if (accountNameParts.isEmpty || registeredNameParts.isEmpty) return false;

    // A match is successful if all words in the shorter name exist in the longer name
    return accountNameParts.containsAll(registeredNameParts) || 
           registeredNameParts.containsAll(accountNameParts);
  }

  /// Normalizes a string and splits it into a Set of individual, uppercase words.
  static Set<String> _extractNameParts(String name) {
    return name
        .toUpperCase()
        .trim()
        .replaceAll('-', ' ') // Treat hyphenated names like "Osei-Tutu" as separate words
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toSet();
  }
}