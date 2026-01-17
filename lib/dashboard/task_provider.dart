import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minitaskhub/auth/auth_provider.dart';
import 'package:minitaskhub/dashboard/task_model.dart';

// Task List Stream Provider
final taskListProvider = StreamProvider<List<Task>>((ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  // Re-build stream when user changes (though usually service stays same, 
  // but stream depends on current user ID)
  ref.watch(currentUserProvider); 
  
  return supabaseService.getTasksStream();
});

// Task Controller for mutations (Add, Delete, Update)
// We use a separate AsyncNotifier just for the state of the *action* (loading/error)
// The list update happens automatically via the Stream.
final taskActionProvider = AsyncNotifierProvider<TaskActionNotifier, void>(() {
  return TaskActionNotifier();
});

class TaskActionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // No initial state
  }

  Future<void> addTask(String title) async {
    final supabaseService = ref.read(supabaseServiceProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => supabaseService.addTask(title));
    ref.invalidate(taskListProvider);
  }

  Future<void> toggleTaskComplete(Task task) async {
    final supabaseService = ref.read(supabaseServiceProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => supabaseService.toggleTaskComplete(task.id, !task.isCompleted));
    ref.invalidate(taskListProvider);
  }

  Future<void> updateTask(Task task) async {
    final supabaseService = ref.read(supabaseServiceProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => supabaseService.updateTask(task));
    ref.invalidate(taskListProvider);
  }

  Future<void> deleteTask(String taskId) async {
    final supabaseService = ref.read(supabaseServiceProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => supabaseService.deleteTask(taskId));
    ref.invalidate(taskListProvider);
  }
}
