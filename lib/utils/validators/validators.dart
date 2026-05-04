import '../../config/constants.dart';

class Validators {
  // Phone validation
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    // Simple phone validation - at least 10 digits
    final phoneRegex = RegExp(r'^[+]?[0-9\s]{10,}$');
    if (!phoneRegex.hasMatch(value)) {
      return ErrorMessages.invalidPhoneNumber;
    }
    return null;
  }

  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return ErrorMessages.invalidEmail;
    }
    return null;
  }

  // Age validation
  static String? validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    try {
      final age = int.parse(value);
      if (age < 18 || age > 70) {
        return ErrorMessages.invalidAge;
      }
    } catch (e) {
      return ErrorMessages.invalidAge;
    }
    return null;
  }

  // Blood group validation
  static String? validateBloodGroup(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    const validGroups = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];
    if (!validGroups.contains(value)) {
      return 'Invalid blood group';
    }
    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (value.length > 100) {
      return 'Name must be less than 100 characters';
    }
    return null;
  }

  // Location validation
  static String? validateLocation(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    if (value.length < 3) {
      return 'Location must be at least 3 characters';
    }
    return null;
  }

  // Units validation
  static String? validateUnits(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    try {
      final units = int.parse(value);
      if (units < 1 || units > 5) {
        return ErrorMessages.invalidUnits;
      }
    } catch (e) {
      return ErrorMessages.invalidUnits;
    }
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    if (value.length < 6) {
      return ErrorMessages.weakPassword;
    }
    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? value, String password) {
    final passwordError = validatePassword(value);
    if (passwordError != null) return passwordError;
    if (value != password) {
      return ErrorMessages.passwordMismatch;
    }
    return null;
  }

  // Generic required field validation
  static String? validateRequired(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Date validation
  static String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    try {
      DateTime.parse(value);
    } catch (e) {
      return 'Invalid date format';
    }
    return null;
  }

  // URL validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return ErrorMessages.fieldRequired;
    }
    try {
      Uri.parse(value);
    } catch (e) {
      return 'Invalid URL';
    }
    return null;
  }
}
