import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_demo/features/todo/data/models/todo_model.dart';
import 'package:hive_demo/features/todo/data/models/sync_action.dart';

/// Parameters passed to the background Isolate during compute transaction operations
class HiveBackgroundTransactionParams {
  final String path;
  final String boxName;
  final Map<dynamic, dynamic> entriesToPut;
  final List<dynamic> keysToDelete;
  final bool clearFirst;

  HiveBackgroundTransactionParams({
    required this.path,
    required this.boxName,
    required this.entriesToPut,
    required this.keysToDelete,
    required this.clearFirst,
  });
}

/// Dynamic top-level registration helper to register adapters in the spawned Isolate's memory space
void _registerAdaptersInIsolate() {
  try {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TodoModelAdapter());
    }
  } catch (_) {}
  try {
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(SyncActionAdapter());
    }
  } catch (_) {}
}

/// Top-level transaction worker function executed inside the background compute Isolate
Future<void> _hiveBackgroundTransactionWorker(HiveBackgroundTransactionParams params) async {
  // 1. Initialize Hive in the background Isolate
  Hive.init(params.path);

  // 2. Register standard adapters in the Isolate memory space
  _registerAdaptersInIsolate();

  // 3. Open the target Box in the background
  final box = await Hive.openBox(params.boxName);

  // 4. Perform the transaction writes atomically
  if (params.clearFirst) {
    await box.clear();
  }
  if (params.keysToDelete.isNotEmpty) {
    for (final key in params.keysToDelete) {
      await box.delete(key);
    }
  }
  if (params.entriesToPut.isNotEmpty) {
    await box.putAll(params.entriesToPut);
  }

  // 5. Close the box to release file lock in Isolate and flush writes to disk
  await box.close();
}

/// A centralized, generic contract for all local database operations.
/// This decouples data sources from concrete database libraries (like Hive),
/// allowing for easy unit testing, centralized logging/error handling, 
/// and painless future database migrations.
abstract class HiveDatabaseService<T> {
  List<T> getAllValues();
  T? getValue(dynamic key);
  Future<void> saveValue(dynamic key, T value);
  Future<void> saveAllValues(Map<dynamic, T> entries);
  Future<void> deleteValue(dynamic key);
  Future<void> clearBox();
  bool get isBoxEmpty;
  Iterable<T> get rawValues;

  /// Performs heavy write transactions in a separate background Isolate via [compute]
  /// to ensure the main UI thread stays 100% fluid and frame drops are prevented.
  Future<void> performTransactionInBackground({
    required Map<dynamic, T> entriesToPut,
    required List<dynamic> keysToDelete,
    required bool clearFirst,
  });
}

/// Robust concrete implementation of the [HiveDatabaseService] contract.
class HiveDatabaseServiceImpl<T> implements HiveDatabaseService<T> {
  Box<T> _box;
  final String boxName;

  HiveDatabaseServiceImpl(this._box) : boxName = _box.name;

  @override
  List<T> getAllValues() {
    return _box.values.toList();
  }

  @override
  T? getValue(dynamic key) {
    return _box.get(key);
  }

  @override
  Future<void> saveValue(dynamic key, T value) async {
    await _box.put(key, value);
  }

  @override
  Future<void> saveAllValues(Map<dynamic, T> entries) async {
    await _box.putAll(entries);
  }

  @override
  Future<void> deleteValue(dynamic key) async {
    await _box.delete(key);
  }

  @override
  Future<void> clearBox() async {
    await _box.clear();
  }

  @override
  bool get isBoxEmpty => _box.isEmpty;

  @override
  Iterable<T> get rawValues => _box.values;

  @override
  Future<void> performTransactionInBackground({
    required Map<dynamic, T> entriesToPut,
    required List<dynamic> keysToDelete,
    required bool clearFirst,
  }) async {
    String path;
    try {
      final dir = await getApplicationDocumentsDirectory();
      path = dir.path;
    } catch (_) {
      // Fallback to synchronous main thread transaction if path_provider fails
      if (clearFirst) await _box.clear();
      for (final key in keysToDelete) {
        await _box.delete(key);
      }
      if (entriesToPut.isNotEmpty) {
        await _box.putAll(entriesToPut);
      }
      return;
    }

    // 1. Close box on main thread to release the database lock
    await _box.close();

    try {
      // 2. Run heavy write transaction inside background Isolate via compute
      await compute(
        _hiveBackgroundTransactionWorker,
        HiveBackgroundTransactionParams(
          path: path,
          boxName: boxName,
          entriesToPut: entriesToPut,
          keysToDelete: keysToDelete,
          clearFirst: clearFirst,
        ),
      );
    } finally {
      // 3. Re-open the box on the main thread so downstream cache queries keep working!
      _box = await Hive.openBox<T>(boxName);
    }
  }
}
