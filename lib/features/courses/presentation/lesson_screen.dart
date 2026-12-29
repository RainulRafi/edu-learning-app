import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/course_repository.dart';
import 'providers.dart';
import 'widgets.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref
        .watch(lessonsProvider(courseId))
        .value
        ?.where((l) => l.id == lessonId)
        .firstOrNull;
    final saved = ref.watch(progressProvider(courseId)).value?[lessonId];
    final pending = ref.watch(pendingProvider).value ?? {};
    final done = pending.contains(lessonId) || saved?['status'] == 'completed';

    Future<void> complete() async {
      final position = (saved?['positionSeconds'] as num?)?.toInt() ?? 0;
      await ref
          .read(courseRepositoryProvider)
          .saveCompleted(courseId, lessonId, position);
      ref.invalidate(pendingProvider);
      if (context.mounted) await syncNow(ref);
    }

    return Scaffold(
      appBar: AppBar(title: Text(lesson?.title ?? 'Lesson')),
      body: lesson == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const OfflineBanner(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        lesson.content ??
                            'This ${lesson.type} lesson has no text to show.',
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      onPressed: done ? null : complete,
                      child: Text(done ? 'Completed' : 'Mark as completed'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
