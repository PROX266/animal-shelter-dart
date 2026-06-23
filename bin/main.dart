import '../lib/services/logger_service.dart';
import '../lib/storage/binary_storage.dart';
import '../lib/repository/repository.dart';
import '../lib/services/animal_service.dart';
import '../lib/ui/menu.dart';
import '../lib/models/animal.dart';

void main() async {
  // 1. Инициализация логгера
  final logger = LoggerService();
  await logger.init();

  // 2. Инициализация хранилища и репозитория
  final storage = BinaryStorage('data.bin');
  final repository = Repository<Animal>();
  final service = AnimalService(repository, storage, logger);

  // 3. Загрузка данных
  await service.init();

  // 4. Запуск меню
  final menu = Menu(service, logger);
  await menu.start();

  // 5. Завершение работы
  logger.dispose();
}