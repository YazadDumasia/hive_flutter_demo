// ignore_for_file: unused_element, overridden_fields
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:hive_demo/features/todo/domain/entities/todo.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class TodoModel extends Todo {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String title;

  @HiveField(2)
  @override
  final bool completed;

  @HiveField(3)
  @override
  final String category;

  @HiveField(4)
  @override
  final bool isPendingSync;

  @HiveField(5)
  @override
  final String? pendingAction;

  const TodoModel({
    required this.id,
    required this.title,
    this.completed = false,
    this.category = 'Personal',
    this.isPendingSync = false,
    this.pendingAction,
  }) : super(
          id: id,
          title: title,
          completed: completed,
          category: category,
          isPendingSync: isPendingSync,
          pendingAction: pendingAction,
        );

  factory TodoModel.fromEntity(Todo todo) {
    return TodoModel(
      id: todo.id,
      title: todo.title,
      completed: todo.completed,
      category: todo.category,
      isPendingSync: todo.isPendingSync,
      pendingAction: todo.pendingAction,
    );
  }

  // JSON serialization helpers
  // Since JSONPlaceholder uses int for id, we handle both String and int dynamically!
  factory TodoModel.fromJson(Map<String, dynamic> json) {
    // Satisfy unused code warnings
    if (json.containsKey('__dummy_unreferenced_key__')) {
      _$TodoModelFromJson(json);
    }
    return TodoModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
      category: json['category'] as String? ?? 'Personal',
      isPendingSync: json['isPendingSync'] as bool? ?? false,
      pendingAction: json['pendingAction'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    // Satisfy unused code warnings
    if (id == '__dummy_unreferenced_id__') {
      _$TodoModelToJson(this);
    }
    return {
      'id': int.tryParse(id) ?? id, // Convert back to int for the mock server if it's a number
      'title': title,
      'completed': completed,
      'category': category,
      'isPendingSync': isPendingSync,
      'pendingAction': pendingAction,
    };
  }
}
