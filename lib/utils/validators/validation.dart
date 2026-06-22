/// Postal-code formats supported by [Validator.validatePostalCode].
enum PostalCodeFormat { us, uk, canada, numeric, alphanumeric }

/// Form validation utilities. Each validator returns null when valid,
/// or a user-facing error message when invalid.
class Validator {
  Validator._();

  static String? validateEmptyText(String? fieldName, String? value) {
    if (value == null || value.isEmpty) return '$fieldName Is Required.';
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email Is Required.';
    final re = RegExp(r'^[\w\+\-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!re.hasMatch(value)) return 'Invalid Email Address.';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password Is Required.';
    if (value.length < 6) return 'Password Must Be At Least 6 Characters.';
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password Must Contain At Least One Uppercase Letter.';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password Must Contain At Least One Number.';
    }
    if (!value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'Password Must Contain At Least One Special Character.';
    }
    return null;
  }

  /// Phone validator (ITU-T E.164 max 15 digits by default).
  static String? validatePhoneNumber(
    String? value, {
    int minDigits = 7,
    int maxDigits = 15,
  }) {
    if (value == null || value.isEmpty) return 'Phone Number Is Required.';
    final digits = value.replaceAll(RegExp(r'[\s\-()+ ]'), '');
    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Phone Number Can Only Contain Digits.';
    }
    if (digits.length < minDigits) {
      return 'Phone Number Must Be At Least $minDigits Digits.';
    }
    if (digits.length > maxDigits) {
      return 'Phone Number Cannot Exceed $maxDigits Digits.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) return 'Confirm Password Is Required.';
    if (value != password) return 'Passwords Do Not Match.';
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) return 'Name Is Required.';
    if (value.length < 3) return 'Name Must Be At Least 3 Characters.';
    if (value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'Name Cannot Contain Special Characters.';
    }
    return null;
  }

  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) return 'Address Is Required.';
    if (value.length < 10) return 'Address Must Be At Least 10 Characters.';
    if (value.length > 100) {
      return 'Address Cannot Be More Than 100 Characters.';
    }
    if (value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'Address Cannot Contain Special Characters.';
    }
    return null;
  }

  static String? validateCity(String? value) {
    if (value == null || value.isEmpty) return 'City Is Required.';
    if (value.length < 3) return 'City Must Be At Least 3 Characters.';
    if (value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'City Cannot Contain Special Characters.';
    }
    return null;
  }

  static String? validateState(String? value) {
    if (value == null || value.isEmpty) return 'State Is Required.';
    if (value.length < 3) return 'State Must Be At Least 3 Characters.';
    if (value.length > 100) return 'State Cannot Exceed 100 Characters.';
    if (value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'State Cannot Contain Special Characters.';
    }
    return null;
  }

  static String? validateCountry(String? value) {
    if (value == null || value.isEmpty) return 'Country Is Required.';
    if (value.length < 3) return 'Country Must Be At Least 3 Characters.';
    if (value.length > 100) return 'Country Cannot Exceed 100 Characters.';
    if (value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
      return 'Country Cannot Contain Special Characters.';
    }
    return null;
  }

  /// Locale-aware postal code validator.
  static String? validatePostalCode(
    String? value, {
    PostalCodeFormat format = PostalCodeFormat.numeric,
    int minLength = 3,
    int maxLength = 10,
  }) {
    if (value == null || value.isEmpty) return 'Postal Code Is Required.';
    final trimmed = value.trim();

    switch (format) {
      case PostalCodeFormat.us:
        if (!RegExp(r'^\d{5}(-\d{4})?$').hasMatch(trimmed)) {
          return 'Invalid US Zip Code. Use 12345 or 12345-6789.';
        }
      case PostalCodeFormat.uk:
        if (!RegExp(r'^[A-Z]{1,2}\d[A-Z\d]?\s*\d[A-Z]{2}$',
                caseSensitive: false)
            .hasMatch(trimmed)) {
          return 'Invalid UK Postcode format.';
        }
      case PostalCodeFormat.canada:
        if (!RegExp(r'^[A-Z]\d[A-Z]\s*\d[A-Z]\d$', caseSensitive: false)
            .hasMatch(trimmed)) {
          return 'Invalid Canadian Postal Code. Use A1A 1A1.';
        }
      case PostalCodeFormat.numeric:
        final digits = trimmed.replaceAll(RegExp(r'\s'), '');
        if (!RegExp(r'^\d+$').hasMatch(digits)) {
          return 'Postal Code Must Contain Only Digits.';
        }
        if (digits.length < minLength) {
          return 'Postal Code Must Be At Least $minLength Digits.';
        }
        if (digits.length > maxLength) {
          return 'Postal Code Cannot Exceed $maxLength Digits.';
        }
      case PostalCodeFormat.alphanumeric:
        final cleaned = trimmed.replaceAll(RegExp(r'\s'), '');
        if (!RegExp(r'^[A-Z0-9]+$', caseSensitive: false).hasMatch(cleaned)) {
          return 'Postal Code Can Only Contain Letters And Digits.';
        }
        if (cleaned.length < minLength) {
          return 'Postal Code Must Be At Least $minLength Characters.';
        }
        if (cleaned.length > maxLength) {
          return 'Postal Code Cannot Exceed $maxLength Characters.';
        }
    }

    return null;
  }

  static String? validateWeight(double? value) {
    if (value == null) return null;
    if (value < 20 || value > 500) {
      return 'Weight must be between 20 and 500 kg';
    }
    return null;
  }

  static String? validateHeight(double? value) {
    if (value == null) return null;
    if (value < 50 || value > 300) {
      return 'Height must be between 50 and 300 cm';
    }
    return null;
  }
}
