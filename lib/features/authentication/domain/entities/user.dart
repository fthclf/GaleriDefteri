import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String phoneNumber;
  final String galleryId;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const User({
    required this.id,
    required this.phoneNumber,
    required this.galleryId,
    required this.createdAt,
    this.lastLoginAt,
  });

  /// Validates Turkish phone number format
  /// Throws ArgumentError if validation fails
  static void validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.trim().isEmpty) {
      throw ArgumentError('Telefon numarası boş olamaz');
    }
    
    // Remove all non-digit characters
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    // Turkish phone numbers should be 10, 11, or 12 digits
    if (cleanPhone.length < 10 || cleanPhone.length > 12) {
      throw ArgumentError('Geçerli bir Türk telefon numarası giriniz');
    }
    
    // Turkish mobile numbers start with 5 (when country code is excluded)
    // or with 905 (when country code is included)
    // or with 9005 (when +90 is included)
    if (cleanPhone.length == 10 && !cleanPhone.startsWith('5')) {
      throw ArgumentError('Türk cep telefonu numarası 5 ile başlamalı');
    }
    
    if (cleanPhone.length == 11 && !cleanPhone.startsWith('905')) {
      throw ArgumentError('Türk cep telefonu numarası 905 ile başlamalı');
    }
    
    if (cleanPhone.length == 12 && !cleanPhone.startsWith('905')) {
      throw ArgumentError('Türk cep telefonu numarası 905 ile başlamalı');
    }
  }

  /// Formats phone number to standard Turkish format
  static String formatPhoneNumber(String phoneNumber) {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanPhone.length == 10) {
      // Add country code
      return '+90$cleanPhone';
    } else if (cleanPhone.length == 11 && cleanPhone.startsWith('0')) {
      // Replace leading 0 with +90
      return '+90${cleanPhone.substring(1)}';
    } else if (cleanPhone.length == 11 && cleanPhone.startsWith('9')) {
      // Add + to country code
      return '+$cleanPhone';
    } else if (cleanPhone.length == 12 && cleanPhone.startsWith('90')) {
      // Add + to country code
      return '+$cleanPhone';
    }
    
    return phoneNumber; // Return as-is if format is unclear
  }

  @override
  List<Object?> get props => [
        id,
        phoneNumber,
        galleryId,
        createdAt,
        lastLoginAt,
      ];

  User copyWith({
    String? id,
    String? phoneNumber,
    String? galleryId,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      galleryId: galleryId ?? this.galleryId,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}