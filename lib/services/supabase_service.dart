import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:minitaskhub/dashboard/task_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Auth Methods
  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // Task Methods
  Stream<List<Task>> getTasksStream() {
    if (currentUser == null) return const Stream.empty();
    
    return _client
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => Task.fromJson(json)).toList());
  }

  Future<List<Task>> getTasks() async {
    if (currentUser == null) throw Exception('User not logged in');
    
    final response = await _client
        .from('tasks')
        .select()
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false);
    
    final data = response as List<dynamic>;
    return data.map((json) => Task.fromJson(json)).toList();
  }

  Future<Task> addTask(String title) async {
    if (currentUser == null) throw Exception('User not logged in');

    final response = await _client.from('tasks').insert({
      'title': title,
      'user_id': currentUser!.id,
      'is_completed': false,
    }).select().single();

    return Task.fromJson(response);
  }

  Future<void> updateTask(Task task) async {
    if (currentUser == null) throw Exception('User not logged in');

    await _client.from('tasks').update(task.toJson()).eq('id', task.id);
  }
  
  Future<void> toggleTaskComplete(String taskId, bool isCompleted) async {
     await _client.from('tasks').update({'is_completed': isCompleted}).eq('id', taskId);
  }

  Future<void> deleteTask(String taskId) async {
    await _client.from('tasks').delete().eq('id', taskId);
  }
}
