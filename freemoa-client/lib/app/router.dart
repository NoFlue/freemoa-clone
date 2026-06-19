import 'package:go_router/go_router.dart';

import '../pages/login_page.dart';
import '../pages/my_page.dart';
import '../pages/project_application_page.dart';
import '../pages/project_detail_page.dart';
import '../pages/project_list_page.dart';
import '../pages/project_request_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/projects',
      name: 'projects',
      builder: (context, state) => const ProjectListPage(),
    ),
    GoRoute(
      path: '/projects/new',
      name: 'project-request',
      builder: (context, state) => const ProjectRequestPage(),
    ),
    GoRoute(
      path: '/projects/:id',
      name: 'project-detail',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        return ProjectDetailPage(projectId: id);
      },
    ),
    GoRoute(
      path: '/projects/:id/apply',
      name: 'project-application',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        final applicationId = int.tryParse(
          state.uri.queryParameters['applicationId'] ?? '',
        );
        return ProjectApplicationPage(
          projectId: id,
          applicationId: applicationId,
        );
      },
    ),
    GoRoute(
      path: '/projects/:projectId/applications/:applicationId',
      name: 'project-application-detail',
      builder: (context, state) {
        final projectId = int.tryParse(state.pathParameters['projectId'] ?? '');
        final applicationId = int.tryParse(
          state.pathParameters['applicationId'] ?? '',
        );
        return ProjectApplicationPage(
          projectId: projectId,
          applicationId: applicationId,
          readOnly: true,
        );
      },
    ),
    GoRoute(
      path: '/mypage',
      name: 'mypage',
      builder: (context, state) => const MyPage(),
    ),
  ],
);
