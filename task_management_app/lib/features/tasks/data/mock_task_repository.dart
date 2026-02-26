import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/error/app_error.dart';
import '../domain/task_repository.dart';
import '../domain/task_model.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/data/mock_auth_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return MockTaskRepository();
});

class MockTaskRepository implements TaskRepository {
  static const _tasksKey = 'mock_tasks';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<List<TaskModel>> getTasks({int page = 1, int limit = 10}) async {
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate loading
    final prefs = await _prefs;
    final String? tasksJson = prefs.getString(_tasksKey);

    if (tasksJson == null) return [];

    final List<dynamic> decoded = jsonDecode(tasksJson);
    final tasks = decoded.map((e) => TaskModel.fromJson(e)).toList();

    // Sort logic (newest first)
    tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Pagination logic
    final startIndex = (page - 1) * limit;
    if (startIndex >= tasks.length) return [];

    final endIndex = (startIndex + limit > tasks.length)
        ? tasks.length
        : startIndex + limit;

    // simulate random error (optional) - let's skip for stability
    return tasks.sublist(startIndex, endIndex);
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final prefs = await _prefs;
    final String? tasksJson = prefs.getString(_tasksKey);

    List<dynamic> currentTasks = tasksJson != null ? jsonDecode(tasksJson) : [];
    currentTasks.add(task.toJson());

    await prefs.setString(_tasksKey, jsonEncode(currentTasks));
    return task;
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final prefs = await _prefs;
    final String? tasksJson = prefs.getString(_tasksKey);

    if (tasksJson == null) throw AppError('No tasks found');

    List<dynamic> currentTasks = jsonDecode(tasksJson);
    final index = currentTasks.indexWhere((t) => t['id'] == task.id);

    if (index == -1) throw AppError('Task not found', code: 'TASK_NOT_FOUND');

    currentTasks[index] = task.toJson();
    await prefs.setString(_tasksKey, jsonEncode(currentTasks));
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final prefs = await _prefs;
    final String? tasksJson = prefs.getString(_tasksKey);

    if (tasksJson == null) return;

    List<dynamic> currentTasks = jsonDecode(tasksJson);
    currentTasks.removeWhere((t) => t['id'] == id);

    await prefs.setString(_tasksKey, jsonEncode(currentTasks));
  }
}
