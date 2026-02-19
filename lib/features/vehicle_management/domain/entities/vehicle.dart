import 'package:equatable/equatable.dart';

enum VehicleStatus { stokta, rezerve, satildi }

enum ExpenseType { ekspertiz, bakim, vergi, sigorta, diger }

class Vehicle extends Equatable {
  final String id;
  final String plaka;
  final String marka;
  final String model;
  final int modelYili;
  final double alisFiyati;
  final double? satisFiyati;
  final List<Expense> masraflar;
  final DateTime alisTarihi;
  final VehicleStatus durum;
  final String? notlar;
  final List<String> fotograflar;
  final String galleryId;

  const Vehicle({
    required this.id,
    required this.plaka,
    required this.marka,
    required this.model,
    required this.modelYili,
    required this.alisFiyati,
    this.satisFiyati,
    required this.masraflar,
    required this.alisTarihi,
    required this.durum,
    this.notlar,
    required this.fotograflar,
    required this.galleryId,
  });

  /// Validates that all required fields are present and valid
  /// Throws ArgumentError if validation fails
  static void validateRequired({
    required String plaka,
    required String marka,
    required String model,
    required int modelYili,
    required double alisFiyati,
  }) {
    if (plaka.trim().isEmpty) {
      throw ArgumentError('Plaka boş olamaz');
    }
    if (marka.trim().isEmpty) {
      throw ArgumentError('Marka boş olamaz');
    }
    if (model.trim().isEmpty) {
      throw ArgumentError('Model boş olamaz');
    }
    if (modelYili < 1900 || modelYili > DateTime.now().year + 1) {
      throw ArgumentError('Model yılı geçerli değil');
    }
    if (alisFiyati <= 0) {
      throw ArgumentError('Alış fiyatı sıfırdan büyük olmalı');
    }
  }

  /// Validates vehicle status transitions
  /// Returns true if transition is valid
  bool canTransitionTo(VehicleStatus newStatus) {
    switch (durum) {
      case VehicleStatus.stokta:
        return newStatus == VehicleStatus.rezerve || newStatus == VehicleStatus.satildi;
      case VehicleStatus.rezerve:
        return newStatus == VehicleStatus.stokta || newStatus == VehicleStatus.satildi;
      case VehicleStatus.satildi:
        return false; // Cannot transition from sold status
    }
  }

  /// Validates that a vehicle can be marked as sold
  /// Throws ArgumentError if validation fails
  void validateSoldStatus(double? satisFiyati) {
    if (durum == VehicleStatus.satildi && (satisFiyati == null || satisFiyati <= 0)) {
      throw ArgumentError('Satıldı durumundaki araç için geçerli satış fiyatı gerekli');
    }
  }

  // Business logic methods
  double get toplamMaliyet => alisFiyati + masraflar.fold(0, (sum, expense) => sum + expense.amount);
  
  double? get netKar => satisFiyati != null ? satisFiyati! - toplamMaliyet : null;
  
  int get stokYasi => durum == VehicleStatus.stokta 
      ? DateTime.now().difference(alisTarihi).inDays 
      : 0;

  /// Returns true if the vehicle has a loss (negative profit)
  bool get hasLoss => netKar != null && netKar! < 0;

  /// Returns true if the vehicle is profitable
  bool get isProfitable => netKar != null && netKar! > 0;

  /// Returns true if the vehicle breaks even (zero profit)
  bool get isBreakEven => netKar != null && netKar! == 0;

  /// Returns profit margin as percentage
  double? get profitMargin {
    if (netKar == null || satisFiyati == null || satisFiyati == 0) return null;
    return (netKar! / satisFiyati!) * 100;
  }

  /// Returns formatted profit display text in Turkish
  String get formattedProfitDisplay {
    if (netKar == null) {
      return 'Satış fiyatı girilmemiş';
    }
    
    if (hasLoss) {
      return 'Zarar: ${netKar!.abs().toStringAsFixed(2)} TL';
    } else if (isProfitable) {
      return 'Kar: ${netKar!.toStringAsFixed(2)} TL';
    } else {
      return 'Başabaş: 0.00 TL';
    }
  }

