// GENERATED CODE - MANUAL HIVE ADAPTER IMPLEMENTATION
part of 'place_dto.dart';

class PlaceDtoAdapter extends TypeAdapter<PlaceDto> {
  @override
  final int typeId = 2;

  @override
  PlaceDto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlaceDto(
      id: fields[0] as String,
      name: fields[1] as String,
      address: fields[2] as String,
      latitude: fields[3] as double,
      longitude: fields[4] as double,
      isFavourite: fields[5] as bool,
      lastUsedAtMillis: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PlaceDto obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.latitude)
      ..writeByte(4)
      ..write(obj.longitude)
      ..writeByte(5)
      ..write(obj.isFavourite)
      ..writeByte(6)
      ..write(obj.lastUsedAtMillis);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaceDtoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
