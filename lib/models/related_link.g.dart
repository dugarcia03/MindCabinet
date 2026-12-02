// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'related_link.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RelatedLinkAdapter extends TypeAdapter<RelatedLink> {
  @override
  final typeId = 1;

  @override
  RelatedLink read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RelatedLink(
      label: fields[0] as String,
      url: fields[1] as String,
      note: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, RelatedLink obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.label)
      ..writeByte(1)
      ..write(obj.url)
      ..writeByte(2)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RelatedLinkAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
