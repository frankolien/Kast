import 'dart:convert';

import 'package:hive_ce/hive.dart';

class JsonBox {
  JsonBox(this._box);

  final Box<String> _box;

  Object? read(String key) {
    final raw = _box.get(key);
    return raw == null ? null : jsonDecode(raw);
  }

  Future<void> write(String key, Object? json) => _box.put(key, jsonEncode(json));

  Future<void> delete(String key) => _box.delete(key);
}
