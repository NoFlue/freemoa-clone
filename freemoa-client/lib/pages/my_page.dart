import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_colors.dart';
import '../data/profile_image_picker.dart';
import '../models/domain_models.dart';
import '../state/app_scope.dart';
import '../widgets/page_frame.dart';
import '../widgets/project_summary.dart';
import '../widgets/status_badge.dart';

class MyPage extends StatefulWidget {
  const MyPage({super.key});

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  int _selectedSection = 0;
  int? _expandedClientProjectId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final controller = AppScope.read(context);
      final state = AppScope.readState(context);
      if (state.isDeveloper) {
        controller.loadDeveloperProfile();
        controller.loadDeveloperApplications();
      } else {
        controller.loadClientProjects();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    if (!state.isDeveloper && _selectedSection == 1) {
      _selectedSection = 0;
    }

    return PageFrame(
      title: '마이페이지',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: CenteredContent(
          maxWidth: 1200,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MyPageNav(
                selectedSection: _selectedSection,
                isDeveloper: state.isDeveloper,
                onChanged: (value) => setState(() => _selectedSection = value),
              ),
              const SizedBox(height: 18),
              if (_selectedSection == 0 && state.isClient)
                _ClientProjectManagement(
                  expandedProjectId: _expandedClientProjectId,
                  onProjectToggle: (projectId) {
                    final shouldExpand = _expandedClientProjectId != projectId;
                    setState(() {
                      _expandedClientProjectId = shouldExpand
                          ? projectId
                          : null;
                    });
                    if (shouldExpand) {
                      AppScope.read(
                        context,
                      ).loadClientProjectApplications(projectId);
                    }
                  },
                  onLoadMoreApplications: (projectId) {
                    AppScope.read(
                      context,
                    ).loadMoreClientProjectApplications(projectId);
                  },
                )
              else if (_selectedSection == 0)
                const _DeveloperProjectManagement()
              else
                const _DeveloperProfilePanel(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyPageNav extends StatelessWidget {
  const _MyPageNav({
    required this.selectedSection,
    required this.isDeveloper,
    required this.onChanged,
  });

  final int selectedSection;
  final bool isDeveloper;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [('프로젝트관리', 0), if (isDeveloper) ('프로필관리', 1)];

    return Card(
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 720;
              return Wrap(
                children: items.map((item) {
                  final index = item.$2;
                  final active = selectedSection == index;
                  return SizedBox(
                    width: compact ? constraints.maxWidth / 2 : 196,
                    child: InkWell(
                      onTap: () => onChanged(index),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF454B55)
                              : AppColors.panel,
                          border: const Border(
                            right: BorderSide(color: Colors.white),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Text(
                            item.$1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: active ? Colors.white : AppColors.ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ClientProjectManagement extends StatelessWidget {
  const _ClientProjectManagement({
    required this.expandedProjectId,
    required this.onProjectToggle,
    required this.onLoadMoreApplications,
  });

  final int? expandedProjectId;
  final ValueChanged<int> onProjectToggle;
  final ValueChanged<int> onLoadMoreApplications;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final projects = state.requestedProjects;

    if (projects.isEmpty) {
      return const _EmptyPanel(label: '의뢰한 프로젝트가 없습니다.');
    }

    return Column(
      children: projects.map((project) {
        final applications = state.applicationsFor(project.id);
        final expanded = expandedProjectId == project.id;

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ClientProjectRow(
                  project: project,
                  applicationCount: applications.length,
                  expanded: expanded,
                  onPressed: () => onProjectToggle(project.id),
                ),
                if (expanded) ...[
                  const Divider(height: 32),
                  ProjectSummaryRows(project: project),
                  const SizedBox(height: 28),
                  Text(
                    '지원자 목록',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (applications.isEmpty)
                    const Text('아직 접수된 지원서가 없습니다.')
                  else
                    Column(
                      children: [
                        for (
                          var index = 0;
                          index < applications.length;
                          index += 1
                        )
                          _ApplicantRow(
                            index: index + 1,
                            projectId: project.id,
                            application: applications[index],
                          ),
                        if (state.hasNextApplicationsFor(project.id)) ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.center,
                            child: OutlinedButton.icon(
                              onPressed: state.isLoading
                                  ? null
                                  : () => onLoadMoreApplications(project.id),
                              icon: const Icon(Icons.expand_more),
                              label: const Text('지원자 더보기'),
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DeveloperProjectManagement extends StatelessWidget {
  const _DeveloperProjectManagement();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final applications = state.myApplications;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 860;
                final filterBar = Wrap(
                  spacing: 14,
                  runSpacing: 10,
                  children: const [
                    _RoundedFilter(label: '전체 프로젝트', active: true),
                  ],
                );
                final search = SizedBox(
                  width: 280,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: '제목을 검색하세요.',
                      suffixIcon: Icon(Icons.search),
                    ),
                    onChanged: AppScope.read(context).setProjectSearchKeyword,
                  ),
                );

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [filterBar, const SizedBox(height: 14), search],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: filterBar),
                    search,
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            const Divider(height: 34),
            if (applications.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('지원한 프로젝트가 없습니다.')),
              )
            else
              Column(
                children: applications.map((application) {
                  final project = state.projectById(application.projectId);
                  if (project == null) {
                    return const SizedBox.shrink();
                  }
                  return _DeveloperProjectRow(project: project);
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _DeveloperProfilePanel extends StatefulWidget {
  const _DeveloperProfilePanel();

  @override
  State<_DeveloperProfilePanel> createState() => _DeveloperProfilePanelState();
}

class _DeveloperProfilePanelState extends State<_DeveloperProfilePanel> {
  late final TextEditingController _businessYearController;
  late final TextEditingController _tagInputController;
  late final TextEditingController _introductionController;
  late List<String> _searchTags;
  late Set<SupportField> _supportFields;
  late bool _isAvailable;
  late bool _isResidentAvailable;
  late BusinessType _businessType;

  @override
  void initState() {
    super.initState();
    final profile = AppScope.readState(context).developerProfile;
    _supportFields = {...profile.supportFields};
    _isAvailable = profile.isAvailable;
    _isResidentAvailable = profile.isResidentAvailable;
    _businessType = profile.businessType;
    _businessYearController = TextEditingController(
      text: '${profile.businessYear}',
    );
    _tagInputController = TextEditingController();
    _searchTags = profile.searchTags.take(5).toList();
    _introductionController = TextEditingController(text: profile.introduction);
  }

  @override
  void dispose() {
    _businessYearController.dispose();
    _tagInputController.dispose();
    _introductionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = AppScope.watch(context).developerProfile;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '기본정보',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 34),
            _ProfileFormRow(
              label: '프로필 이미지',
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 54,
                    backgroundColor: const Color(0xFFE5E7EB),
                    backgroundImage: profile.profileImageUrl.isEmpty
                        ? null
                        : NetworkImage(profile.profileImageUrl),
                    child: profile.profileImageUrl.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 64,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: 28),
                  OutlinedButton(
                    onPressed: _uploadImage,
                    child: const Text('업데이트'),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    tooltip: '프로필 이미지 삭제',
                    onPressed: () {},
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
            _ProfileFormRow(
              label: '지원분야',
              requiredMark: true,
              child: Wrap(
                spacing: 18,
                runSpacing: 8,
                children: SupportField.values.map((field) {
                  return SizedBox(
                    width: 120,
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _supportFields.contains(field),
                      onChanged: (_) {
                        setState(() {
                          if (_supportFields.contains(field)) {
                            _supportFields.remove(field);
                          } else {
                            _supportFields.add(field);
                          }
                        });
                      },
                      title: Text(field.label),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  );
                }).toList(),
              ),
            ),
            _ProfileFormRow(
              label: '활동가능여부',
              helper: '* 클라이언트에게 지원요청을 받으려면 활동중으로 체크해주세요.',
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _isAvailable,
                onChanged: (value) =>
                    setState(() => _isAvailable = value ?? false),
                title: const Text('가능시 체크'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            _ProfileFormRow(
              label: '상주가능여부',
              helper: '* 이력서 첨부 시 개별적으로 적합한 프로젝트를 추천해 드립니다.',
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _isResidentAvailable,
                onChanged: (value) =>
                    setState(() => _isResidentAvailable = value ?? false),
                title: const Text('가능시 체크'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            _BusinessCareerFields(
              businessType: _businessType,
              businessYearController: _businessYearController,
              onBusinessTypeChanged: (value) {
                if (value != null) {
                  setState(() => _businessType = value);
                }
              },
            ),
            _ProfileFormRow(
              label: '검색태그',
              helper:
                  '* 대표 기술 및 검색 태그는 최대 5개까지 등록할 수 있습니다. 등록된 태그의 x 버튼으로 삭제할 수 있습니다.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in _searchTags)
                        InputChip(
                          label: Text(tag),
                          onDeleted: () => _removeSearchTag(tag),
                        ),
                      if (_searchTags.isEmpty) const Text('등록된 검색태그가 없습니다.'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 560;
                      final input = TextField(
                        controller: _tagInputController,
                        decoration: const InputDecoration(
                          hintText: '예: Spring, JPA, MariaDB',
                        ),
                        onSubmitted: (_) => _addSearchTag(),
                      );
                      final button = OutlinedButton.icon(
                        onPressed: _addSearchTag,
                        icon: const Icon(Icons.add),
                        label: const Text('태그 추가'),
                      );

                      if (compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [input, const SizedBox(height: 8), button],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: input),
                          const SizedBox(width: 8),
                          button,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text('${_searchTags.length}/5개 등록됨'),
                ],
              ),
            ),
            _ProfileFormRow(
              label: '소개글',
              requiredMark: true,
              helper: '* 고객이 키워드 검색을 통해 개별 견적 요청을 드릴 수 있습니다.',
              child: TextFormField(
                controller: _introductionController,
                minLines: 6,
                maxLines: 10,
                decoration: const InputDecoration(hintText: '회사소개를 입력해주세요.'),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: FilledButton(onPressed: _save, child: const Text('저장하기')),
            ),
          ],
        ),
      ),
    );
  }

  void _addSearchTag() {
    final input = _tagInputController.text.trim();
    if (input.isEmpty) {
      return;
    }

    final candidates = input
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();

    for (final tag in candidates) {
      if (_searchTags.contains(tag)) {
        continue;
      }
      if (_searchTags.length >= 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('검색태그는 최대 5개까지만 등록할 수 있습니다.')),
        );
        break;
      }
      _searchTags.add(tag);
    }

    _tagInputController.clear();
    setState(() {});
  }

  void _removeSearchTag(String tag) {
    setState(() => _searchTags.remove(tag));
  }

  Future<void> _uploadImage() async {
    final image = await pickProfileImage();
    if (!mounted || image == null) {
      return;
    }

    final success = await AppScope.read(
      context,
    ).uploadDeveloperProfileImage(bytes: image.bytes, filename: image.filename);

    if (mounted && success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('프로필 이미지가 업데이트되었습니다.')));
    }
  }

  Future<void> _save() async {
    final current = AppScope.readState(context).developerProfile;
    final tags = [..._searchTags];

    final success = await AppScope.read(context).updateDeveloperProfile(
      current.copyWith(
        isAvailable: _isAvailable,
        isResidentAvailable: _isResidentAvailable,
        businessType: _businessType,
        businessYear: int.tryParse(_businessYearController.text.trim()) ?? 0,
        introduction: _introductionController.text.trim(),
        supportFields: _supportFields,
        searchTags: tags,
      ),
    );

    if (mounted && success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('프로필이 저장되었습니다.')));
    }
  }
}

class _ClientProjectRow extends StatelessWidget {
  const _ClientProjectRow({
    required this.project,
    required this.applicationCount,
    required this.expanded,
    required this.onPressed,
  });

  final Project project;
  final int applicationCount;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 820;
        final title = Text(
          project.title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        );
        final metrics = Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _InfoPill(label: '예상 금액', value: project.formattedBudget),
            _InfoPill(label: '계약 형태', value: project.employmentType.label),
            _InfoPill(label: '지원자 수', value: '$applicationCount명'),
            _InfoPill(
              label: '모집 마감일',
              value: DateFormat("yyyy.MM.dd").format(project.recruitDeadline),
            ),
            _InfoPill(label: 'D-Day', value: project.dDayLabel),
          ],
        );
        final button = TextButton.icon(
          onPressed: onPressed,
          icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          label: const Text('상세보기'),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 12),
              metrics,
              const SizedBox(height: 8),
              button,
            ],
          );
        }

        return Row(
          children: [
            Expanded(flex: 1, child: title),
            Expanded(flex: 3, child: metrics),
            button,
          ],
        );
      },
    );
  }
}

class _DeveloperProjectRow extends StatelessWidget {
  const _DeveloperProjectRow({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 840;
            final title = Row(
              children: [
                const Icon(Icons.favorite_border, color: Color(0xFFB7BBC1)),
                const SizedBox(width: 12),
                const StatusBadge(
                  label: '지원',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    project.title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            );
            final metrics = Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _IconMetric(
                  icon: Icons.monetization_on_outlined,
                  label: project.formattedBudget,
                ),
                _IconMetric(
                  icon: Icons.groups_outlined,
                  label: '${project.applicantCount}명 지원',
                ),
                _IconMetric(
                  icon: Icons.calendar_month_outlined,
                  label: '${project.expectedDays}일',
                ),
              ],
            );
            final button = OutlinedButton.icon(
              onPressed: () => context.go('/projects/${project.id}'),
              icon: const Icon(Icons.keyboard_arrow_down),
              label: const Text('상세열기'),
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  const SizedBox(height: 12),
                  metrics,
                  const SizedBox(height: 12),
                  button,
                ],
              );
            }

            return Row(
              children: [
                Expanded(flex: 5, child: title),
                Expanded(flex: 4, child: metrics),
                button,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ApplicantRow extends StatelessWidget {
  const _ApplicantRow({
    required this.index,
    required this.projectId,
    required this.application,
  });

  final int index;
  final int projectId;
  final ProjectApplication application;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _InfoPill(label: '순번', value: '$index'),
                _InfoPill(label: '지원자', value: application.developerName),
                _InfoPill(
                  label: '예상 금액',
                  value: application.proposedAmountLabel,
                ),
                _InfoPill(label: '지원 계약 형태', value: application.contractLabel),
                TextButton.icon(
                  onPressed: () => context.go(
                    '/projects/$projectId/applications/${application.id}',
                  ),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('상세보기'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileFormRow extends StatelessWidget {
  const _ProfileFormRow({
    required this.label,
    required this.child,
    this.requiredMark = false,
    this.helper,
  });

  final String label;
  final Widget child;
  final bool requiredMark;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 720;
          final labelWidget = Row(
            children: [
              Container(width: 3, height: 16, color: AppColors.primary),
              const SizedBox(width: 14),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              if (requiredMark)
                const Text(
                  ' *',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          );
          final field = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              child,
              if (helper != null) ...[
                const SizedBox(height: 10),
                Text(
                  helper!,
                  style: const TextStyle(
                    color: AppColors.helpBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [labelWidget, const SizedBox(height: 12), field],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 280, child: labelWidget),
              Expanded(child: field),
            ],
          );
        },
      ),
    );
  }
}

class _BusinessCareerFields extends StatelessWidget {
  const _BusinessCareerFields({
    required this.businessType,
    required this.businessYearController,
    required this.onBusinessTypeChanged,
  });

  final BusinessType businessType;
  final TextEditingController businessYearController;
  final ValueChanged<BusinessType?> onBusinessTypeChanged;

  @override
  Widget build(BuildContext context) {
    final businessTypeField = _InlineProfileField(
      label: '형태',
      requiredMark: true,
      child: DropdownButtonFormField<BusinessType>(
        initialValue: businessType,
        decoration: const InputDecoration(),
        items: BusinessType.values
            .map(
              (type) => DropdownMenuItem<BusinessType>(
                value: type,
                child: Text(type.label),
              ),
            )
            .toList(),
        onChanged: onBusinessTypeChanged,
      ),
    );
    final careerField = _InlineProfileField(
      label: '경력 연수',
      child: TextFormField(
        controller: businessYearController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(suffixText: '년'),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 720) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                businessTypeField,
                const SizedBox(height: 18),
                careerField,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: businessTypeField),
              const SizedBox(width: 24),
              Expanded(child: careerField),
            ],
          );
        },
      ),
    );
  }
}

class _InlineProfileField extends StatelessWidget {
  const _InlineProfileField({
    required this.label,
    required this.child,
    this.requiredMark = false,
  });

  final String label;
  final Widget child;
  final bool requiredMark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 3, height: 16, color: AppColors.primary),
            const SizedBox(width: 14),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            if (requiredMark)
              const Text(
                ' *',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _RoundedFilter extends StatelessWidget {
  const _RoundedFilter({required this.label, this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: active ? AppColors.ink : AppColors.line),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppColors.ink : const Color(0xFFB8BEC8),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [
              TextSpan(
                text: '$label  ',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: value,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconMetric extends StatelessWidget {
  const _IconMetric({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Center(child: Text(label)),
      ),
    );
  }
}
