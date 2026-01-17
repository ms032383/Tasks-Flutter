import 'package:flutter_test/flutter_test.dart';
import 'package:minitaskhub/dashboard/task_model.dart';

void main() {
  group('Task Model', () {
    test('fromJson creates correct Task object', () {
      final json = {
        'id': '123',
        'title': 'Test Task',
        'is_completed': true,
        'user_id': 'user_456',
        'created_at': '2023-10-27T10:00:00.000Z',
      };

      final task = Task.fromJson(json);

      expect(task.id, '123');
      expect(task.title, 'Test Task');
      expect(task.isCompleted, true);
      expect(task.userId, 'user_456');
      expect(task.createdAt, DateTime.parse('2023-10-27T10:00:00.000Z'));
    });

    test('toJson creates correct Map', () {
      final task = const Task(
        id: '123',
        title: 'Test Task',
        isCompleted: true,
        userId: 'user_456',
      );

      final json = task.toJson();

      expect(json['title'], 'Test Task');
      expect(json['is_completed'], true);
      expect(json['user_id'], 'user_456');
      // created_at is optional in toJson based on our implementation
    });
  });
}
