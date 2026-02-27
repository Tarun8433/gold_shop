class Validators {
  // Check if the input is a valid email
  static bool isEmail(String input) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(input.trim());
  }

  // Check if the input is a valid phone number
  static bool isPhone(String input) {
    // Remove common phone number characters for validation
    final cleanedInput = input.trim().replaceAll(RegExp(r'[\s\-\(\)\+]'), '');

    // Check if it's all digits and has at least 10 digits
    final phoneRegex = RegExp(r'^\d{10,}$');
    return phoneRegex.hasMatch(cleanedInput);
  }

  // Detect if input is email or phone
  static String detectInputType(String input) {
    if (isEmail(input)) {
      return 'email';
    } else if (isPhone(input)) {
      return 'phone';
    }
    return 'unknown';
  }

  // Clean phone number (remove spaces, dashes, parentheses)
  static String cleanPhoneNumber(String phone) {
    return phone.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
  }
}
