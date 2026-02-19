import 'package:hive/hive.dart';
import '../../features/vehicle_management/domain/entities/vehicle.dart';
import '../../features/customer_management/domain/entities/customer.dart';

part 'hive_models.g.dart';

@HiveType(typeId: 0)
class LocalVehicle extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String plaka;

  @HiveField(2)
  String marka;

  @HiveField(3)
  String model;

  @HiveField(4)
  int modelYili;

  @HiveField(5)
  double alisFiyati;

  @HiveField(6)
  double? satisFiyati;

  @HiveField(7)
  List<LocalExpense> masraflar;

  @HiveField(8)
  DateTime alisTarihi;

  @HiveField(9)
  String durum; // VehicleStatus as string

  @HiveField(10)
  String? notlar;

  @HiveField(11)
  List<String> fotograflar;

  @HiveField(12)
  String galleryId;

  @HiveField(13)
  bool needsSync;

  @HiveField(14)
  DateTime lastModified;

  @HiveField(15)
  bool isDeleted;

  LocalVehicle({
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
    this.needsSync = false,
    required this.lastModified,
    this.isDeleted = false,
  });

  // Convert to domain entity
  Vehicle toDomain() {
    return Vehicle(
      id: id,
      plaka: plaka,
      marka: marka,
      model: model,
      modelYili: modelYili,
      alisFiyati: alisFiyati,
      satisFiyati: satisFiyati,
      masraflar: masraflar.map((e) => e.toDomain()).toList(),
      alisTarihi: alisTarihi,
      durum: VehicleStatus.values.firstWhere((e) => e.name == durum),
      notlar: notlar,
      fotograflar: fotograflar,
      galleryId: galleryId,
    );
  }

  // Create from domain entity
  static LocalVehicle fromDomain(Vehicle vehicle, {bool needsSync = false}) {
    return LocalVehicle(
      id: vehicle.id,
      plaka: vehicle.plaka,
      marka: vehicle.marka,
      model: vehicle.model,
      modelYili: vehicle.modelYili,
      alisFiyati: vehicle.alisFiyati,
      satisFiyati: vehicle.satisFiyati,
      masraflar: vehicle.masraflar.map((e) => LocalExpense.fromDomain(e)).toList(),
      alisTarihi: vehicle.alisTarihi,
      durum: vehicle.durum.name,
      notlar: vehicle.notlar,
      fotograflar: vehicle.fotograflar,
      galleryId: vehicle.galleryId,
      needsSync: needsSync,
      lastModified: DateTime.now(),
    );
  }
}

@HiveType(typeId: 1)
class LocalExpense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String vehicleId;

  @HiveField(2)
  String aciklama;

  @HiveField(3)
  double amount;

  @HiveField(4)
  DateTime tarih;

  @HiveField(5)
  String tur; // ExpenseType as string

  LocalExpense({
    required this.id,
    required this.vehicleId,
    required this.aciklama,
    required this.amount,
    required this.tarih,
    required this.tur,
  });

  // Convert to domain entity
  Expense toDomain() {
    return Expense(
      id: id,
      vehicleId: vehicleId,
      aciklama: aciklama,
      amount: amount,
      tarih: tarih,
      tur: ExpenseType.values.firstWhere((e) => e.name == tur),
    );
  }

  // Create from domain entity
  static LocalExpense fromDomain(Expense expense) {
    return LocalExpense(
      id: expense.id,
      vehicleId: expense.vehicleId,
      aciklama: expense.aciklama,
      amount: expense.amount,
      tarih: expense.tarih,
      tur: expense.tur.name,
    );
  }
}

@HiveType(typeId: 2)
class LocalCustomer extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String ad;

  @HiveField(2)
  String telefon;

  @HiveField(3)
  String galleryId;

  @HiveField(4)
  DateTime olusturmaTarihi;

  @HiveField(5)
  List<String> ilgilenilenAraclar;

  @HiveField(6)
  bool needsSync;

  @HiveField(7)
  DateTime lastModified;

  @HiveField(8)
  bool isDeleted;

  LocalCustomer({
    required this.id,
    required this.ad,
    required this.telefon,
    required this.galleryId,
    required this.olusturmaTarihi,
    required this.ilgilenilenAraclar,
    this.needsSync = false,
    required this.lastModified,
    this.isDeleted = false,
  });

  // Convert to domain entity
  Customer toDomain() {
    return Customer(
      id: id,
      ad: ad,
      telefon: telefon,
      galleryId: galleryId,
      olusturmaTarihi: olusturmaTarihi,
      ilgilenilenAraclar: ilgilenilenAraclar,
    );
  }

  // Create from domain entity
  static LocalCustomer fromDomain(Customer customer, {bool needsSync = false}) {
    return LocalCustomer(
      id: customer.id,
      ad: customer.ad,
      telefon: customer.telefon,
      galleryId: customer.galleryId,
      olusturmaTarihi: customer.olusturmaTarihi,
      ilgilenilenAraclar: customer.ilgilenilenAraclar,
      needsSync: needsSync,
      lastModified: DateTime.now(),
    );
  }
}

@HiveType(typeId: 3)
class LocalMeeting extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String customerId;

  @HiveField(2)
  String vehicleId;

  @HiveField(3)
  DateTime gorusmeTarihi;

  @HiveField(4)
  String notlar;

  @HiveField(5)
  String? pazarlikBilgisi;

  @HiveField(6)
  String galleryId;

  @HiveField(7)
  bool needsSync;

  @HiveField(8)
  DateTime lastModified;

  @HiveField(9)
  bool isDeleted;

  LocalMeeting({
    required this.id,
    required this.customerId,
    required this.vehicleId,
    required this.gorusmeTarihi,
    required this.notlar,
    this.pazarlikBilgisi,
    required this.galleryId,
    this.needsSync = false,
    required this.lastModified,
    this.isDeleted = false,
  });

  // Convert to domain entity
  Meeting toDomain() {
    return Meeting(
      id: id,
      customerId: customerId,
      vehicleId: vehicleId,
      gorusmeTarihi: gorusmeTarihi,
      notlar: notlar,
      pazarlikBilgisi: pazarlikBilgisi,
      galleryId: galleryId,
    );
  }

  // Create from domain entity
  static LocalMeeting fromDomain(Meeting meeting, {bool needsSync = false}) {
    return LocalMeeting(
      id: meeting.id,
      customerId: meeting.customerId,
      vehicleId: meeting.vehicleId,
      gorusmeTarihi: meeting.gorusmeTarihi,
      notlar: meeting.notlar,
      pazarlikBilgisi: meeting.pazarlikBilgisi,
      galleryId: meeting.galleryId,
      needsSync: needsSync,
      lastModified: DateTime.now(),
    );
  }
}