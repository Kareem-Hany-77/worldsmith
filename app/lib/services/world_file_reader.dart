import 'dart:io';

/// Said when a world file cannot be read. [message] is fit to show people.
class WorldFileException implements Exception {
  const WorldFileException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads a world.json from disk (the file the engine just made).
class WorldFileReader {
  const WorldFileReader();

  Future<String> read(String path) async {
    final file = File(path.trim());
    if (!await file.exists()) {
      throw WorldFileException('There is no file at "${path.trim()}". Run the command first.');
    }
    try {
      return await file.readAsString();
    } on FileSystemException catch (e) {
      throw WorldFileException('Could not read the file: ${e.message}');
    }
  }
}
