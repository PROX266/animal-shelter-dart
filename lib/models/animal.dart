import 'dart:convert';
import 'dart:typed_data';
import 'identifiable.dart';
import 'enums.dart';

class Animal implements Identifiable {
  final int id;
  final String name;
  final double weight;
  final bool isAdopted;
  final Breed breed;
  final HealthStatus healthStatus;
  final String? volunteerName;
  Animal({
    required this.id,
    required this.name,
    required this.weight,
    required this.isAdopted,
    required this.breed,
    required this.healthStatus,
    this.volunteerName,
  });

  @override
  int getId() => id;

  Animal copyWith({
    int? id,
    String? name,
    double? weight,
    bool? isAdopted,
    Breed? breed,
    HealthStatus? healthStatus,
    String? volunteerName,
  }) {
    return Animal(
      id: id ?? this.id,
      name: name ?? this.name,
      weight: weight ?? this.weight,
      isAdopted: isAdopted ?? this.isAdopted,
      breed: breed ?? this.breed,
      healthStatus: healthStatus ?? this.healthStatus,
      volunteerName: volunteerName ?? this.volunteerName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'имя': name,
      'вес': weight,
      'приютили': isAdopted,
      'порода': breed.index,
      'состояние здоровье': healthStatus.index,
      'имя волонтёра': volunteerName,
    };
  }

  // сериализация в бинарный формат
  Uint8List toBytes() {
    var builder = BytesBuilder();
    var bd4 = ByteData(4);
    var bd8 = ByteData(8);

    // ID
    bd4.setInt32(0, id, Endian.big);
    builder.add(bd4.buffer.asUint8List());

    // Имя
    var nameBytes = utf8.encode(name);
    bd4.setInt32(0, nameBytes.length, Endian.big);
    builder.add(bd4.buffer.asUint8List());
    builder.add(nameBytes);

    // Вес
    bd8.setFloat64(0, weight, Endian.big);
    builder.add(bd8.buffer.asUint8List());

    // Флаг пристройства и Enum
    builder.addByte(isAdopted ? 1 : 0);
    builder.addByte(breed.index);
    builder.addByte(healthStatus.index);

    // Nullable поле Волонтер
    if (volunteerName != null) {
      builder.addByte(1);
      var volBytes = utf8.encode(volunteerName!);
      bd4.setInt32(0, volBytes.length, Endian.big);
      builder.add(bd4.buffer.asUint8List());
      builder.add(volBytes);
    } else {
      builder.addByte(0);
    }

    return builder.toBytes();
  }

  static (Animal, int) fromBytes(Uint8List bytes, int startOffset) {
    int offset = startOffset;
    var bd = ByteData.sublistView(bytes);

    int id = bd.getInt32(offset, Endian.big); offset += 4;

    int nameLen = bd.getInt32(offset, Endian.big); offset += 4;
    String name = utf8.decode(bytes.sublist(offset, offset + nameLen)); offset += nameLen;

    double weight = bd.getFloat64(offset, Endian.big); offset += 8;

    bool isAdopted = bd.getUint8(offset) == 1; offset += 1;

    Breed breed = Breed.values[bd.getUint8(offset)]; offset += 1;
    HealthStatus healthStatus = HealthStatus.values[bd.getUint8(offset)]; offset += 1;

    String? volunteerName;
    if (bd.getUint8(offset) == 1) {
      offset += 1;
      int volLen = bd.getInt32(offset, Endian.big); offset += 4;
      volunteerName = utf8.decode(bytes.sublist(offset, offset + volLen)); offset += volLen;
    } else {
      offset += 1;
    }

    var animal = Animal(
      id: id, name: name, weight: weight, isAdopted: isAdopted,
      breed: breed, healthStatus: healthStatus, volunteerName: volunteerName,
    );

    return (animal, offset);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Animal && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
  
  @override
  String toString() {
    return 'Животное(ID: $id, Имя: $name, Порода: ${breed.name}, Вес: $weight кг, '
           'Статус: ${healthStatus.name}, Пристроен: ${isAdopted ? "Да" : "Нет"}, '
           'Волонтёр: ${volunteerName ?? "Нет"})';
  }
}