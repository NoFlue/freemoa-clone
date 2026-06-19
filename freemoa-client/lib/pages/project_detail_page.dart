import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../models/domain_models.dart';
import '../state/app_scope.dart';
import '../widgets/page_frame.dart';
import '../widgets/project_summary.dart';

class ProjectDetailPage extends StatefulWidget {
  const ProjectDetailPage({required this.projectId, super.key});

  final int? projectId;

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final projectId = widget.projectId;
      if (mounted && projectId != null) {
        final controller = AppScope.read(context);
        final state = AppScope.readState(context);
        controller.loadProject(projectId);
        if (state.isDeveloper) {
          controller.loadDeveloperApplications();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final project = state.projectById(widget.projectId);

    if (project == null) {
      return PageFrame(
        title: '프로젝트 상세',
        child: Center(
          child: Text(
            state.isLoading ? '프로젝트를 불러오는 중입니다.' : '프로젝트를 찾을 수 없습니다.',
          ),
        ),
      );
    }

    final myApplication = state.myApplicationFor(project.id);

    return PageFrame(
      title: '프로젝트 상세',
      child: ColoredBox(
        color: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: CenteredContent(
            maxWidth: 1240,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 980;
                final detail = _DetailBody(project: project);
                final action = _ActionRail(
                  project: project,
                  isDeveloper: state.isDeveloper,
                  myApplication: myApplication,
                );

                if (!wide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [detail, const SizedBox(height: 20), action],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: detail),
                    const SizedBox(width: 28),
                    SizedBox(width: 280, child: action),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectTopSummary(project: project),
        const SizedBox(height: 36),
        const ProjectDetailTabs(),
        const SizedBox(height: 42),
        ProjectSummaryRows(project: project),
        const Divider(height: 64),
        ProjectWorkDescription(project: project),
      ],
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({
    required this.project,
    required this.isDeveloper,
    required this.myApplication,
  });

  final Project project;
  final bool isDeveloper;
  final ProjectApplication? myApplication;

  @override
  Widget build(BuildContext context) {
    final applicationPath = myApplication != null && myApplication!.id != 0
        ? '/projects/${project.id}/apply?applicationId=${myApplication!.id}'
        : '/projects/${project.id}/apply';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isDeveloper ? '지원 상태' : '의뢰 프로젝트',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            Text(
              isDeveloper
                  ? myApplication == null
                        ? '지원서를 작성해 프로젝트에 참여할 수 있습니다.'
                        : '이미 지원한 프로젝트입니다.'
                  : '마이페이지에서 지원자 목록을 확인할 수 있습니다.',
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 18),
            if (isDeveloper)
              FilledButton.icon(
                onPressed: () => context.go(applicationPath),
                icon: Icon(
                  myApplication == null
                      ? Icons.send_outlined
                      : Icons.description_outlined,
                ),
                label: Text(myApplication == null ? '프로젝트 지원' : '나의 지원서 보기'),
              )
            else
              OutlinedButton.icon(
                onPressed: () => context.go('/mypage'),
                icon: const Icon(Icons.people_alt_outlined),
                label: const Text('지원자 관리'),
              ),
          ],
        ),
      ),
    );
  }
}
