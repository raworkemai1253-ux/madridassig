import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/domain/auth_notifier.dart';
import '../domain/tasks_notifier.dart';
import '../domain/task_model.dart';
import 'widgets/task_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(tasksProvider.notifier).fetchTasks();
    }
  }

  Future<void> _onRefresh() async {
    await ref.read(tasksProvider.notifier).fetchTasks(isRefresh: true);
  }

  void _logout() {
    ref.read(authNotifierProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: tasksState.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                  const Center(
                    child: Text('No tasks found. Tap + to add one!'),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: tasks.length + 1,
              itemBuilder: (context, index) {
                if (index == tasks.length) {
                  // Bottom padding/loading indicator
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(
                      // Only show loading if we are actively fetching more
                      // For simplicity in UI, we just put some space
                      child: SizedBox(height: 50),
                    ),
                  );
                }

                final task = tasks[index];
                return TaskCard(
                  task: task,
                  onTap: () => context.go('/task?id=${task.id}'),
                  onDelete: () {
                    ref.read(tasksProvider.notifier).deleteTask(task.id);
                  },
                  onStatusChanged: (newStatus) {
                    final updated = task.copyWith(status: newStatus);
                    ref.read(tasksProvider.notifier).updateTask(updated);
                  },
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: $err'),
              ElevatedButton(onPressed: _onRefresh, child: const Text('Retry')),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/task'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
