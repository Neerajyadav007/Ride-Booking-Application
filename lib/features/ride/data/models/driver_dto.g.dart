// GENERATED CODE - MANUAL HIVE ADAPTER IMPLEMENTATION
part of 'driver_dto.dart';

class DriverDtoAdapter extends TypeAdapter<DriverDto> {
  @override
  final int typeId = 3;

  @override
  DriverDto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DriverDto(
      id: fields[0] as String,
      name: fields[1] as String,
      photoUrl: fields[2] as String,
      rating: fields[3] as double,
      vehicleNumber: fields[4] as String,
      vehicleModel: fields[5] as String,
      vehicleColor: fields[6] as String,
      phoneNumber: fields[7] as String,
      otp: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DriverDto obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.photoUrl)
      ..writeByte(3)
      ..write(obj.rating)
      ..writeByte(4)
      ..write(obj.vehicleNumber)
      ..writeByte(5)
      ..write(obj.vehicleModel)
      ..writeByte(6)
      ..write(obj.vehicleColor)
      ..writeByte(7)
      ..write(obj.phoneNumber)
      ..writeByte(8)
      ..write(obj.otp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverDtoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
