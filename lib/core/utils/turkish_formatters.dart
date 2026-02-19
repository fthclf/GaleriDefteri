import 'package:intl/intl.dart';
import '../constants/app_strings.dart';

/// Turkish-specific formatting utilities for dates, numbers, and currency
class TurkishFormatters {
  // Date formatters
  static final DateFormat _dayMonthYear = DateFormat('dd/MM/yyyy');
  static final DateFormat _dayMonthYearTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _monthYear = DateFormat('MM/yyyy');
  static final DateFormat _dayMonth = DateFormat('dd/MM');
  static final DateFormat _time = DateFormat('HH:mm');
  
  // Number formatters
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'tr_TR',
    symbol: AppStrings.currencySymbol,
    decimalDigits: 0,
  );
  
  static final NumberFormat _decimal = NumberFormat('#,##0.00', 'tr_TR');
  static final NumberFormat _integer = NumberFormat('#,##0', 'tr_TR');
  
  /// Format date as dd/MM/yyyy
  static String formatDate(DateTime date) {
    return _dayMonthYear.format(date);
  }
  
  /// Format date with time as dd/MM/yyyy HH:mm
  static String formatDateTime(DateTime dateTime) {
    return _dayMonthYearTime.format(dateTime);
  }
  
  /// Format date as MM/yyyy
  static String formatMonthYear(DateTime date) {
    return _monthYear.format(date);
  }
  
  /// Format date as dd/MM
  static String formatDayMonth(DateTime date) {
    return _dayMonth.format(date);
  }
  
  /// Format time as HH:mm
  static String formatTime(DateTime dateTime) {
    return _time.format(dateTime);
  }
  
  /// Format relative date (Bugün, Dün, etc.)
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    if (dateOnly == today) {
      return AppStrings.today;
    } else if (dateOnly == yesterday) {
      return AppStrings.yesterday;
    } else if (dateOnly.isAfter(today.subtract(const Duration(days: 7)))) {
      return AppStrings.thisWeek;
    } else {
      return formatDate(date);
    }
  }
  
  /// Format currency amount in Turkish Lira
  static String formatCurrency(double amount) {
    return _currency.format(amount);
  }
  
  /// Format decimal number with Turkish locale
  static String formatDecimal(double number) {
    return _decimal.format(number);
  }
  
  /// Format integer with Turkish locale
  static String formatInteger(int number) {
    return _integer.format(number);
  }
  
  /// Format stock age with appropriate unit
  static String formatStockAge(int days) {
    if (days == 0) {
      return AppStrings.today;
    } else if (days == 1) {
      return '1 ${AppStrings.days}';
    } else {
      return '$days ${AppStrings.days}';
    }
  }
  
  /// Format month name in Turkish
  static String formatMonthName(int month) {
    if (month >= 1 && month <= 12) {
      return AppStrings.months[month - 1];
    }
    return '';
  }
  
  /// Format weekday name in Turkish
  static String formatWeekdayName(int weekday) {
    if (weekday >= 1 && weekday <= 7) {
      return AppStrings.weekdays[weekday - 1];
    }
    return '';
  }
  
  /// Parse Turkish date string (dd/MM/yyyy)
  static DateTime? parseDate(String dateString) {
    try {
      return _dayMonthYear.parse(dateString);
    } catch (e) {
      return null;
    }
  }
  
  /// Parse Turkish currency string
  static double? parseCurrency(String currencyString) {
    try {
      // Remove currency symbol and spaces
      String cleanString = currencyString
          .replaceAll(AppStrings.currencySymbol, '')
          .replaceAll(' ', '')
          .replaceAll(AppStrings.thousandSeparator, '')
          .replaceAll(AppStrings.decimalSeparator, '.');
      
      return double.parse(cleanString);
    } catch (e) {
      return null;
    }
  }
  
  /// Format phone number in Turkish format
  static String formatPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters
    String digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    
    // Handle Turkish mobile numbers
    if (digits.length == 10 && digits.startsWith('5')) {
      // Format as 5XX XXX XX XX
      return '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6, 8)} ${digits.substring(8, 10)}';
    } else if (digits.length == 11 && digits.startsWith('05')) {
      // Remove leading 0 and format
      digits = digits.substring(1);
      return '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6, 8)} ${digits.substring(8, 10)}';
    } else if (digits.length == 13 && digits.startsWith('90')) {
      // Remove country code and format
      digits = digits.substring(2);
      if (digits.startsWith('5')) {
        return '${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6, 8)} ${digits.substring(8, 10)}';
      }
    }
    
    // Return original if can't format
    return phoneNumber;
  }
  
  /// Validate Turkish phone number
  static bool isValidTurkishPhoneNumber(String phoneNumber) {
    String digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    
    // Check various valid formats
    return (digits.length == 10 && digits.startsWith('5')) ||
           (digits.length == 11 && digits.startsWith('05')) ||
           (digits.length == 13 && digits.startsWith('905'));
  }
  
  /// Format Turkish license plate
  static String formatLicensePlate(String plate) {
    // Remove spaces and convert to uppercase
    String cleanPlate = plate.replaceAll(' ', '').toUpperCase();
    
    // Turkish plate format: 34 ABC 123 or 34 AB 1234
    if (cleanPlate.length >= 6) {
      // Try to match Turkish plate pattern
      RegExp platePattern = RegExp(r'^(\d{2})([A-Z]{2,3})(\d{3,4})$');
      Match? match = platePattern.firstMatch(cleanPlate);
      
      if (match != null) {
        return '${match.group(1)} ${match.group(2)} ${match.group(3)}';
      }
    }
    
    // Return original if can't format
    return plate.toUpperCase();
  }
  
  /// Validate Turkish license plate
  static bool isValidTurkishLicensePlate(String plate) {
    String cleanPlate = plate.replaceAll(' ', '').toUpperCase();
    
    // Turkish plate patterns
    RegExp oldPattern = RegExp(r'^\d{2}[A-Z]{2,3}\d{3,4}$');
    RegExp newPattern = RegExp(r'^\d{2}[A-Z]{1,3}\d{2,4}$');
    
    return oldPattern.hasMatch(cleanPlate) || newPattern.hasMatch(cleanPlate);
  }
  
  /// Get appropriate stock age color based on days
  static String getStockAgeStatus(int days) {
    if (days >= 90) {
      return 'critical'; // Red
    } else if (days >= 60) {
      return 'warning'; // Orange
    } else if (days >= 30) {
      return 'caution'; // Yellow
    } else {
      return 'normal'; // Green
    }
  }
  
  /// Format profit/loss with appropriate sign and color indication
  static Map<String, dynamic> formatProfitLoss(double amount) {
    bool isProfit = amount >= 0;
    String formattedAmount = formatCurrency(amount.abs());
    
    return {
      'amount': formattedAmount,
      'isProfit': isProfit,
      'label': isProfit ? AppStrings.profit : AppStrings.loss,
      'sign': isProfit ? '+' : '-',
    };
  }
  
  /// Format large numbers with K, M suffixes
  static String formatCompactNumber(double number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return formatInteger(number.toInt());
    }
  }
}