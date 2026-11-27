import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Deletes app-owned local state after the user explicitly confirms account deletion.
class LocalAccountRepository {
  Future<void> deleteAllLocalData() async {
    await (await SharedPreferences.getInstance()).clear();
  }

  Future<File> exportLocalData() async {
    final preferences = await SharedPreferences.getInstance();
    final data = <String, Object?>{};
    for (final key in preferences.getKeys()) {
      data[key] = preferences.get(key);
    }
    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}ai_food_calo_export_${DateTime.now().millisecondsSinceEpoch}.json',
    );
    return file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
  }

  Future<int> importLocalData(File file) async {
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    final entries = <String, Object?>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is String || value is bool || value is int || value is double) {
        entries[entry.key] = value;
      } else if (value is List && value.every((item) => item is String)) {
        entries[entry.key] = value.cast<String>();
      } else {
        throw const FormatException('Unsupported preference value');
      }
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    for (final entry in entries.entries) {
      final value = entry.value;
      switch (value) {
        case String():
          await preferences.setString(entry.key, value);
        case bool():
          await preferences.setBool(entry.key, value);
        case int():
          await preferences.setInt(entry.key, value);
        case double():
          await preferences.setDouble(entry.key, value);
        case List<String>():
          await preferences.setStringList(entry.key, value);
        case null:
          throw const FormatException('Null preferences are not supported');
        default:
          throw const FormatException('Unsupported preference value');
      }
    }
    return entries.length;
  }
}
