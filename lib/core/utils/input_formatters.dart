import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'turkish_formatters.dart';

/// Custom input formatters for Turkish locale and galeri-specific needs
class TurkishInputFormatters {
  /// Formatter for Turkish phone numbers (5XX XXX XX XX)
  static TextInputFormatter phoneNumber() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      // Only allow digits
      String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
      
      // Limit to 10 digits for Turkish mobile
      if (digits.length > 10) {
        digits = digits.substring(0, 10);
      }
      
      // Format as 5XX XXX XX XX
      String formatted = '';
      if (digits.isNotEmpty) {
        if (digits.length <= 3) {
          formatted = digits;
        } else if (digits.length <= 6) {
          formatted = '${digits.substring(0, 3)} ${digits.substring(3)}';
        } else if (digits.length <= 8) {
          formatted = '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
        } else {
          formatted = '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6, 8)} ${digits.substring(8)}';
        }
      }
      
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }
  
  /// Formatter for Turkish license plates (34 ABC 123)
  static TextInputFormatter licensePlate() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      String text = newValue.text.toUpperCase().replaceAll(' ', '');
      
      // Limit length
      if (text.length > 8) {
        text = text.substring(0, 8);
      }
      
      String formatted = '';
      if (text.isNotEmpty) {
        // Add spaces for readability: 34 ABC 123
        if (text.length <= 2) {
          formatted = text;
        } else if (text.length <= 5) {
          formatted = '${text.substring(0, 2)} ${text.substring(2)}';
        } else {
          formatted = '${text.substring(0, 2)} ${text.substring(2, 5)} ${text.substring(5)}';
        }
      }
      
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }
  
  /// Formatter for Turkish currency (₺)
  static TextInputFormatter currency() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      // Only allow digits
      String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
      
      if (digits.isEmpty) {
        return const TextEditingValue(text: '');
      }
      
      // Convert to number and format
      int amount = int.parse(digits);
      String formatted = TurkishFormatters.formatInteger(amount);
      
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }
  
  /// Formatter for year input (4 digits)
  static TextInputFormatter year() {
    return FilteringTextInputFormatter.allow(RegExp(r'[0-9]'));
  }
  
  /// Formatter for Turkish names (allows Turkish characters)
  static TextInputFormatter turkishName() {
    return FilteringTextInputFormatter.allow(
      RegExp(r'[a-zA-ZçÇğĞıİöÖşŞüÜ\s]'),
    );
  }
  
  /// Formatter for vehicle brand/model (allows Turkish characters and numbers)
  static TextInputFormatter vehicleText() {
    return FilteringTextInputFormatter.allow(
      RegExp(r'[a-zA-Z0-9çÇğĞıİöÖşŞüÜ\s\-\.]'),
    );
  }
  
  /// Formatter for decimal numbers with Turkish locale
  static TextInputFormatter decimal() {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      String text = newValue.text;
      
      // Replace comma with dot for internal processing
      text = text.replaceAll(',', '.');
      
      // Validate decimal format
      if (text.isEmpty || RegExp(r'^\d*\.?\d*$').hasMatch(text)) {
        return TextEditingValue(
          text: text.replaceAll('.', ','), // Display with comma
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
      
      return oldValue;
    });
  }
  
  /// Formatter for OTP codes (6 digits)
  static TextInputFormatter otpCode() {
    return FilteringTextInputFormatter.allow(RegExp(r'[0-9]'));
  }
}

/// Validators for Turkish locale and galeri-specific needs
class TurkishValidators {
  /// Validate Turkish phone number
  static String? phoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Telefon numarası gerekli';
    }
    
    if (!TurkishFormatters.isValidTurkishPhoneNumber(value)) {
      return 'Geçersiz telefon numarası';
    }
    
    return null;
  }
  
  /// Validate Turkish license plate
  static String? licensePlate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Plaka gerekli';
    }
    
    if (!TurkishFormatters.isValidTurkishLicensePlate(value)) {
      return 'Geçersiz plaka formatı';
    }
    
    return null;
  }
  
  /// Validate required field
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null ? '$fieldName gerekli' : 'Bu alan gerekli';
    }
    return null;
  }
  
  /// Validate currency amount
  static String? currency(String? value) {
    if (value == null || value.isEmpty) {
      return 'Fiyat gerekli';
    }
    
    double? amount = TurkishFormatters.parseCurrency(value);
    if (amount == null || amount < 0) {
      return 'Geçersiz fiyat';
    }
    
    return null;
  }
  
  /// Validate year
  static String? year(String? value) {
    if (value == null || value.isEmpty) {
      return 'Yıl gerekli';
    }
    
    int? year = int.tryParse(value);
    if (year == null || year < 1900 || year > DateTime.now().year + 1) {
      return 'Geçersiz yıl';
    }
    
    return null;
  }
  
  /// Validate OTP code
  static String? otpCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Doğrulama kodu gerekli';
    }
    
    if (value.length != 6 || !RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'Doğrulama kodu 6 haneli olmalı';
    }
    
    return null;
  }
  
  /// Validate Turkish name
  static String? turkishName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ad gerekli';
    }
    
    if (value.trim().length < 2) {
      return 'Ad en az 2 karakter olmalı';
    }
    
    return null;
  }
  
  /// Validate vehicle brand/model
  static String? vehicleText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName gerekli';
    }
    
    if (value.trim().length < 2) {
      return '$fieldName en az 2 karakter olmalı';
    }
    
    return null;
  }
}

// Legacy formatters for backward compatibility
class TurkishPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TurkishInputFormatters.phoneNumber().formatEditUpdate(oldValue, newValue);
  }
}

class TurkishPhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TurkishInputFormatters.phoneNumber().formatEditUpdate(oldValue, newValue);
  }
}

class PriceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TurkishInputFormatters.currency().formatEditUpdate(oldValue, newValue);
  }
}