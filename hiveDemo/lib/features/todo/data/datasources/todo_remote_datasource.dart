import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive_demo/core/errors/exceptions.dart';
import 'package:hive_demo/features/todo/data/models/todo_model.dart';

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos();
  Future<TodoModel> addTodo(TodoModel todo);
  Future<TodoModel> updateTodo(TodoModel todo);
  Future<void> deleteTodo(String id);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final http.Client client;
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  TodoRemoteDataSourceImpl({required this.client});

  @override
  Future<List<TodoModel>> getTodos() async {
    try {
      // Fetch only first 15 todos to make the dashboard look extremely clean and premium
      final response = await client.get(
        Uri.parse('$baseUrl/todos?_limit=15'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => TodoModel.fromJson(json)).toList();
      } else {
        throw ServerException('Failed to fetch todos: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TodoModel> addTodo(TodoModel todo) async {
    try {
      final response = await client.post(
        Uri.parse('$baseUrl/todos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(todo.toJson()),
      );

      if (response.statusCode == 201) {
        // JSONPlaceholder always returns id: 201 for POST.
        // To prevent ID collisions, we preserve our generated UUID id!
        return todo;
      } else {
        throw ServerException('Failed to add todo: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<TodoModel> updateTodo(TodoModel todo) async {
    try {
      // JSONPlaceholder is mock, so it returns status 200 for PUT requests.
      // But wait! If we pass an offline UUID (like negative timestamp or generated UUID),
      // PUT to JSONPlaceholder might fail with 500/404 because that ID does not exist on their mock DB.
      // To prevent this from crashing, we can catch 404 or gracefully mock sync-update if the ID is not an integer between 1 and 200.
      final isRealRemoteId =
          int.tryParse(todo.id) != null && int.parse(todo.id) <= 200;

      if (!isRealRemoteId) {
        // If it's a locally created todo (with a UUID), JSONPlaceholder doesn't actually store it.
        // So we gracefully return the todo directly, acting as a successful mocked PUT sync.
        return todo;
      }

      final response = await client.put(
        Uri.parse('$baseUrl/todos/${todo.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(todo.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonMap = json.decode(response.body);
        return TodoModel.fromJson(jsonMap);
      } else {
        throw ServerException('Failed to update todo: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    try {
      final isRealRemoteId = int.tryParse(id) != null && int.parse(id) <= 200;
      if (!isRealRemoteId) {
        // Mock success for custom offline-created UUIDs
        return;
      }

      final response = await client.delete(
        Uri.parse('$baseUrl/todos/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw ServerException('Failed to delete todo: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
