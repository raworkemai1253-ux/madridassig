import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'task_model.dart';
import 'task_repository.dart';
import '../data/mock_task_repository.dart';

class TasksNotifier extends AsyncNotifier<List<TaskModel>> {
  int _currentPage = 1;
  bool _hasMore = true;

  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  @override
  FutureOr<List<TaskModel>> build() async {
    _currentPage = 1;
    _hasMore = true;
    return await _fetchPage(1);
  }

  Future<List<TaskModel>> _fetchPage(int page) async {
    final newTasks = await _repository.getTasks(page: page, limit: 10);
    if (newTasks.length < 10) {
      _hasMore = false;
    }
    _currentPage = page + 1;
    return newTasks;
  }

  Future<void> fetchTasks({bool isRefresh = false}) async {
    if (isRefresh) {
      state = const AsyncValue.loading();
      _currentPage = 1;
      _hasMore = true;
      try {
        final tasks = await _fetchPage(1);
        state = AsyncValue.data(tasks);
      } catch (e, st) {
        state = AsyncValue.error(e, st);
      }
      return;
    }

    if (!_hasMore) return;

    try {
      final newTasks = await _fetchPage(_currentPage);
      if (state is AsyncData) {
        final current = state.value ?? [];
        state = AsyncValue.data([...current, ...newTasks]);
      } else {
        state = AsyncValue.data(newTasks);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createTask(TaskModel task) async {
    try {
      final createdTask = await _repository.createTask(task);
      if (state is AsyncData) {
        final current = state.value ?? [];
        state = AsyncValue.data([createdTask, ...current]);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      final updatedTask = await _repository.updateTask(task);
      if (state is AsyncData) {
        final current = state.value ?? [];
        state = AsyncValue.data(
          current.map((t) => t.id == task.id ? updatedTask : t).toList(),
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      if (state is AsyncData) {
        final current = state.value ?? [];
        state = AsyncValue.data(current.where((t) => t.id != id).toList());
      }
    } catch (e) {
      rethrow;
    }
  }
}

final tasksProvider = AsyncNotifierProvider<TasksNotifier, List<TaskModel>>(
  TasksNotifier.new,
);
