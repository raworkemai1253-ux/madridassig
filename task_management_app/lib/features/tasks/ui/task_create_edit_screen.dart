import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../domain/task_model.dart';
import '../domain/tasks_notifier.dart';

class TaskCreateEditScreen extends ConsumerStatefulWidget {
  final String? taskId;

  const TaskCreateEditScreen({super.key, this.taskId});

  @override
  ConsumerState<TaskCreateEditScreen> createState() =>
      _TaskCreateEditScreenState();
}

class _TaskCreateEditScreenState extends ConsumerState<TaskCreateEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  TaskStatus _status = TaskStatus.todo;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  TaskModel? _existingTask;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.taskId != null) {
        final tasksState = ref.read(tasksProvider);
        if (tasksState is AsyncData) {
          try {
            _existingTask = tasksState.value?.firstWhere(
              (t) => t.id == widget.taskId,
            );
            if (_existingTask != null) {
              setState(() {
                _titleController.text = _existingTask!.title;
                _descController.text = _existingTask!.description;
                _status = _existingTask!.status;
                _dueDate = _existingTask!.dueDate;
              });
            }
          } catch (_) {
            // not found
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _saveTask() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        if (_existingTask != null) {
          final updated = _existingTask!.copyWith(
            title: _titleController.text,
            description: _descController.text,
            status: _status,
            dueDate: _dueDate,
          );
          await ref.read(tasksProvider.notifier).updateTask(updated);
        } else {
          final newTask = TaskModel(
            title: _titleController.text,
            description: _descController.text,
            status: _status,
            dueDate: _dueDate,
          );
          await ref.read(tasksProvider.notifier).createTask(newTask);
        }

        if (mounted) {
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving task: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.taskId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Task' : 'New Task')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _titleController,
                label: 'Title',
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descController,
                label: 'Description',
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text('Due Date:', style: TextStyle(fontSize: 16)),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(DateFormat.yMMMd().format(_dueDate)),
                    onPressed: () => _selectDate(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Status:', style: TextStyle(fontSize: 16)),
                  const Spacer(),
                  DropdownButton<TaskStatus>(
                    value: _status,
                    onChanged: (TaskStatus? val) {
                      if (val != null) {
                        setState(() => _status = val);
                      }
                    },
                    items: TaskStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.name.toUpperCase()),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTask,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                          isEditing ? 'Save Changes' : 'Create Task',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
