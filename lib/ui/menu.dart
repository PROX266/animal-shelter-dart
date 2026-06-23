import 'dart:io';
import 'dart:isolate';
import '../models/animal.dart';
import '../models/enums.dart';
import '../services/animal_service.dart';
import '../services/logger_service.dart';
import '../exceptions/custom_exceptions.dart';

class Menu {
  final AnimalService _service;
  final LoggerService _logger;

  Menu(this._service, this._logger);

  Future<void> start() async {
    bool running = true;
    while (running) {
      _showHeader();
      print('1. Добавить животное');
      print('2. Удалить животное (по ID)');
      print('3. Редактировать животное');
      print('4. Поиск животных');
      print('5. Показать всех');
      print('6. Статистика (локально)');
      print('7. Показать логи');
      print('8. Асинхронный отчёт (изолят)');
      print('9. Заполнить базу тестовыми данными (5 шт.)');
      print('0. Выход');
      
      _showFooter();
      stdout.write('Выберите действие: ');
      String? choice = stdin.readLineSync();

      try {
        switch (choice) {
          case '1': await _add(); break;
          case '2': await _remove(); break;
          case '3': await _update(); break;
          case '4': _search(); break;
          case '5': _showAll(); break;
          case '6': _showStats(); break;
          case '7': await _showLogs(); break;
          case '8': await _asyncReport(); break;
          case '9': 
            await _service.generateTestData(); 
            print('База успешно заполнена тестовыми данными!');
            break;
          case '0': 
            running = false; 
            _logger.log('EXIT', 'Приложение завершено');
            break;
          default:
            print('Неверный ввод. Попробуйте еще раз.');
        }
      } on ValidationException catch (e) {
        print(e);
      } on NotFoundException catch (e) {
        print(e);
      } on StorageException catch (e) {
        print(e);
      } catch (e) {
        print('Неизвестная ошибка: $e');
        _logger.log('ERROR', e.toString());
      }
    }
  }

  void _showHeader() {
    print('\n=========================================');
    print('  ПРИЮТ ДОМАШНИХ ЖИВОТНЫХ (УПРАВЛЕНИЕ)   ');
    print('=========================================');
  }

  void _showFooter() {
    final all = _service.getAll();
    final count = all.length;
    final lastId = all.isNotEmpty ? all.last.id : '-';
    print('-----------------------------------------');
    print('[Всего записей: $count | ID последнего: $lastId]');
    print('-----------------------------------------');
  }

  Future<void> _add() async {
    stdout.write('Имя животного: ');
    String name = _readString();
    stdout.write('Вес (кг): ');
    double weight = _readDouble();
    stdout.write('Пристроен в семью (1 - Да, 0 - Нет): ');
    bool isAdopted = _readInt() == 1;
    
    print('Породы / Типы: ${Breed.values.asMap().entries.map((e) => "${e.key} - ${e.value.name}").join(', ')}');
    stdout.write('Выберите индекс породы: ');
    int breedIdx = _readInt();
    if (breedIdx < 0 || breedIdx >= Breed.values.length) throw ValidationException('Неверный индекс породы');
    Breed breed = Breed.values[breedIdx];

    print('Мед. карта (Статус здоровья): ${HealthStatus.values.asMap().entries.map((e) => "${e.key} - ${e.value.name}").join(', ')}');
    stdout.write('Выберите индекс статуса: ');
    int healthIdx = _readInt();
    if (healthIdx < 0 || healthIdx >= HealthStatus.values.length) throw ValidationException('Неверный индекс статуса');
    HealthStatus health = HealthStatus.values[healthIdx];

    stdout.write('ФИО закрепленного волонтера (оставьте пустым, если нет): ');
    String volInput = stdin.readLineSync()?.trim() ?? '';
    String? volunteerName = volInput.isEmpty ? null : volInput;

    final animal = Animal(
      id: _service.getNextId(),
      name: name,
      weight: weight,
      isAdopted: isAdopted,
      breed: breed,
      healthStatus: health,
      volunteerName: volunteerName,
    );

    await _service.add(animal);
    print('Запись успешно добавлена!');
  }

