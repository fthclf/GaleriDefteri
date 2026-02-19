// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LocalVehicleAdapter extends TypeAdapter<LocalVehicle> {
  @override
  final int typeId = 0;

  @override
  LocalVehicle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalVehicle(
      id: fields[0] as String,
      plaka: fields[1] as String,
      marka: fields[2] as String,
      model: fields[3] as String,
      modelYili: fields[4] as int,
      alisFiyati: fields[5] as double,
      satisFiyati: fields[6] as double?,
      masraflar: (fields[7] as List).cast<LocalExpense>(),
      alisTarihi: fields[8] as DateTime,
      durum: fields[9] as String,
      notlar: fields[10] as String?,
      fotograflar: (fields[11] as List).cast<String>(),
      galleryId: fields[12] as String,
      needsSync: fields[13] as bool,
      lastModified: fields[14] as DateTime,
      isDeleted: fields[15] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LocalVehicle obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.plaka)
      ..writeByte(2)
      ..write(obj.marka)
      ..writeByte(3)
      ..write(obj.model)
      ..writeByte(4)
      ..write(obj.modelYili)
      ..writeByte(5)
      ..write(obj.alisFiyati)
      ..writeByte(6)
      ..write(obj.satisFiyati)
      ..writeByte(7)
      ..write(obj.masraflar)
      ..writeByte(8)
      ..write(obj.alisTarihi)
      ..writeByte(9)
      ..write(obj.durum)
      ..writeByte(10)
      ..write(obj.notlar)
      ..writeByte(11)
      ..write(obj.fotograflar)
      ..writeByte(12)
      ..write(obj.galleryId)
      ..writeByte(13)
      ..write(obj.needsSync)
      ..writeByte(14)
      ..write(obj.lastModified)
      ..writeByte(15)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalVehicleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalExpenseAdapter extends TypeAdapter<LocalExpense> {
  @override
  final int typeId = 1;

  @override
  LocalExpense read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalExpense(
      id: fields[0] as String,
      vehicleId: fields[1] as String,
      aciklama: fields[2] as String,
      amount: fields[3] as double,
      tarih: fields[4] as DateTime,
      tur: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, LocalExpense obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.vehicleId)
      ..writeByte(2)
      ..write(obj.aciklama)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.tarih)
      ..writeByte(5)
      ..write(obj.tur);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalExpenseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalCustomerAdapter extends TypeAdapter<LocalCustomer> {
  @override
  final int typeId = 2;

  @override
  LocalCustomer read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalCustomer(
      id: fields[0] as String,
      ad: fields[1] as String,
      telefon: fields[2] as String,
      galleryId: fields[3] as String,
      olusturmaTarihi: fields[4] as DateTime,
      ilgilenilenAraclar: (fields[5] as List).cast<String>(),
      needsSync: fields[6] as bool,
      lastModified: fields[7] as DateTime,
      isDeleted: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LocalCustomer obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.ad)
      ..writeByte(2)
      ..write(obj.telefon)
      ..writeByte(3)
      ..write(obj.galleryId)
      ..writeByte(4)
      ..write(obj.olusturmaTarihi)
      ..writeByte(5)
      ..write(obj.ilgilenilenAraclar)
      ..writeByte(6)
      ..write(obj.needsSync)
      ..writeByte(7)
      ..write(obj.lastModified)
      ..writeByte(8)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalCustomerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LocalMeetingAdapter extends TypeAdapter<LocalMeeting> {
  @override
  final int typeId = 3;

  @override
  LocalMeeting read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocalMeeting(
      id: fields[0] as String,
      customerId: fields[1] as String,
      vehicleId: fields[2] as String,
      gorusmeTarihi: fields[3] as DateTime,
      notlar: fields[4] as String,
      pazarlikBilgisi: fields[5] as String?,
      galleryId: fields[6] as String,
      needsSync: fields[7] as bool,
      lastModified: fields[8] as DateTime,
      isDeleted: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LocalMeeting obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customerId)
      ..writeByte(2)
      ..write(obj.vehicleId)
      ..writeByte(3)
      ..write(obj.gorusmeTarihi)
      ..writeByte(4)
      ..write(obj.notlar)
      ..writeByte(5)
      ..write(obj.pazarlikBilgisi)
      ..writeByte(6)
      ..write(obj.galleryId)
      ..writeByte(7)
      ..write(obj.needsSync)
      ..writeByte(8)
      ..write(obj.lastModified)
      ..writeByte(9)
      ..write(obj.isDeleted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalMeetingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
