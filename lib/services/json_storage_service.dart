import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/pillar.dart';
import '../models/pillar_items.dart';
import 'file_io_stub.dart' if (dart.library.io) 'file_io_native.dart' as io;

class JsonStorageService extends ChangeNotifier {
  JsonStorageService({this.inMemoryOnly = false});

  static const JsonEncoder _prettyEncoder = JsonEncoder.withIndent('  ');

  final bool inMemoryOnly;
  final Map<PillarType, PillarData> _data = {};
  String? _storageDirPath;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  String? get storageDirPath => _storageDirPath;

  bool get isUsingProjectAssetsDir =>
      _storageDirPath != null && _storageDirPath!.endsWith('assets/data');

  PillarData dataFor(PillarType type) {
    final config = pillarConfigFor(type);
    return _data[type] ?? PillarData(pillarId: config.id);
  }

  Future<void> init() async {
    if (!inMemoryOnly) {
      _storageDirPath = await io.resolveStorageDirectoryPath();
    }

    for (final pillar in sevenPillars) {
      PillarData? loaded;

      if (_storageDirPath != null) {
        final localJson = await io.readLocalFile(
          _storageDirPath!,
          pillar.fileName,
        );
        if (localJson != null && localJson.trim().isNotEmpty) {
          loaded = _parsePillarJson(localJson, pillar.id);
        }
      }

      if (loaded == null) {
        final assetJson = await _loadAssetString(pillar.assetPath);
        if (assetJson != null) {
          loaded = _parsePillarJson(assetJson, pillar.id);
          if (_storageDirPath != null) {
            await io.writeLocalFile(
              _storageDirPath!,
              pillar.fileName,
              _prettyEncoder.convert(loaded.toJson()),
            );
          }
        }
      }

      _data[pillar.type] = loaded ?? PillarData(pillarId: pillar.id);
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<String?> _loadAssetString(String assetPath) async {
    try {
      return await rootBundle.loadString(assetPath);
    } catch (_) {
      return null;
    }
  }

  PillarData _parsePillarJson(String raw, String fallbackId) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PillarData.fromJson(decoded, fallbackId);
      }
    } catch (_) {}
    return PillarData(pillarId: fallbackId);
  }

  Future<void> _savePillar(PillarType type, PillarData updated) async {
    _data[type] = updated;
    notifyListeners();

    if (_storageDirPath != null) {
      final config = pillarConfigFor(type);
      final encoded = _prettyEncoder.convert(updated.toJson());
      await io.writeLocalFile(_storageDirPath!, config.fileName, encoded);
    }
  }

  // --- Task CRUD ---

  Future<void> addTask(PillarType type, TaskItem task) async {
    final current = dataFor(type);
    await _savePillar(
      type,
      current.copyWith(tasks: [task, ...current.tasks]),
    );
  }

  Future<void> updateTask(PillarType type, TaskItem task) async {
    final current = dataFor(type);
    final nextTasks = current.tasks
        .map((t) => t.id == task.id ? task : t)
        .toList();
    await _savePillar(type, current.copyWith(tasks: nextTasks));
  }

  Future<void> deleteTask(PillarType type, String taskId) async {
    final current = dataFor(type);
    final nextTasks = current.tasks.where((t) => t.id != taskId).toList();
    await _savePillar(type, current.copyWith(tasks: nextTasks));
  }

  // --- Habit CRUD ---

  Future<void> addHabit(PillarType type, HabitItem habit) async {
    final current = dataFor(type);
    await _savePillar(
      type,
      current.copyWith(habits: [habit, ...current.habits]),
    );
  }

  Future<void> updateHabit(PillarType type, HabitItem habit) async {
    final current = dataFor(type);
    final nextHabits = current.habits
        .map((h) => h.id == habit.id ? habit : h)
        .toList();
    await _savePillar(type, current.copyWith(habits: nextHabits));
  }

  Future<void> toggleHabitDate(
    PillarType type,
    String habitId,
    DateTime date,
  ) async {
    final current = dataFor(type);
    final nextHabits = current.habits
        .map((h) => h.id == habitId ? h.toggleDate(date) : h)
        .toList();
    await _savePillar(type, current.copyWith(habits: nextHabits));
  }

  Future<void> deleteHabit(PillarType type, String habitId) async {
    final current = dataFor(type);
    final nextHabits = current.habits.where((h) => h.id != habitId).toList();
    await _savePillar(type, current.copyWith(habits: nextHabits));
  }

  // --- Note CRUD ---

  Future<void> addNote(PillarType type, NoteItem note) async {
    final current = dataFor(type);
    await _savePillar(
      type,
      current.copyWith(notes: [note, ...current.notes]),
    );
  }

  Future<void> updateNote(PillarType type, NoteItem note) async {
    final current = dataFor(type);
    final nextNotes = current.notes
        .map((n) => n.id == note.id ? note : n)
        .toList();
    await _savePillar(type, current.copyWith(notes: nextNotes));
  }

  Future<void> deleteNote(PillarType type, String noteId) async {
    final current = dataFor(type);
    final nextNotes = current.notes.where((n) => n.id != noteId).toList();
    await _savePillar(type, current.copyWith(notes: nextNotes));
  }

  // --- Export & Reset ---

  String exportPillarJson(PillarType type) {
    return _prettyEncoder.convert(dataFor(type).toJson());
  }

  String exportAllCombinedJson() {
    final combined = <String, dynamic>{
      'exportedAt': DateTime.now().toIso8601String(),
      'pillars': {
        for (final pillar in sevenPillars)
          pillar.id: dataFor(pillar.type).toJson(),
      },
    };
    return _prettyEncoder.convert(combined);
  }

  Future<String?> exportAllFilesToDisk() async {
    final files = <String, String>{
      for (final pillar in sevenPillars)
        pillar.fileName: exportPillarJson(pillar.type),
      'seven_all_backup.json': exportAllCombinedJson(),
    };
    return io.exportFilesToDownloads(files);
  }

  Future<String?> exportSingleFileToDisk(PillarType type) async {
    final config = pillarConfigFor(type);
    return io.exportFilesToDownloads({
      config.fileName: exportPillarJson(type),
    });
  }

  Future<void> resetAllToAssets() async {
    for (final pillar in sevenPillars) {
      final assetJson = await _loadAssetString(pillar.assetPath);
      final parsed = assetJson != null
          ? _parsePillarJson(assetJson, pillar.id)
          : PillarData(pillarId: pillar.id);
      await _savePillar(pillar.type, parsed);
    }
  }
}