  Future<void> _remove() async {
    stdout.write('Введите ID для удаления из базы приюта: ');
    int id = _readInt();
    await _service.remove(id);
    print('Запись успешно удалена.');
  }

  Future<void> _update() async {
    stdout.write('Введите ID для редактирования: ');
    int id = _readInt();
    var existing = _service.getAll().firstWhere(
      (a) => a.id == id, 
      orElse: () => throw NotFoundException('ID $id не найден в базе данных')
    );

    stdout.write('Новое имя (${existing.name}): ');
    String name = stdin.readLineSync()?.trim() ?? '';
    if (name.isEmpty) name = existing.name;

    stdout.write('Новый вес (${existing.weight}): ');
    String wInput = stdin.readLineSync()?.trim() ?? '';
    double weight = wInput.isEmpty ? existing.weight : double.parse(wInput);

    final updated = existing.copyWith(name: name, weight: weight);
    await _service.update(updated);
    print('Данные животного изменены.');
  }

  void _search() {
    stdout.write('Введите имя (или его часть) для поиска: ');
    String query = _readString();
    var results = _service.search(query);
    if (results.isEmpty) {
      print('Совпадений в базе приюта не найдено.');
    } else {
      for (var r in results) {
        print(r);
      }
    }
  }

  void _showAll() {
    var items = _service.getAll();
    if (items.isEmpty) {
      print('База данных приюта пуста.');
      return;
    }
    for (var item in items) {
      print(item);
    }
  }

  void _showStats() {
    _logger.log('STATS', 'Просмотр статистики');
    var items = _service.getAll();
    int adopted = items.where((a) => a.isAdopted).length;
    print('--- Аналитика приюта ---');
    print('Всего подопечных в базе: ${items.length}');
    print('Успешно передано в семьи: $adopted');
    print('Находятся в приюте: ${items.length - adopted}');
  }

  Future<void> _showLogs() async {
    _logger.log('VIEW_LOGS', 'Запрос просмотра логов');
    await _logger.getLastLines(15);
  }

  Future<void> _asyncReport() async {
    _logger.log('REPORT', 'Генерация тяжелого отчета в изоляте');
    print('Отчёт генерируется в фоновом режиме...');
    
    List<Map<String, dynamic>> data = _service.getAll().map((e) => e.toMap()).toList();
    
    final port = ReceivePort();
    await Isolate.spawn(_reportWorker, [port.sendPort, data]);
    
    final result = await port.first;
    print('\n=== АСИНХРОННЫЙ ОТЧЁТ ИЗОЛЯТА ===');
    print(result);
    print('=================================\n');
  }

  String _readString() {
    String? input = stdin.readLineSync()?.trim();
    if (input == null || input.isEmpty) throw ValidationException('Поле не может быть пустым');
    return input;
  }

  double _readDouble() {
    String input = _readString();
    var val = double.tryParse(input);
    if (val == null) throw ValidationException('Неверный формат числа с плавающей точкой');
    return val;
  }

  int _readInt() {
    String input = _readString();
    var val = int.tryParse(input);
    if (val == null) throw ValidationException('Ожидалось целое число');
    return val;
  }
}

void _reportWorker(List<dynamic> args) {
  SendPort sendPort = args[0];
  List<Map<String, dynamic>> items = args[1];

  sleep(const Duration(seconds: 1));

  int count = items.length;
  double totalWeight = 0;
  int withVolunteers = 0;

  for (var item in items) {
    totalWeight += item['weight'];
    if (item['volunteerName'] != null) {
      withVolunteers++;
    }
  }

  double avgWeight = count > 0 ? totalWeight / count : 0;
  String report = 'Обработано карточек приюта: $count\n'
                  'Средний вес подопечных: ${avgWeight.toStringAsFixed(2)} кг\n'
                  'Животных на попечении волонтеров: $withVolunteers';

  sendPort.send(report);
}