import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/look_model.dart';

final localStorageServiceProvider = Provider<LocalStorageService>(
  (ref) => LocalStorageService(),
);

class LocalStorageService {
  static const String looksBoxName = 'looks_box';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(looksBoxName);
  }

  Box get _box => Hive.box(looksBoxName);

  Future<void> saveLook(LookModel look) async {
    await _box.put(look.id, look.toMap());
  }

  Future<void> updateLook(LookModel look) async {
    await _box.put(look.id, look.toMap());
  }

  Future<void> deleteLook(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAllLooks() async {
    await _box.clear();
  }

  List<LookModel> getAllLooks() {
    final looks = _box.values
        .map((item) => LookModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    looks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return looks;
  }

  List<LookModel> getSavedLooks() {
    return getAllLooks().where((e) => e.isSaved).toList();
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
