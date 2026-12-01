// Form validators shared by the Sign Up and Login screens.
class Validators {
  // name@domain.tld
  // - name: letters, digits and . _ % + -
  // - domain: one or more parts like "gmail" or "kfupm.edu"
  // - tld: at least 2 letters, like "com" or "sa"
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );

  static bool isValidEmail(String email) {
    final value = email.trim();

    // Extra checks the pattern does not cover: no ".." anywhere,
    // and the name cannot start or end with a dot
    if (value.contains('..')) return false;
    final name = value.split('@').first;
    if (name.startsWith('.') || name.endsWith('.')) return false;

    return _emailPattern.hasMatch(value);
  }

  // Returns an error message, or null if the email is fine
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!isValidEmail(value)) {
      return 'Please enter a valid email, like name@example.com';
    }
    return null;
  }
}