  /// Returns formatted total cost display
  String get formattedTotalCostDisplay {
    return 'Toplam Maliyet: ${toplamMaliyet.toStringAsFixed(2)} TL';
  }

  /// Returns formatted stock age display in Turkish
  String get formattedStockAgeDisplay {
    if (durum != VehicleStatus.stokta) {
      return 'Stokta değil';
    }
    
    if (stokYasi == 0) {
      return 'Bugün alındı';
    } else if (stokYasi == 1) {
      return '1 gün';
    } else {
      return '$stokYasi gün';
    }
  }

  /// Returns true if vehicle has been in stock for more than specified days
  bool isOlderThan(int days) {
    return stokYasi > days;
  }

  /// Returns stock age warning level: 0 = normal, 1 = warning (>60 days), 2 = critical (>90 days)
  int get stockAgeWarningLevel {
    if (durum != VehicleStatus.stokta) return 0;
    if (stokYasi > 90) return 2;
    if (stokYasi > 60) return 1;
    return 0;
  }

  @override
  List<Object?> get props => [
        id,
        plaka,
        marka,
        model,
        modelYili,
        alisFiyati,
        satisFiyati,
        masraflar,
        alisTarihi,
        durum,
        notlar,
        fotograflar,
        galleryId,
      ];

  Vehicle copyWith({
    String? id,
    String? plaka,
    String? marka,
    String? model,
    int? modelYili,
    double? alisFiyati,
    double? satisFiyati,
    List<Expense>? masraflar,
    DateTime? alisTarihi,
    VehicleStatus? durum,
    String? notlar,
    List<String>? fotograflar,
    String? galleryId,
  }) {
    return Vehicle(
      id: id ?? this.id,
      plaka: plaka ?? this.plaka,
      marka: marka ?? this.marka,
      model: model ?? this.model,
      modelYili: modelYili ?? this.modelYili,
      alisFiyati: alisFiyati ?? this.alisFiyati,
      satisFiyati: satisFiyati ?? this.satisFiyati,
      masraflar: masraflar ?? this.masraflar,
      alisTarihi: alisTarihi ?? this.alisTarihi,
      durum: durum ?? this.durum,
      notlar: notlar ?? this.notlar,
      fotograflar: fotograflar ?? this.fotograflar,
      galleryId: galleryId ?? this.galleryId,
    );
  }
}

class Expense extends Equatable {
  final String id;
  final String vehicleId;
  final String aciklama;
  final double amount;
  final DateTime tarih;
  final ExpenseType tur;

  const Expense({
    required this.id,
    required this.vehicleId,
    required this.aciklama,
    required this.amount,
    required this.tarih,
    required this.tur,
  });

  /// Validates expense data
  /// Throws ArgumentError if validation fails
  static void validateRequired({
    required String vehicleId,
    required String aciklama,
    required double amount,
  }) {
    if (vehicleId.trim().isEmpty) {
      throw ArgumentError('Araç ID boş olamaz');
    }
    if (aciklama.trim().isEmpty) {
      throw ArgumentError('Açıklama boş olamaz');
    }
    if (amount <= 0) {
      throw ArgumentError('Masraf tutarı sıfırdan büyük olmalı');
    }
  }

  @override
  List<Object> get props => [id, vehicleId, aciklama, amount, tarih, tur];

  Expense copyWith({
    String? id,
    String? vehicleId,
    String? aciklama,
    double? amount,
    DateTime? tarih,
    ExpenseType? tur,
  }) {
    return Expense(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      aciklama: aciklama ?? this.aciklama,
      amount: amount ?? this.amount,
      tarih: tarih ?? this.tarih,
      tur: tur ?? this.tur,
    );
  }
}