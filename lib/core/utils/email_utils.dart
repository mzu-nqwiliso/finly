abstract final class EmailUtils {
  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?'
    r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?)+$',
  );

  static String? normalize(String value) {
    final email = value.trim();

    if (email.isEmpty || email.length > 254) {
      return null;
    }

    if (!_emailPattern.hasMatch(email)) {
      return null;
    }

    final localPart = email.split('@').first;

    if (localPart.length > 64 ||
        localPart.startsWith('.') ||
        localPart.endsWith('.') ||
        localPart.contains('..')) {
      return null;
    }

    return email;
  }

  static bool isValid(String value) {
    return normalize(value) != null;
  }
}
