import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline copy of server data, plus progress that is waiting to be sent.
class LocalStore {
  late final _prefs = SharedPreferencesAsync();

  Future<dynamic> read(String key) async {
    final text = await _prefs.getString(key);
    return text == null ? null : jsonDecode(text);
  }

  Future<void> write(String key, Object value) =>
      _prefs.setString(key, jsonEncode(value));

  Future<void> delete(String key) => _prefs.remove(key);

  Future<Set<String>> keys() => _prefs.getKeys();

  Future<void> clear() => _prefs.clear();

  /// Another student on the same phone must not see or send this data.
  Future<void> claim(String email) async {
    if (await read('owner') != email) await clear();
    await write('owner', email);
  }
}

final localStoreProvider = Provider((ref) => LocalStore());
