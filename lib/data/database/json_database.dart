import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

// A simple JSON-file-backed database for persisting lists of data.
class JsonDatabase {
  // Base name of the JSON file (without extension).
  final String fileName;

  JsonDatabase(this.fileName);

  Future<File> get _file async {
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$fileName.json';
    return File(path);
  }

  // Encodes [data] as JSON and writes it to the backing file.
  // Overwrites the file if it already exists.
  Future<void> save(List<dynamic> data) async {
    final file = await _file;
    final jsonString = jsonEncode(data);
    await file.writeAsString(jsonString);
  }

  // Reads and decodes the backing JSON file.
  Future<List<dynamic>?> load() async {
    final file = await _file;
    if (await file.exists()) {
      final jsonString = await file.readAsString();
      return jsonDecode(jsonString) as List<dynamic>;
    }
    return null;
  }

  // Deletes the backing JSON file if it exists.
  Future<void> clear() async {
    final file = await _file;
    if (await file.exists()) {
      await file.delete();
    }
  }
}
