// GENERATED CODE - MANUAL HIVE ADAPTER IMPLEMENTATION
part of 'ride_dto.dart';

class RideDtoAdapter extends TypeAdapter<RideDto> {
  @override
  final int typeId = 4;

  @override
  RideDto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RideDto(
      id: fields[0] as String,
      pickup: fields[1] as PlaceDto,
      destination: fields[2] as PlaceDto,
      vehicleId: fields[3] as String,
      vehicleName: fields[4] as String,
      fare: fields[5] as String,
      paymentMethod: fields[6] as String,
      statusName: fields[7] as String,
      driver: fields[8] as DriverDto?,
      createdAtMillis: fields[9] as int,
      estimatedTimeSeconds: fields[10] as int,
      estimatedDistanceKm: fields[11] as double,
    );
  }

  @override
  void write(BinaryWriter writer, RideDto obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.pickup)
      ..writeByte(2)
      ..write(obj.destination)
      ..writeByte(3)
      ..write(obj.vehicleId)
      ..writeByte(4)
      ..write(obj.vehicleName)
      ..writeByte(5)
      ..write(obj.fare)
      ..writeByte(6)
      ..write(obj.paymentMethod)
      ..writeByte(7)
      ..write(obj.statusName)
      ..writeByte(8)
      ..write(obj.driver)
      ..writeByte(9)
      ..write(obj.createdAtMillis)
      ..writeByte(10)
      ..write(obj.estimatedTimeSeconds)
      ..writeByte(11)
      ..write(obj.estimatedDistanceKm);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RideDtoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
