import '../domain/task_model.dart';

abstract class TaskRepository {
  Future<List<TaskModel>> getTasks({int page = 1, int limit = 10});
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
}
