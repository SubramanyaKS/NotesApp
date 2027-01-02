import 'package:hive/hive.dart';

abstract interface class SettingsRepository {
  T? get<T>(String key);
  void put(String key, dynamic value);
}

class HiveSettingsRepository implements SettingsRepository {
  final Box _box;

  HiveSettingsRepository(this._box);

  @override
  T? get<T>(String key) {
    final value = _box.get(key);
    return value is T ? value : null;
  }

  @override
  void put(String key, dynamic value) {
    _box.put(key, value);
  }
}
