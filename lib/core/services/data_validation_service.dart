import 'package:flutter/foundation.dart';
import '../errors/exceptions.dart';
import '../constants/app_strings.dart';
import 'error_handling_service.dart';

/// Comprehensive data validation service for all entry points
class DataValidationService {
  /// Validate vehicle data before creation or update
  static ValidationResult validateVehicleData(Map<String, dynamic> data, {bool isUpdate = false}) {
    final errors = <String, String>{};
    final warnings = <String>[];

    // Required field validation
    if (!isUpdate || data.containsKey('plaka')) {
      final plaka = data['plaka']?.toString().trim();
      if (plaka == null || plaka.isEmpty) {
        errors['plaka'] = AppStrings.requiredField;
      } else {
        final plakaError = ErrorHandlingService.validateField(plaka, FieldValidationType.plaka);
        if (plakaError != null) {
          errors['plaka'] = plakaError;
        }
      }
    }

    if (!isUpdate || data.containsKey('marka')) {
      final marka = data['marka']?.toString().trim();
      if (marka == null || marka.isEmpty) {
        errors['marka'] = AppStrings.requiredField;
      } else if (marka.length < 2) {
        errors['marka'] = 'Marka en az 2 karakter olmalı';
      } else if (marka.length > 30) {
        errors['marka'] = 'Marka en fazla 30 karakter olabilir';
      }
    }

    if (!isUpdate || data.containsKey('model')) {
      final model = data['model']?.toString().trim();
      if (model == null || model.isEmpty) {
        errors['model'] = AppStrings.requiredField;
      } else if (model.length < 1) {
        errors['model'] = 'Model en az 1 karakter olmalı';
      } else if (model.length > 50) {
        errors['model'] = 'Model en fazla 50 karakter olabilir';
      }
    }

    if (!isUpdate || data.containsKey('modelYili')) {
      final modelYili = data['modelYili'];
      if (modelYili == null) {
        errors['modelYili'] = AppStrings.requiredField;
      } else {
        final yearError = ErrorHandlingService.validateField(
          modelYili.toString(), 
          FieldValidationType.year,
        );
        if (yearError != null) {
          errors['modelYili'] = yearError;
        }
      }
    }

    if (!isUpdate || data.containsKey('alisFiyati')) {
      final alisFiyati = data['alisFiyati'];
      if (alisFiyati == null) {
        errors['alisFiyati'] = AppStrings.requiredField;
      } else {
        final priceError = ErrorHandlingService.validateField(
          alisFiyati.toString(), 
          FieldValidationType.price,
        );
        if (priceError != null) {
          errors['alisFiyati'] = priceError;
        }
      }
    }

    // Optional field validation
    if (data.containsKey('satisFiyati') && data['satisFiyati'] != null) {
      final satisFiyati = data['satisFiyati'];
      final priceError = ErrorHandlingService.validateField(
        satisFiyati.toString(), 
        FieldValidationType.price,
      );
      if (priceError != null) {
        errors['satisFiyati'] = priceError;
      } else {
        // Check if sale price is reasonable compared to purchase price
        final alisFiyati = data['alisFiyati'];
        if (alisFiyati != null && satisFiyati < alisFiyati * 0.5) {
          warnings.add('Satış fiyatı alış fiyatının yarısından az');
        }
      }
    }

    // Status validation
    if (data.containsKey('durum')) {
      final durum = data['durum']?.toString();
      const validStatuses = ['stokta', 'rezerve', 'satildi'];
      if (durum != null && !validStatuses.contains(durum)) {
        errors['durum'] = 'Geçersiz araç durumu';
      }

      // If status is sold, sale price is required
      if (durum == 'satildi' && (data['satisFiyati'] == null || data['satisFiyati'] <= 0)) {
        errors['satisFiyati'] = 'Satıldı durumu için satış fiyatı gerekli';
      }
    }

    // Notes validation
    if (data.containsKey('notlar') && data['notlar'] != null) {
      final notlar = data['notlar'].toString();
      if (notlar.length > 1000) {
        errors['notlar'] = 'Notlar en fazla 1000 karakter olabilir';
      }
    }

    // Photos validation
    if (data.containsKey('fotograflar') && data['fotograflar'] != null) {
      final fotograflar = data['fotograflar'];
      if (fotograflar is List && fotograflar.length > 10) {
        warnings.add('10\'dan fazla fotoğraf performansı etkileyebilir');
      }
    }

    // Business logic validation
    _validateVehicleBusinessLogic(data, errors, warnings);

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Validate customer data before creation or update
  static ValidationResult validateCustomerData(Map<String, dynamic> data, {bool isUpdate = false}) {
    final errors = <String, String>{};
    final warnings = <String>[];

    // Required field validation
    if (!isUpdate || data.containsKey('ad')) {
      final ad = data['ad']?.toString().trim();
      if (ad == null || ad.isEmpty) {
        errors['ad'] = AppStrings.requiredField;
      } else {
        final nameError = ErrorHandlingService.validateField(ad, FieldValidationType.name);
        if (nameError != null) {
          errors['ad'] = nameError;
        }
      }
    }

    if (!isUpdate || data.containsKey('telefon')) {
      final telefon = data['telefon']?.toString().trim();
      if (telefon == null || telefon.isEmpty) {
        errors['telefon'] = AppStrings.requiredField;
      } else {
        final phoneError = ErrorHandlingService.validateField(telefon, FieldValidationType.phoneNumber);
        if (phoneError != null) {
          errors['telefon'] = phoneError;
        }
      }
    }

    // Optional field validation
    if (data.containsKey('ilgilenilenAraclar') && data['ilgilenilenAraclar'] != null) {
      final ilgilenilenAraclar = data['ilgilenilenAraclar'];
      if (ilgilenilenAraclar is List && ilgilenilenAraclar.length > 20) {
        warnings.add('Çok fazla ilgilenilen araç performansı etkileyebilir');
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Validate meeting data before creation or update
  static ValidationResult validateMeetingData(Map<String, dynamic> data, {bool isUpdate = false}) {
    final errors = <String, String>{};
    final warnings = <String>[];

    // Required field validation
    if (!isUpdate || data.containsKey('customerId')) {
      final customerId = data['customerId']?.toString().trim();
      if (customerId == null || customerId.isEmpty) {
        errors['customerId'] = 'Müşteri seçimi gerekli';
      }
    }

    if (!isUpdate || data.containsKey('vehicleId')) {
      final vehicleId = data['vehicleId']?.toString().trim();
      if (vehicleId == null || vehicleId.isEmpty) {
        errors['vehicleId'] = 'Araç seçimi gerekli';
      }
    }

    if (!isUpdate || data.containsKey('notlar')) {
      final notlar = data['notlar']?.toString().trim();
      if (notlar == null || notlar.isEmpty) {
        errors['notlar'] = 'Görüşme notları gerekli';
      } else if (notlar.length < 10) {
        warnings.add('Görüşme notları çok kısa');
      } else if (notlar.length > 1000) {
        errors['notlar'] = 'Görüşme notları en fazla 1000 karakter olabilir';
      }
    }

    // Optional field validation
    if (data.containsKey('pazarlikBilgisi') && data['pazarlikBilgisi'] != null) {
      final pazarlikBilgisi = data['pazarlikBilgisi'].toString();
      if (pazarlikBilgisi.length > 500) {
        errors['pazarlikBilgisi'] = 'Pazarlık bilgisi en fazla 500 karakter olabilir';
      }
    }

    // Date validation
    if (data.containsKey('gorusmeTarihi') && data['gorusmeTarihi'] != null) {
      final gorusmeTarihi = data['gorusmeTarihi'];
      DateTime? meetingDate;
      
      if (gorusmeTarihi is String) {
        meetingDate = DateTime.tryParse(gorusmeTarihi);
      } else if (gorusmeTarihi is DateTime) {
        meetingDate = gorusmeTarihi;
      }

      if (meetingDate == null) {
        errors['gorusmeTarihi'] = 'Geçersiz görüşme tarihi';
      } else {
        final now = DateTime.now();
        if (meetingDate.isAfter(now.add(const Duration(days: 30)))) {
          warnings.add('Görüşme tarihi çok ileri bir tarih');
        }
        if (meetingDate.isBefore(now.subtract(const Duration(days: 365)))) {
          warnings.add('Görüşme tarihi çok eski bir tarih');
        }
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Validate expense data before creation or update
  static ValidationResult validateExpenseData(Map<String, dynamic> data, {bool isUpdate = false}) {
    final errors = <String, String>{};
    final warnings = <String>[];

    // Required field validation
    if (!isUpdate || data.containsKey('aciklama')) {
      final aciklama = data['aciklama']?.toString().trim();
      if (aciklama == null || aciklama.isEmpty) {
        errors['aciklama'] = AppStrings.requiredField;
      } else if (aciklama.length < 3) {
        errors['aciklama'] = 'Açıklama en az 3 karakter olmalı';
      } else if (aciklama.length > 200) {
        errors['aciklama'] = 'Açıklama en fazla 200 karakter olabilir';
      }
    }

    if (!isUpdate || data.containsKey('amount')) {
      final amount = data['amount'];
      if (amount == null) {
        errors['amount'] = AppStrings.requiredField;
      } else {
        final priceError = ErrorHandlingService.validateField(
          amount.toString(), 
          FieldValidationType.price,
        );
        if (priceError != null) {
          errors['amount'] = priceError;
        } else if (amount > 100000) {
          warnings.add('Masraf tutarı çok yüksek');
        }
      }
    }

    if (!isUpdate || data.containsKey('tur')) {
      final tur = data['tur']?.toString();
      const validTypes = ['ekspertiz', 'bakim', 'vergi', 'sigorta', 'diger'];
      if (tur == null || tur.isEmpty) {
        errors['tur'] = 'Masraf türü seçimi gerekli';
      } else if (!validTypes.contains(tur)) {
        errors['tur'] = 'Geçersiz masraf türü';
      }
    }

    // Date validation
    if (data.containsKey('tarih') && data['tarih'] != null) {
      final tarih = data['tarih'];
      DateTime? expenseDate;
      
      if (tarih is String) {
        expenseDate = DateTime.tryParse(tarih);
      } else if (tarih is DateTime) {
        expenseDate = tarih;
      }

      if (expenseDate == null) {
        errors['tarih'] = 'Geçersiz masraf tarihi';
      } else {
        final now = DateTime.now();
        if (expenseDate.isAfter(now)) {
          errors['tarih'] = 'Masraf tarihi gelecek bir tarih olamaz';
        }
        if (expenseDate.isBefore(now.subtract(const Duration(days: 365 * 5)))) {
          warnings.add('Masraf tarihi çok eski');
        }
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Validate authentication data
  static ValidationResult validateAuthData(Map<String, dynamic> data) {
    final errors = <String, String>{};
    final warnings = <String>[];

    if (data.containsKey('phoneNumber')) {
      final phoneNumber = data['phoneNumber']?.toString().trim();
      if (phoneNumber == null || phoneNumber.isEmpty) {
        errors['phoneNumber'] = AppStrings.requiredField;
      } else {
        final phoneError = ErrorHandlingService.validateField(phoneNumber, FieldValidationType.phoneNumber);
        if (phoneError != null) {
          errors['phoneNumber'] = phoneError;
        }
      }
    }

    if (data.containsKey('otpCode')) {
      final otpCode = data['otpCode']?.toString().trim();
      if (otpCode == null || otpCode.isEmpty) {
        errors['otpCode'] = AppStrings.requiredField;
      } else {
        final otpError = ErrorHandlingService.validateField(otpCode, FieldValidationType.otpCode);
        if (otpError != null) {
          errors['otpCode'] = otpError;
        }
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Validate business logic for vehicles
  static void _validateVehicleBusinessLogic(
    Map<String, dynamic> data,
    Map<String, String> errors,
    List<String> warnings,
  ) {
    // Check if model year is reasonable for the brand
    final marka = data['marka']?.toString().toLowerCase();
    final modelYili = data['modelYili'];
    
    if (marka != null && modelYili != null) {
      // Some basic brand-year validation
      if (marka.contains('tesla') && modelYili < 2008) {
        warnings.add('Tesla bu yılda üretilmiyordu');
      }
      
      if (marka.contains('dacia') && modelYili < 1999) {
        warnings.add('Dacia bu yılda Türkiye\'de satılmıyordu');
      }
    }

    // Check price reasonableness
    final alisFiyati = data['alisFiyati'];
    final satisFiyati = data['satisFiyati'];
    
    if (alisFiyati != null && alisFiyati < 10000) {
      warnings.add('Alış fiyatı çok düşük görünüyor');
    }
    
    if (alisFiyati != null && alisFiyati > 5000000) {
      warnings.add('Alış fiyatı çok yüksek görünüyor');
    }

    if (satisFiyati != null && alisFiyati != null) {
      final profit = satisFiyati - alisFiyati;
      final profitMargin = (profit / alisFiyati) * 100;
      
      if (profitMargin < -50) {
        warnings.add('Çok büyük zarar var (%${profitMargin.toStringAsFixed(1)})');
      } else if (profitMargin > 100) {
        warnings.add('Çok yüksek kar marjı (%${profitMargin.toStringAsFixed(1)})');
      }
    }

    // Check expenses reasonableness
    if (data.containsKey('masraflar') && data['masraflar'] is List) {
      final masraflar = data['masraflar'] as List;
      final totalExpenses = masraflar.fold<double>(0, (sum, expense) {
        return sum + (expense['amount'] ?? 0);
      });
      
      if (alisFiyati != null && totalExpenses > alisFiyati * 0.5) {
        warnings.add('Masraflar alış fiyatının yarısından fazla');
      }
    }
  }

  /// Validate data consistency across related entities
  static ValidationResult validateDataConsistency({
    Map<String, dynamic>? vehicleData,
    Map<String, dynamic>? customerData,
    Map<String, dynamic>? meetingData,
  }) {
    final errors = <String, String>{};
    final warnings = <String>[];

    // Validate meeting-vehicle relationship
    if (meetingData != null && vehicleData != null) {
      final vehicleStatus = vehicleData['durum']?.toString();
      if (vehicleStatus == 'satildi') {
        warnings.add('Satılmış araç için yeni görüşme kaydediliyor');
      }
    }

    // Validate customer-meeting relationship
    if (meetingData != null && customerData != null) {
      final vehicleId = meetingData['vehicleId']?.toString();
      final interestedVehicles = customerData['ilgilenilenAraclar'] as List?;
      
      if (vehicleId != null && interestedVehicles != null && !interestedVehicles.contains(vehicleId)) {
        warnings.add('Müşteri bu araca daha önce ilgi göstermemiş');
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Sanitize input data
  static Map<String, dynamic> sanitizeData(Map<String, dynamic> data) {
    final sanitized = <String, dynamic>{};

    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value == null) {
        sanitized[key] = null;
        continue;
      }

      if (value is String) {
        // Trim whitespace and remove excessive spaces
        final trimmed = value.trim().replaceAll(RegExp(r'\s+'), ' ');
        sanitized[key] = trimmed.isEmpty ? null : trimmed;
      } else if (value is num) {
        // Ensure numbers are within reasonable bounds
        if (value.isNaN || value.isInfinite) {
          sanitized[key] = null;
        } else {
          sanitized[key] = value;
        }
      } else if (value is List) {
        // Remove null and empty items from lists
        final cleanList = value.where((item) => item != null && item.toString().trim().isNotEmpty).toList();
        sanitized[key] = cleanList;
      } else {
        sanitized[key] = value;
      }
    }

    return sanitized;
  }

  /// Validate file upload data
  static ValidationResult validateFileUpload(Map<String, dynamic> fileData) {
    final errors = <String, String>{};
    final warnings = <String>[];

    final fileName = fileData['fileName']?.toString();
    final fileSize = fileData['fileSize'] as int?;
    final fileType = fileData['fileType']?.toString();

    if (fileName == null || fileName.isEmpty) {
      errors['fileName'] = 'Dosya adı gerekli';
    } else if (fileName.length > 255) {
      errors['fileName'] = 'Dosya adı çok uzun';
    }

    if (fileSize == null) {
      errors['fileSize'] = 'Dosya boyutu belirtilmeli';
    } else if (fileSize > 5 * 1024 * 1024) { // 5MB
      errors['fileSize'] = 'Dosya boyutu 5MB\'dan büyük olamaz';
    } else if (fileSize > 1024 * 1024) { // 1MB
      warnings.add('Büyük dosyalar yükleme süresini artırabilir');
    }

    if (fileType == null || fileType.isEmpty) {
      errors['fileType'] = 'Dosya türü belirtilmeli';
    } else {
      const allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];
      if (!allowedTypes.contains(fileType.toLowerCase())) {
        errors['fileType'] = 'Sadece JPEG, PNG ve WebP dosyaları desteklenir';
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }
}

/// Validation result model
class ValidationResult {
  final bool isValid;
  final Map<String, String> errors;
  final List<String> warnings;

  ValidationResult({
    required this.isValid,
    this.errors = const {},
    this.warnings = const [],
  });

  bool get hasWarnings => warnings.isNotEmpty;
  bool get hasErrors => errors.isNotEmpty;
  
  String? getFieldError(String field) => errors[field];
  
  List<String> get allErrors => errors.values.toList();
  
  @override
  String toString() {
    if (isValid && !hasWarnings) return 'Valid';
    
    final parts = <String>[];
    if (hasErrors) parts.add('Errors: ${errors.length}');
    if (hasWarnings) parts.add('Warnings: ${warnings.length}');
    
    return parts.join(', ');
  }
}