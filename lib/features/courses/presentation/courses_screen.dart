import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_controller.dart';
import 'providers.dart';
import 'widgets.dart';

class CoursesScreen extends ConsumerStatefulWidget {
  const CoursesScreen({super.key});

  @override
  ConsumerState<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends ConsumerState<CoursesScreen> {
  @override
  void initState() {
    super.initState();
    // Send anything left from the last session
    Future.microtask(() {
      if (mounted) syncNow(ref);
    });
  }

  Future<void> _refresh() async {
    await syncNow(ref);
    ref.invalidate(coursesProvider);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(onlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) _refresh();
    });
    final courses = ref.watch(coursesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My courses'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: courses.when(
              skipLoadingOnRefresh: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorRetry(
                error: e,
                onRetry: () => ref.invalidate(coursesProvider),
              ),
              data: (list) => RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    if (list.isEmpty)
                      const ListTile(title: Text('No enrolled courses yet.')),
                    for (final course in list)
                      ListTile(
                        title: Text(course.title),
                        subtitle: LinearProgressIndicator(
                          value: course.percent / 100,
                        ),
                        trailing: Text('${course.percent}%'),
                        onTap: () => context.push('/courses/${course.id}'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
