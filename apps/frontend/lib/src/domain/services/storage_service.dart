import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class AppStorageService {
  final SharedPreferencesAsync _sharedStorage = SharedPreferencesAsync();
  final FlutterSecureStorage _secureStorage = FlutterSecureStorage(
      aOptions: const AndroidOptions(encryptedSharedPreferences: true, sharedPreferencesName: 'trendo'),
      iOptions: const IOSOptions(accountName: 'trendo_secure_storage', synchronizable: false));

  AppStorageService();

  Future<void> setSecureData(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  Future<String?> getSecureData(String key) async {
    return await _secureStorage.read(key: key);
  }

  Future<void> removeSecureData(String key) async {
    await _secureStorage.delete(key: key);
  }

  Future<void> setData<T>(String key, T value) async {
    if (value is int) {
      await _sharedStorage.setInt(key, value);
    } else if (value is double) {
      await _sharedStorage.setDouble(key, value);
    } else if (value is bool) {
      await _sharedStorage.setBool(key, value);
    } else if (value is List) {
      final List<String> convertedList = value.map(_stringifyData).toList();
      await _sharedStorage.setStringList(key, convertedList);
    } else if (value is Map<String, dynamic>) {
      final String encodedMap = jsonEncode(value);
      await _sharedStorage.setString(key, encodedMap);
    } else {
      await _sharedStorage.setString(key, value.toString());
    }
  }

  Future<T?> getData<T>(String key, {T Function(Map<String, dynamic>)? fromJson}) async {
    if (T == int) {
      return await _sharedStorage.getInt(key) as T?;
    } else if (T == double) {
      return await _sharedStorage.getDouble(key) as T?;
    } else if (T == bool) {
      return await _sharedStorage.getBool(key) as T?;
    } else if (fromJson != null) {
      final String? value = await _sharedStorage.getString(key);
      if (value == null) return null;
      return fromJson(jsonDecode(value));
    } else {
      return await _sharedStorage.getString(key) as T?;
    }
  }

  Future<List<T>> getDataList<T>(String key, {T Function(Map<String, dynamic>)? fromJson}) async {
    final List<String>? list = await _sharedStorage.getStringList(key);
    if (list == null) return [];
    return list.map((item) => fromJson != null ? fromJson(jsonDecode(item)) : jsonDecode(item) as T).toList();
  }

  Future<void> removeData(String key) async {
    await _sharedStorage.remove(key);
  }

  Future<Set<String>> getKeys() async {
    return await _sharedStorage.getKeys();
  }

  String _stringifyData(dynamic data) {
    if (data is Map<String, dynamic>) {
      return jsonEncode(data);
    } else if (data is List) {
      final List<String> stringList = data.map(_stringifyData).toList();
      return jsonEncode(stringList);
    } else {
      return data.toString();
    }
  }
}
