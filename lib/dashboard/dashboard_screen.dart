import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minitaskhub/auth/auth_provider.dart';
import 'package:minitaskhub/dashboard/add_task_modal.dart';
import 'package:minitaskhub/dashboard/task_model.dart';
import 'package:minitaskhub/dashboard/task_provider.dart';
import 'package:minitaskhub/app/theme_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskListAsync = ref.watch(taskListProvider);
    final user = ref.read(currentUserProvider);
    final glassTheme = GlassTheme.of(context);

    // Calculate Stats
    int pendingCount = 0;
    int doneCount = 0;

    taskListAsync.whenData((tasks) {
      pendingCount = tasks.where((t) => !t.isCompleted).length;
      doneCount = tasks.where((t) => t.isCompleted).length;
    });

    return Scaffold(
      extendBody: true,
      backgroundColor: glassTheme.backgroundBase,
      body: Stack(
        children: [
          const _DashboardBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(userName: user?.email?.split('@')[0] ?? 'User'),
                const SizedBox(height: 20),
                _StatsRow(pending: pendingCount, done: doneCount), 
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    "Tasks",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w300,
                      color: glassTheme.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: taskListAsync.when(
                    data: (tasks) {
                      if (tasks.isEmpty) {
                        return Center(
                          child: Text("No tasks yet. Float one up!",
                              style: TextStyle(color: glassTheme.textSecondary)),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: _LevitatingTaskCard(task: task),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, s) => Center(child: Text("Error: $e")),
                  ),
                ),
              ],
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: _FloatingBottomNav(),
          ),
        ],
      ),
    );
  }
}

class _DashboardBackground extends ConsumerWidget {
  const _DashboardBackground();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glassTheme = GlassTheme.of(context);
    return Container(
      color: glassTheme.backgroundBase,
      child: Stack(
        children: [
          Positioned(
            top: -200, left: -100,
            child: _BlurBlob(color: glassTheme.blob1.withOpacity(0.2), size: 500),
          ),
          Positioned(
            bottom: -100, right: -100,
            child: _BlurBlob(color: glassTheme.blob2.withOpacity(0.1), size: 400),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: Container(color: glassTheme.glassColor.withOpacity(0.05)),
          ),
        ],
      ),
    );
  }
}

class _BlurBlob extends StatelessWidget {
  final Color color;
  final double size;
  const _BlurBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _Header extends ConsumerWidget {
  final String userName;
  const _Header({required this.userName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glassTheme = GlassTheme.of(context);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          color: glassTheme.glassColor, // Theme aware
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Good Morning,",
                      style: TextStyle(fontSize: 16, color: glassTheme.textSecondary)),
                  Text(userName,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w200, color: glassTheme.textPrimary)),
                ],
              ),
              Row(
                children: [
                   IconButton(
                    icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.teal),
                    onPressed: () {
                      ref.read(themeProvider.notifier).toggleTheme();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.teal),
                    onPressed: () {
                      ref.read(authControllerProvider.notifier).signOut();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int pending;
  final int done;

  const _StatsRow({required this.pending, required this.done});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(child: _GlassCubeStat(label: "Pending", count: "$pending", color: Colors.orange)),
          const SizedBox(width: 16),
          Expanded(child: _GlassCubeStat(label: "Done", count: "$done", color: Colors.green)),
        ],
      ),
    );
  }
}

class _GlassCubeStat extends StatelessWidget {
  final String label;
  final String count;
  final Color color;
  const _GlassCubeStat({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    final glassTheme = GlassTheme.of(context);
    return Container(
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
        ),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
        ],
        border: Border.all(color: glassTheme.glassBorder),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10, bottom: -10,
            child: Icon(Icons.check_circle_outline, size: 60, color: Colors.white.withOpacity(0.1)),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(count, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color.withOpacity(0.9))),
                Text(label, style: TextStyle(color: color.withOpacity(0.7), fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevitatingTaskCard extends ConsumerStatefulWidget {
  final Task task;

  const _LevitatingTaskCard({required this.task});

  @override
  ConsumerState<_LevitatingTaskCard> createState() => _LevitatingTaskCardState();
}

class _LevitatingTaskCardState extends ConsumerState<_LevitatingTaskCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _animation = Tween<double>(begin: 0, end: 10).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glassTheme = GlassTheme.of(context);
    final color = widget.task.isCompleted ? Colors.green : Colors.blueAccent;

    return Dismissible(
      key: Key(widget.task.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        color: Colors.redAccent.withOpacity(0.1),
        child: const Icon(Icons.delete, color: Colors.redAccent),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) {
        ref.read(taskActionProvider.notifier).deleteTask(widget.task.id);
      },
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -_animation.value),
            child: GestureDetector(
              onTap: () {
                 ref.read(taskActionProvider.notifier).toggleTaskComplete(widget.task);
              },
              onLongPress: () {
                 AddTaskModal.show(context, task: widget.task);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: glassTheme.glassColor, // Theme Aware
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: glassTheme.glassBorder),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.2 + (_animation.value / 50)),
                      blurRadius: 20 + _animation.value,
                      spreadRadius: -5,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          Container(
                            width: 4, height: 40,
                            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.task.title,
                                    style: TextStyle(
                                      fontSize: 18, 
                                      color: glassTheme.textPrimary, // Theme Aware
                                      decoration: widget.task.isCompleted ? TextDecoration.lineThrough : null,
                                    )),
                                if (widget.task.isCompleted)
                                Text("Completed", style: TextStyle(fontSize: 14, color: Colors.green.withOpacity(0.8))),
                              ],
                            ),
                          ),
                          if (widget.task.isCompleted)
                            const Icon(Icons.check_circle, color: Colors.green)
                          else
                            Icon(Icons.circle_outlined, color: Colors.teal.withOpacity(0.3)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FloatingBottomNav extends StatelessWidget {
  const _FloatingBottomNav();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 70, width: 250,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.05),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: Colors.white.withOpacity(0.4)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.home_outlined), color: Colors.teal.shade800),
                FloatingActionButton(
                  onPressed: () => AddTaskModal.show(context),
                  elevation: 0,
                  backgroundColor: Colors.teal.shade400,
                  mini: true,
                  shape: const CircleBorder(),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
                IconButton(
                  onPressed: () async {
                    await showDatePicker(
                      context: context, 
                      firstDate: DateTime(2020), 
                      lastDate: DateTime(2030),
                      initialDate: DateTime.now()
                    );
                  }, 
                  icon: const Icon(Icons.calendar_today_outlined), 
                  color: Colors.teal.shade800
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
