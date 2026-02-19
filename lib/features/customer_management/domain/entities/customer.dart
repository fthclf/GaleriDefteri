import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final String id;
  final String ad;
  final String telefon;
  final String galleryId;
  final DateTime olusturmaTarihi;
  final List<String> ilgilenilenAraclar;

  const Customer({
    required this.id,
    required this.ad,
    required this.telefon,
    required this.galleryId,
    required this.olusturmaTarihi,
    required this.ilgilenilenAraclar,
  });

  /// Validates customer required fields
  /// Throws ArgumentError if validation fails
  static void validateRequired({
    required String ad,
    required String telefon,
  }) {
    if (ad.trim().isEmpty) {
      throw ArgumentError('Müşteri adı boş olamaz');
    }
    if (telefon.trim().isEmpty) {
      throw ArgumentError('Telefon numarası boş olamaz');
    }
    
    // Basic Turkish phone number validation
    final cleanPhone = telefon.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.length < 10 || cleanPhone.length > 11) {
      throw ArgumentError('Geçerli bir telefon numarası giriniz');
    }
  }

  @override
  List<Object> get props => [
        id,
        ad,
        telefon,
        galleryId,
        olusturmaTarihi,
        ilgilenilenAraclar,
      ];

  Customer copyWith({
    String? id,
    String? ad,
    String? telefon,
    String? galleryId,
    DateTime? olusturmaTarihi,
    List<String>? ilgilenilenAraclar,
  }) {
    return Customer(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      telefon: telefon ?? this.telefon,
      galleryId: galleryId ?? this.galleryId,
      olusturmaTarihi: olusturmaTarihi ?? this.olusturmaTarihi,
      ilgilenilenAraclar: ilgilenilenAraclar ?? this.ilgilenilenAraclar,
    );
  }
}

class Meeting extends Equatable {
  final String id;
  final String customerId;
  final String vehicleId;
  final DateTime gorusmeTarihi;
  final String notlar;
  final String? pazarlikBilgisi;
  final String galleryId;

  const Meeting({
    required this.id,
    required this.customerId,
    required this.vehicleId,
    required this.gorusmeTarihi,
    required this.notlar,
    this.pazarlikBilgisi,
    required this.galleryId,
  });

  /// Validates meeting required fields and relationships
  /// Throws ArgumentError if validation fails
  static void validateRequired({
    required String customerId,
    required String vehicleId,
    required String notlar,
  }) {
    if (customerId.trim().isEmpty) {
      throw ArgumentError('Müşteri ID boş olamaz');
    }
    if (vehicleId.trim().isEmpty) {
      throw ArgumentError('Araç ID boş olamaz');
    }
    if (notlar.trim().isEmpty) {
      throw ArgumentError('Görüşme notları boş olamaz');
    }
  }

  /// Creates a new meeting with automatic timestamp
  static Meeting createWithAutoTimestamp({
    required String id,
    required String customerId,
    required String vehicleId,
    required String notlar,
    String? pazarlikBilgisi,
    required String galleryId,
  }) {
    return Meeting(
      id: id,
      customerId: customerId,
      vehicleId: vehicleId,
      gorusmeTarihi: DateTime.now(),
      notlar: notlar,
      pazarlikBilgisi: pazarlikBilgisi,
      galleryId: galleryId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        vehicleId,
        gorusmeTarihi,
        notlar,
        pazarlikBilgisi,
        galleryId,
      ];

  Meeting copyWith({
    String? id,
    String? customerId,
    String? vehicleId,
    DateTime? gorusmeTarihi,
    String? notlar,
    String? pazarlikBilgisi,
    String? galleryId,
  }) {
    return Meeting(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      vehicleId: vehicleId ?? this.vehicleId,
      gorusmeTarihi: gorusmeTarihi ?? this.gorusmeTarihi,
      notlar: notlar ?? this.notlar,
      pazarlikBilgisi: pazarlikBilgisi ?? this.pazarlikBilgisi,
      galleryId: galleryId ?? this.galleryId,
    );
  }
}