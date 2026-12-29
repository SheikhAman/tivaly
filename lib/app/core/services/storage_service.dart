import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageService extends GetxService {
  static StorageService get to => Get.find();

  GetStorage? _boxInstance;
  GetStorage get _box => _boxInstance ??= GetStorage();

  StorageService({GetStorage? box}) : _boxInstance = box;

  static const String keyDarkMode = 'is_dark_mode';
  static const String keyLocale = 'app_locale';
  static const String keyPrimaryColorIndex = 'primary_color_index';
  static const String keyAutoPlay = 'auto_play';
  static const String keyHardwareAcceleration = 'hardware_acceleration';

  static Future<StorageService> init() async {
    await GetStorage.init();
    return StorageService();
  }

  // Generic methods
  T? read<T>(String key, {T? defaultValue}) {
    return _box.read<T>(key) ?? defaultValue;
  }

  Future<void> write(String key, dynamic value) async {
    await _box.write(key, value);
  }

  Future<void> remove(String key) async {
    await _box.remove(key);
  }

  bool hasData(String key) {
    return _box.hasData(key);
  }

  Future<void> clearAll() async {
    await _box.erase();
  }

  // App settings getters & setters
  bool get isDarkMode => read<bool>(keyDarkMode, defaultValue: true) ?? true;
  Future<void> setDarkMode(bool value) async {
    await write(keyDarkMode, value);
  }

  String get localeCode =>
      read<String>(keyLocale, defaultValue: 'en_US') ?? 'en_US';
  Future<void> setLocaleCode(String code) async {
    await write(keyLocale, code);
  }

  int get primaryColorIndex =>
      read<int>(keyPrimaryColorIndex, defaultValue: 0) ?? 0;
  Future<void> setPrimaryColorIndex(int index) async {
    await write(keyPrimaryColorIndex, index);
  }

  bool get autoPlay => read<bool>(keyAutoPlay, defaultValue: true) ?? true;
  Future<void> setAutoPlay(bool value) async {
    await write(keyAutoPlay, value);
  }

  bool get hardwareAcceleration =>
      read<bool>(keyHardwareAcceleration, defaultValue: true) ?? true;
  Future<void> setHardwareAcceleration(bool value) async {
    await write(keyHardwareAcceleration, value);
  }
}
