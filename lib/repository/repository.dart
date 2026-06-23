import 'dart:math';
import '../models/identifiable.dart';
import '../exceptions/custom_exceptions.dart';

class Repository<T extends Identifiable> {
  final Map<int, T> _items = {};

  void loadAll(List<T> items) {
    _items.clear();
    for (var item in items) {
      _items[item.getId()] = item;
    }
  }

  int getNextId() {
    if (_items.isEmpty) return 1;
    return _items.keys.reduce(max) + 1;
  }

  void add(T item) {
    _items[item.getId()] = item;
  }

  void update(T item) {
    if (!_items.containsKey(item.getId())) {
      throw NotFoundException('Объект с ID ${item.getId()} не найден');
    }
    _items[item.getId()] = item;
  }

  void remove(int id) {
    if (!_items.containsKey(id)) {
      throw NotFoundException('Объект с ID $id не найден');
    }
    _items.remove(id);
  }

  T getById(int id) {
    if (!_items.containsKey(id)) {
      throw NotFoundException('Объект с ID $id не найден');
    }
    return _items[id]!;
  }

  List<T> getAll() {
    return _items.values.toList();
  }
}