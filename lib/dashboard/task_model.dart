import 'package:equatable/equatable.dart';

class Task {
  final String id;
  final String title;
  final bool isCompleted;
  final String userId;
  final DateTime? createdAt;

  const Task({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.userId,
    this.createdAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'].toString(),
      title: json['title'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      userId: json['user_id'] as String,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'is_completed': isCompleted,
      'user_id': userId,
      // 'created_at' is handled by DB defaults usually, but can send if needed
    };
  }

  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    String? userId,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
