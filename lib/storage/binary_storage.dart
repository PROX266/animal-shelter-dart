import 'dart:io';
import 'dart:typed_data';
import '../models/animal.dart';
import '../exceptions/custom_exceptions.dart';

class BinaryStorage {
  final String filePath;

  BinaryStorage(this.filePath);

  Future<void> save(List<Animal> items) async {
    try {
      final file = File(filePath);
      var builder = BytesBuilder();
      var bd = ByteData(4);
      
      bd.setInt32(0, items.length, Endian.big);
      builder.add(bd.buffer.asUint8List());

      for (var item in items) {
        builder.add(item.toBytes());
      }
      
      await file.writeAsBytes(builder.toBytes(), flush: true);
    } catch (e) {
      throw StorageException('Ошибка при записи файла $filePath: $e');
    }
  }

  Future<List<Animal>> load() async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw StorageException('Файл не найден');
    }

    try {
      Uint8List bytes = await file.readAsBytes();
      if (bytes.isEmpty) return [];

      var bd = ByteData.sublistView(bytes);
      int count = bd.getInt32(0, Endian.big);
      int offset = 4;

      List<Animal> items = [];
      for (int i = 0; i < count; i++) {
        var result = Animal.fromBytes(bytes, offset);
        items.add(result.$1);
        offset = result.$2;
      }
      return items;
    } catch (e) {
      throw StorageException('Файл поврежден: $e');
    }
  }
}