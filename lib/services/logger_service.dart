import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

class LoggerService {
  SendPort? _sendPort;
  Isolate? _isolate;
  final String logPath = 'logs.txt';

  Future<void> init() async {
    final receivePort = ReceivePort();
    _isolate = await Isolate.spawn(_loggerWorker, receivePort.sendPort);
    _sendPort = await receivePort.first as SendPort;
  }

  void log(String action, String message) {
    if (_sendPort == null) return;
    
    // Формат [YYYY-MM-DD HH:MM:SS] [ACTION] MESSAGE
    final now = DateTime.now();
    final timestamp = now.toString().substring(0, 19);
    final logLine = '[$timestamp] [$action] $message\n';
    
    _sendPort!.send(logLine);
  }

  Future<void> getLastLines(int n) async {
    final file = File(logPath);
    if (!await file.exists()) {
      print('Файл логов пуст.');
      return;
    }
    
    final stream = file.openRead()
        .transform(utf8.decoder)
        .transform(LineSplitter());
        
    List<String> lines = [];
    await for (var line in stream) {
      lines.add(line);
      if (lines.length > n) {
        lines.removeAt(0);
      }
    }
    
    print('\n--- Последние $n строк лога ---');
    for (var line in lines) print(line);
    print('------------------------------\n');
  }

  void dispose() {
    _sendPort?.send('EXIT');
    _isolate?.kill();
  }
}

void _loggerWorker(SendPort mainPort) {
  final receivePort = ReceivePort();
  mainPort.send(receivePort.sendPort);

  final file = File('logs.txt');

  receivePort.listen((message) {
    if (message == 'EXIT') {
      receivePort.close();
      return;
    }
    if (message is String) {
      try {
        file.writeAsStringSync(message, mode: FileMode.append);
      } catch (e) {
        print('CRITICAL: Ошибка записи лога - $e');
      }
    }
  });
}