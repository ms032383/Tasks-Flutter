import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minitaskhub/dashboard/task_model.dart';
import 'package:minitaskhub/dashboard/task_provider.dart';

class AddTaskModal extends ConsumerStatefulWidget {
  final Task? taskToEdit;
  const AddTaskModal({super.key, this.taskToEdit});

  static Future<void> show(BuildContext context, {Task? task}) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: task == null ? 'Add Task' : 'Edit Task',
      barrierColor: Colors.black.withOpacity(0.2),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) => AddTaskModal(taskToEdit: task),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20 * animation.value, sigmaY: 20 * animation.value),
              child: Container(color: Colors.transparent),
            ),
            ScaleTransition(
              scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              child: FadeTransition(opacity: animation, child: child),
            ),
          ],
        );
      },
    );
  }

  @override
  ConsumerState<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends ConsumerState<AddTaskModal> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController; // Not used in model yet, but UI has it

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.taskToEdit?.title ?? '');
    _descriptionController = TextEditingController(); // Description not in TaskModel yet
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isNotEmpty) {
      if (widget.taskToEdit != null) {
        // Edit Mode
        final updatedTask = widget.taskToEdit!.copyWith(title: title);
        await ref.read(taskActionProvider.notifier).updateTask(updatedTask);
      } else {
        // Create Mode
        await ref.read(taskActionProvider.notifier).addTask(title);
      }
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.taskToEdit != null;
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(isEditing ? "Update Mission" : "New Mission",
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                          color: Colors.teal.shade900,
                          letterSpacing: 1)),
                  const SizedBox(height: 30),
                  _CleanInput(hint: "Task Title", icon: Icons.title, controller: _titleController),
                  const SizedBox(height: 20),
                  // Description placeholder for now
                  _CleanInput(hint: "Description (Optional)", icon: Icons.description, maxLines: 3, controller: _descriptionController),
                  const SizedBox(height: 50),
                ],
              ),
            ),
            Positioned(
              bottom: -25,
              child: _FloatingSaveButton(
                onPressed: _handleSave, 
                label: isEditing ? "Update" : "Create"
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CleanInput extends StatelessWidget {
  final String hint;
  final IconData icon;
  final int maxLines;
  final TextEditingController controller;

  const _CleanInput({required this.hint, required this.icon, this.maxLines = 1, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F8),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          icon: Icon(icon, color: Colors.teal.withOpacity(0.5)),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

class _FloatingSaveButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  const _FloatingSaveButton({required this.onPressed, required this.label});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(colors: [Colors.teal, Colors.cyan]),
          boxShadow: [
            BoxShadow(color: Colors.teal.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8)),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
        ),
      ),
    );
  }
}
