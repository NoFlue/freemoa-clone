import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../models/domain_models.dart';
import 'status_badge.dart';

class ProjectTopSummary extends StatelessWidget {
  const ProjectTopSummary({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge(
              label: project.employmentType.label,
              backgroundColor: project.employmentType == EmploymentType.onsite
                  ? AppColors.primarySoft
                  : AppColors.warningSoft,
              foregroundColor: AppColors.ink,
            ),
            const StatusBadge(
              label: '모집중',
              backgroundColor: Color(0xFFE9F7F8),
              foregroundColor: Color(0xFF106B75),
            ),
            Text(
              '등록일 · ${formatDate(project.createdAt)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF9AA1AA),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          project.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 22),
        _MetricGrid(project: project),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '관련기술',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            ...project.requiredTechStackTags.map(
              (tag) => Chip(
                label: Text(tag),
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.line),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ProjectSummaryRows extends StatelessWidget {
  const ProjectSummaryRows({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('모집 마감일', project.deadlineLabel),
      ('예상 킥오프 일정', project.kickoffScheduleText),
      ('고용형태', project.employmentType.detailLabel),
      ('프로젝트 분야', project.fieldLabel),
      ('진행 분류', project.progressCategory),
      ('기획 상태', project.planningStatus),
      ('미팅 희망 지역', project.meetingRegionText),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '요약',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 20),
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 520;
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.$1,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        row.$2,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 220,
                      child: Text(
                        row.$1,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        row.$2,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class ProjectWorkDescription extends StatelessWidget {
  const ProjectWorkDescription({required this.project, super.key});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '업무내용',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 22),
        Text(
          project.workDescription,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(height: 1.8, color: AppColors.ink),
        ),
      ],
    );
  }
}

class ProjectDetailTabs extends StatelessWidget {
  const ProjectDetailTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(children: [_DetailTab(label: '요약', active: true)]),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      ('예상비용', project.formattedBudget),
      ('예상기간', '${project.expectedDays}일'),
      ('지원자수', '${project.applicantCount}'),
      ('마감일정', project.dDayLabel),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = constraints.maxWidth >= 820
            ? (constraints.maxWidth - 48) / 4
            : constraints.maxWidth >= 520
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 16,
          runSpacing: 12,
          children: metrics
              .map(
                (metric) => SizedBox(
                  width: tileWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            metric.$1,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              metric.$2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _DetailTab extends StatelessWidget {
  const _DetailTab({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? AppColors.ink : const Color(0xFFA0A5AD),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
