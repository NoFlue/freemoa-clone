import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../models/domain_models.dart';
import 'status_badge.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.go('/projects/${project.id}'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(
                    label: project.employmentType.label,
                    backgroundColor:
                        project.employmentType == EmploymentType.onsite
                        ? AppColors.primarySoft
                        : AppColors.warningSoft,
                    foregroundColor: AppColors.ink,
                  ),
                  const StatusBadge(
                    label: '모집중',
                    backgroundColor: Color(0xFFE9F7F8),
                    foregroundColor: Color(0xFF106B75),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                project.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...project.fields.map(
                    (field) => Chip(
                      label: Text(field.label),
                      side: const BorderSide(color: AppColors.line),
                      backgroundColor: AppColors.primarySoft,
                      labelStyle: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ...project.requiredTechStackTags
                      .take(3)
                      .map(
                        (tag) => Chip(
                          label: Text(tag),
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.line),
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 18),
              _ProjectMetrics(project: project),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  final client = _ClientSummary(project: project);

                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        client,
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () =>
                                context.go('/projects/${project.id}'),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('상세보기'),
                          ),
                        ),
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 210, child: client),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.go('/projects/${project.id}'),
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('상세보기'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectMetrics extends StatelessWidget {
  const _ProjectMetrics({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      ('예상비용', project.formattedBudget),
      ('예상기간', '${project.expectedDays}일'),
      ('지원자수', '${project.applicantCount}명'),
      ('마감일정', project.dDay >= 0 ? 'D-${project.dDay}' : '마감'),
    ];

    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF3F5F7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Wrap(
            spacing: 70,
            runSpacing: 10,
            children: metrics
                .map(
                  (metric) => SizedBox(
                    width: 150,
                    child: RichText(
                      text: TextSpan(
                        style: DefaultTextStyle.of(context).style,
                        children: [
                          TextSpan(
                            text: '${metric.$1}  ',
                            style: const TextStyle(
                              color: Color(0xFF4B5563),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: metric.$2,
                            style: const TextStyle(
                              color: Color(0xFF24292F),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _ClientSummary extends StatelessWidget {
  const _ClientSummary({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFFFEDD5),
              child: Text(
                project.clientMaskedName.characters.first,
                style: const TextStyle(color: AppColors.primaryDark),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                project.clientMaskedName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
