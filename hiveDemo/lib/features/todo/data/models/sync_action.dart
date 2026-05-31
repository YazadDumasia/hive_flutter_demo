import 'package:hive/hive.dart';
import 'package:hive_demo/features/todo/data/models/todo_model.dart';

part 'sync_action.g.dart';

@HiveType(typeId: 1)
class SyncAction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String actionType; // 'ADD', 'UPDATE', 'DELETE'

  @HiveField(2)
  final TodoModel? todo;

  @HiveField(3)
  final DateTime timestamp;

  SyncAction({
    required this.id,
    required this.actionType,
    this.todo,
    required this.timestamp,
  });
}
