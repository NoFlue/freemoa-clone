import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/domain_models.dart';
import '../state/app_scope.dart';
import '../widgets/page_frame.dart';
import '../widgets/project_card.dart';

class ProjectListPage extends StatefulWidget {
  const ProjectListPage({super.key});

  @override
  State<ProjectListPage> createState() => _ProjectListPageState();
}

class _ProjectListPageState extends State<ProjectListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppScope.read(context).loadProjects();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final projects = state.visibleProjects;

    return PageFrame(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: CenteredContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ProjectSearchHeader(),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<ProjectSort>(
                      initialValue: state.projectSort,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: ProjectSort.values
                          .map(
                            (sort) => DropdownMenuItem<ProjectSort>(
                              value: sort,
                              child: Text(sort.label),
                            ),
                          )
                          .toList(),
                      onChanged: (sort) {
                        if (sort != null) {
                          AppScope.read(context).setProjectSort(sort);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 880;
                  if (!wide) {
                    return Column(
                      children: [
                        const _ProjectFilterPanel(),
                        const SizedBox(height: 16),
                        _ProjectListSection(projects: projects),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 260, child: _ProjectFilterPanel()),
                      const SizedBox(width: 24),
                      Expanded(child: _ProjectListSection(projects: projects)),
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

class _ProjectSearchHeader extends StatefulWidget {
  const _ProjectSearchHeader();

  @override
  State<_ProjectSearchHeader> createState() => _ProjectSearchHeaderState();
}

class _ProjectSearchHeaderState extends State<_ProjectSearchHeader> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    if (_searchController.text != state.projectSearchKeyword) {
      _searchController.value = TextEditingValue(
        text: state.projectSearchKeyword,
        selection: TextSelection.collapsed(
          offset: state.projectSearchKeyword.length,
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            final title = RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
                children: const [
                  TextSpan(
                    text: '프로젝트',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  TextSpan(text: '를 찾아보세요.'),
                ],
              ),
            );
            final search = TextField(
              controller: _searchController,
              onChanged: AppScope.read(context).setProjectSearchKeyword,
              decoration: const InputDecoration(
                hintText: '프로젝트 검색어를 입력해주세요.',
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.keyboard_arrow_down),
              ),
            );

            if (!wide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, const SizedBox(height: 18), search],
              );
            }

            return Row(
              children: [
                Expanded(child: title),
                const SizedBox(width: 32),
                Expanded(child: search),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProjectFilterPanel extends StatelessWidget {
  const _ProjectFilterPanel();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final controller = AppScope.read(context);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                '프로젝트 필터',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 8),
            child: Text(
              '프로젝트 형태',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          ...ProjectEmploymentFilter.values.map((filter) {
            final selected = state.employmentFilter == filter;
            return ListTile(
              dense: true,
              leading: Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? AppColors.primary : const Color(0xFFB8C0CC),
              ),
              title: Text(filter.label),
              onTap: () => controller.setEmploymentFilter(filter),
            );
          }),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _ProjectListSection extends StatelessWidget {
  const _ProjectListSection({required this.projects});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ProjectList(projects: projects),
        const SizedBox(height: 18),
        const _ProjectPagination(),
      ],
    );
  }
}

class _ProjectList extends StatelessWidget {
  const _ProjectList({required this.projects});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('조건에 맞는 프로젝트가 없습니다.')),
        ),
      );
    }

    return Column(
      children: projects
          .map((project) => ProjectCard(project: project))
          .toList(),
    );
  }
}

class _ProjectPagination extends StatelessWidget {
  const _ProjectPagination();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final controller = AppScope.read(context);
    final totalPages = state.projectTotalPages;

    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        IconButton.outlined(
          tooltip: '이전 페이지',
          onPressed: state.hasPreviousProjectPage && !state.isLoading
              ? () => controller.setProjectPage(state.projectPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        ..._visiblePages(state.projectPage, totalPages).map((page) {
          if (page == null) {
            return const SizedBox(
              width: 32,
              height: 40,
              child: Center(child: Text('...')),
            );
          }

          final selected = page == state.projectPage;
          final label = '${page + 1}';
          final buttonStyle = selected
              ? FilledButton.styleFrom(
                  minimumSize: const Size(42, 42),
                  padding: EdgeInsets.zero,
                )
              : OutlinedButton.styleFrom(
                  minimumSize: const Size(42, 42),
                  padding: EdgeInsets.zero,
                );

          if (selected) {
            return FilledButton(
              style: buttonStyle,
              onPressed: () {},
              child: Text(label),
            );
          }

          return OutlinedButton(
            style: buttonStyle,
            onPressed: state.isLoading
                ? null
                : () => controller.setProjectPage(page),
            child: Text(label),
          );
        }),
        IconButton.outlined(
          tooltip: '다음 페이지',
          onPressed: state.hasNextProjectPage && !state.isLoading
              ? () => controller.setProjectPage(state.projectPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  List<int?> _visiblePages(int currentPage, int totalPages) {
    if (totalPages <= 7) {
      return List<int?>.generate(totalPages, (index) => index);
    }

    final pages = <int?>[0];
    final start = (currentPage - 1).clamp(1, totalPages - 2);
    final end = (currentPage + 1).clamp(1, totalPages - 2);

    if (start > 1) {
      pages.add(null);
    }
    for (var page = start; page <= end; page += 1) {
      pages.add(page);
    }
    if (end < totalPages - 2) {
      pages.add(null);
    }
    pages.add(totalPages - 1);
    return pages;
  }
}
