import '../models/animal.dart';
import '../models/enums.dart';
import '../repository/repository.dart';
import '../storage/binary_storage.dart';
import '../services/logger_service.dart';

class AnimalService {
  final Repository<Animal> _repository;
  final BinaryStorage _storage;
  final LoggerService _logger;

  AnimalService(this._repository, this._storage, this._logger);

  Future<void> init() async {
    try {
      var items = await _storage.load();
      _repository.loadAll(items);
      _logger.log('START', 'Коллекция загружена. Количество: ${items.length}');
    } catch (e) {
      _logger.log('START', 'Файл data.bin не найден, создан новый.');
      
      _repository.loadAll([]); 
      
      await _storage.save([]); 
    }
  }

  // демо данные
  Future<void> generateTestData() async {
    final tests = [
      Animal(id: 1, name: 'Барсик', weight: 4.5, isAdopted: false, breed: Breed.cat, healthStatus: HealthStatus.healthy, volunteerName: 'Иван'),
      Animal(id: 2, name: 'Рекс', weight: 22.0, isAdopted: true, breed: Breed.dog, healthStatus: HealthStatus.healthy),
      Animal(id: 3, name: 'Кеша', weight: 0.3, isAdopted: false, breed: Breed.bird, healthStatus: HealthStatus.sick),
      Animal(id: 4, name: 'Снежок', weight: 1.2, isAdopted: false, breed: Breed.rodent, healthStatus: HealthStatus.inTreatment, volunteerName: 'Анна'),
      Animal(id: 5, name: 'Мухтар', weight: 30.5, isAdopted: false, breed: Breed.dog, healthStatus: HealthStatus.healthy),
    ];
    for (var a in tests) {
      _repository.add(a);
    }
    await _storage.save(_repository.getAll());
    _logger.log('ADD', 'Добавлено 5 тестовых объектов приюта');
  }

  int getNextId() => _repository.getNextId();

  Future<void> add(Animal animal) async {
    _repository.add(animal);
    await _storage.save(_repository.getAll());
    _logger.log('ADD', 'Добавлен объект ID=${animal.getId()}');
  }

  Future<void> remove(int id) async {
    _repository.remove(id);
    await _storage.save(_repository.getAll());
    _logger.log('DELETE', 'Удален объект ID=$id');
  }

  Future<void> update(Animal animal) async {
    _repository.update(animal);
    await _storage.save(_repository.getAll());
    _logger.log('EDIT', 'Обновлен объект ID=${animal.getId()}');
  }

  List<Animal> search(String query) {
    _logger.log('SEARCH', 'Поиск по запросу "$query"');
    query = query.toLowerCase();
    return _repository.getAll().where((a) => a.name.toLowerCase().contains(query)).toList();
  }

  List<Animal> getAll() {
    _logger.log('LIST', 'Запрошен список всех объектов');
    var list = _repository.getAll();
    list.sort((a, b) => a.id.compareTo(b.id));
    return list;
  }
}