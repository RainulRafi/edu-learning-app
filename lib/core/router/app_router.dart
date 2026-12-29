import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/courses/presentation/courses_screen.dart';
import '../../features/courses/presentation/lesson_screen.dart';
import '../../features/courses/presentation/lessons_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (auth.isLoading) return '/splash';
      final at = state.matchedLocation;
      if (!(auth.value ?? false)) return at == '/login' ? null : '/login';
      return at == '/login' || at == '/splash' ? '/' : null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/',
        builder: (_, _) => const CoursesScreen(),
        routes: [
          GoRoute(
            path: 'courses/:courseId',
            builder: (_, state) =>
                LessonsScreen(courseId: state.pathParameters['courseId']!),
            routes: [
              GoRoute(
                path: 'lessons/:lessonId',
                builder: (_, state) => LessonScreen(
                  courseId: state.pathParameters['courseId']!,
                  lessonId: state.pathParameters['lessonId']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
