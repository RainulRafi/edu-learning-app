import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers.dart';
import 'widgets.dart';

class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessons = ref.watch(lessonsProvider(courseId));
    final progress = ref.watch(progressProvider(courseId)).value ?? {};
    final pending = ref.watch(pendingProvider).value ?? {};

    bool done(String id) =>
        pending.contains(id) || progress[id]?['status'] == 'completed';
    void open(String id) => context.push('/courses/$courseId/lessons/$id');

    return Scaffold(
      appBar: AppBar(title: const Text('Lessons')),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: lessons.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorRetry(
                error: e,
                onRetry: () => ref.invalidate(lessonsProvider(courseId)),
              ),
              data: (list) {
                final next = list
                    .where((l) => !l.isLocked && !done(l.id))
                    .firstOrNull;
                return ListView(
                  children: [
                    if (next != null)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: FilledButton(
                          onPressed: () => open(next.id),
                          child: Text('Continue: ${next.title}'),
                        ),
                      ),
                    for (final lesson in list)
                      ListTile(
                        leading: Icon(
                          lesson.isLocked
                              ? Icons.lock
                              : done(lesson.id)
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                        ),
                        title: Text(lesson.title),
                        subtitle: Text(
                          pending.contains(lesson.id)
                              ? '${lesson.type} · waiting to sync'
                              : lesson.type,
                        ),
                        onTap: lesson.isLocked ? null : () => open(lesson.id),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
