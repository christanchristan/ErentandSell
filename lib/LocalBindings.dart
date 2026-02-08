import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:async';

class LocalStorageBindings {
  final storage = FlutterSecureStorage();

  // 'key' is required and cannot be null
  Future<void> writeValue({required String key, required String value}) async {
    await storage.write(key: key, value: value);
  }

  Future<void> deleteValue(String key) async {
    await storage.delete(key: key);
  }

  Future<String> readValue(String key) async {
    // read returns String?, so we provide a default empty string if null
    String? value = await storage.read(key: key);
    return value ?? '';
  }

  Future<void> deleteAll() async {
    await storage.deleteAll();
  }

  Future<Map<String, String>> readAll() async {
    Map<String, String> value = await storage.readAll();
    return value;
  }
}

class LocalStorage {
  // Singleton instance
  static final LocalStorage sharedInstance = LocalStorage._internal();

  factory LocalStorage() => sharedInstance;

  final LocalStorageBindings localStorageBindings = LocalStorageBindings();

  LocalStorage._internal();

  Future<String> loadUserRef(String key) async {
    return await localStorageBindings.readValue(key);
  }

  Future<void> setUserRef({required String key, required String value}) async {
    await localStorageBindings.writeValue(key: key, value: value);
  }

  Future<String> loadAuthStatus(String key) async {
    return await localStorageBindings.readValue(key);
  }

  Future<void> setAuthStatus({required String key, required String value}) async {
    await localStorageBindings.writeValue(key: key, value: value);
  }

  void deleteValue(String key) async {
    await localStorageBindings.deleteValue(key);
  }

  void deleteAll() async {
    await localStorageBindings.deleteAll();
  }

  Future<Map<String, String>> readAll() async {
    return await localStorageBindings.readAll();
  }
}
