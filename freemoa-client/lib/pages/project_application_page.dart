import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../core/validation/contact_validator.dart';
import '../models/domain_models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/page_frame.dart';
import '../widgets/project_summary.dart';

class ProjectApplicationPage extends StatefulWidget {
  const ProjectApplicationPage({
    required this.projectId,
    this.applicationId,
    this.readOnly = false,
    super.key,
  });

  final int? projectId;
  final int? applicationId;
  final bool readOnly;

  @override
  State<ProjectApplicationPage> createState() => _ProjectApplicationPageState();
}

class _ProjectApplicationPageState extends State<ProjectApplicationPage> {
  final _formKey = GlobalKey<FormState>();
  final _onsiteDaysController = TextEditingController();
  final _onsiteAmountController = TextEditingController();
  final _headcountController = TextEditingController(text: '1');
  final _wageController = TextEditingController();
  final _messageController = TextEditingController();
  SkillType _skillType = SkillType.developer;
  CareerLevel _careerLevel = CareerLevel.junior;
  String? _initializedSourceKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final projectId = widget.projectId;
      if (!mounted) {
        return;
      }

      final controller = AppScope.read(context);
      final state = AppScope.readState(context);
      if (projectId != null) {
        await controller.loadProject(projectId);
        if (!mounted) {
          return;
        }
      }
      if (state.isDeveloper) {
        await controller.loadDeveloperApplications();
        if (!mounted) {
          return;
        }
        final applicationId =
            widget.applicationId ??
            (projectId == null
                ? null
                : AppScope.readState(context).myApplicationFor(projectId)?.id);
        if (applicationId != null && applicationId != 0) {
          await controller.loadDeveloperApplication(applicationId);
        }
      } else {
        final applicationId = widget.applicationId;
        if (applicationId != null) {
          await controller.loadClientApplication(applicationId);
        }
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppScope.readState(context);
    final project = state.projectById(widget.projectId);
    if (project != null) {
      _initializeForm(project, _selectedApplication(state, project.id));
    }
  }

  @override
  void dispose() {
    _onsiteDaysController.dispose();
    _onsiteAmountController.dispose();
    _headcountController.dispose();
    _wageController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);
    final project = state.projectById(widget.projectId);
    final application = project == null
        ? null
        : _selectedApplication(state, project.id);
    final readOnly = widget.readOnly || application != null;

    if (project == null) {
      return PageFrame(
        title: widget.readOnly ? '지원서 상세' : '프로젝트 지원서 작성',
        child: Center(
          child: Text(
            state.isLoading ? '프로젝트를 불러오는 중입니다.' : '프로젝트를 찾을 수 없습니다.',
          ),
        ),
      );
    }

    _initializeForm(project, application);

    return PageFrame(
      title: readOnly ? '지원서 상세' : '프로젝트 지원서 작성',
      child: ColoredBox(
        color: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: CenteredContent(
            maxWidth: 920,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProjectSummaryRows(project: project),
                  const SizedBox(height: 36),
                  if (project.employmentType == EmploymentType.onsite)
                    _OnsiteFields(
                      daysController: _onsiteDaysController,
                      amountController: _onsiteAmountController,
                      readOnly: readOnly,
                    )
                  else
                    _OutsourcingFields(
                      skillType: _skillType,
                      careerLevel: _careerLevel,
                      headcountController: _headcountController,
                      wageController: _wageController,
                      readOnly: readOnly,
                      onSkillChanged: (value) {
                        if (value != null) {
                          setState(() => _skillType = value);
                        }
                      },
                      onCareerChanged: (value) {
                        if (value != null) {
                          setState(() => _careerLevel = value);
                        }
                      },
                    ),
                  const SizedBox(height: 34),
                  Row(
                    children: [
                      Text(
                        '지원 내용',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const Spacer(),
                      if (!readOnly)
                        TextButton(
                          onPressed: _loadSavedContent,
                          child: const Text('저장된 지원내용 불러오기'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '본 프로젝트와 관련 없는 단순 포트폴리오 나열 또는 업체 소개내용의 지원서는 선정률이 떨어집니다.',
                    style: TextStyle(color: AppColors.ink),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _messageController,
                    readOnly: readOnly,
                    minLines: 10,
                    maxLines: 14,
                    decoration: const InputDecoration(
                      hintText:
                          '<프로젝트 진행 제안>\n\n각 파트별 대략적인 작업 순서와 일정 작업 방법 기재\n\n<유사 프로젝트 진행 경험>\n\n관련 포트폴리오를 통한 프로젝트에 대한 서술 또는 기술 구현 경험 기재',
                      alignLabelWithHint: true,
                    ),
                    validator: ContactValidator.applicationMessage,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '* 이메일, 전화번호 등 직접 연락처를 공유하여 직거래를 유도할 경우 서비스 이용에 제재를 받을 수 있습니다.',
                    style: TextStyle(
                      color: Color(0xFFE11D48),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => context.go(
                          state.isClient
                              ? '/mypage'
                              : '/projects/${project.id}',
                        ),
                        child: const Text('돌아가기'),
                      ),
                      if (!readOnly)
                        FilledButton(
                          onPressed: state.isLoading
                              ? null
                              : () => _submit(project),
                          child: const Text('프로젝트 지원 완료하기'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _loadSavedContent() {
    final state = AppScope.readState(context);
    final project = state.projectById(widget.projectId);
    if (project == null) {
      return;
    }
    final application = state.myApplicationFor(project.id);
    if (application != null) {
      setState(() => _messageController.text = application.applicationContent);
    }
  }

  ProjectApplication? _selectedApplication(AppState state, int projectId) {
    final applicationId = widget.applicationId;
    if (applicationId != null) {
      for (final application in state.applications) {
        if (application.id == applicationId) {
          return application;
        }
      }
      return null;
    }
    return state.myApplicationFor(projectId);
  }

  void _initializeForm(Project project, ProjectApplication? application) {
    final sourceKey = _formSourceKey(project, application);
    if (_initializedSourceKey == sourceKey) {
      return;
    }

    if (application != null) {
      _messageController.text = application.applicationContent;
      switch (application.detail) {
        case OnsiteApplicationDetail(
          :final workDurationDays,
          :final proposedAmount,
        ):
          _onsiteDaysController.text = '$workDurationDays';
          _onsiteAmountController.text = '$proposedAmount';
        case OutsourcingApplicationDetail(
          :final skillType,
          :final careerLevel,
          :final headcount,
          :final wagePerPerson,
        ):
          _skillType = skillType;
          _careerLevel = careerLevel;
          _headcountController.text = '$headcount';
          _wageController.text = '$wagePerPerson';
      }
    } else {
      _onsiteDaysController.text = '${project.expectedDays}';
      _onsiteAmountController.text = '${project.budget}';
      _wageController.text = '${project.budget}';
    }
    _initializedSourceKey = sourceKey;
  }

  String _formSourceKey(Project project, ProjectApplication? application) {
    if (application == null) {
      return 'project:${project.id}:${project.expectedDays}:${project.budget}';
    }
    final detail = switch (application.detail) {
      OnsiteApplicationDetail(:final workDurationDays, :final proposedAmount) =>
        'onsite:$workDurationDays:$proposedAmount',
      OutsourcingApplicationDetail(
        :final skillType,
        :final careerLevel,
        :final headcount,
        :final wagePerPerson,
      ) =>
        'outsourcing:${skillType.code}:${careerLevel.code}:$headcount:$wagePerPerson',
    };
    return [
      'application',
      application.id,
      application.projectId,
      application.updatedAt.toIso8601String(),
      application.applicationContent,
      detail,
    ].join(':');
  }

  Future<void> _submit(Project project) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final detail = switch (project.employmentType) {
      EmploymentType.onsite => OnsiteApplicationDetail(
        workDurationDays: int.parse(
          _onsiteDaysController.text.trim().replaceAll(',', ''),
        ),
        proposedAmount: int.parse(
          _onsiteAmountController.text.trim().replaceAll(',', ''),
        ),
      ),
      EmploymentType.outsourcing => OutsourcingApplicationDetail(
        skillType: _skillType,
        careerLevel: _careerLevel,
        headcount: int.parse(
          _headcountController.text.trim().replaceAll(',', ''),
        ),
        wagePerPerson: int.parse(
          _wageController.text.trim().replaceAll(',', ''),
        ),
      ),
    };

    final success = await AppScope.read(context).createApplication(
      projectId: project.id,
      applicationContent: _messageController.text.trim(),
      detail: detail,
    );

    if (mounted && success) {
      context.go('/mypage');
    }
  }
}

class _OnsiteFields extends StatelessWidget {
  const _OnsiteFields({
    required this.daysController,
    required this.amountController,
    required this.readOnly,
  });

  final TextEditingController daysController;
  final TextEditingController amountController;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '작업기간',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text('실제 진행 가능한 합리적인 기간을 제안해주세요.'),
        const SizedBox(height: 12),
        SizedBox(
          width: 360,
          child: TextFormField(
            controller: daysController,
            readOnly: readOnly,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(suffixText: '일'),
            validator: _numberRequired,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          '지원 금액',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text('작업 기간과 투입인원을 토대로 진행 가능한 금액을 제안해주세요.'),
        const SizedBox(height: 12),
        SizedBox(
          width: 360,
          child: TextFormField(
            controller: amountController,
            readOnly: readOnly,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(suffixText: '만원'),
            validator: _numberRequired,
          ),
        ),
      ],
    );
  }
}

class _OutsourcingFields extends StatelessWidget {
  const _OutsourcingFields({
    required this.skillType,
    required this.careerLevel,
    required this.headcountController,
    required this.wageController,
    required this.readOnly,
    required this.onSkillChanged,
    required this.onCareerChanged,
  });

  final SkillType skillType;
  final CareerLevel careerLevel;
  final TextEditingController headcountController;
  final TextEditingController wageController;
  final bool readOnly;
  final ValueChanged<SkillType?> onSkillChanged;
  final ValueChanged<CareerLevel?> onCareerChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '지원 금액',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text('작업 기간과 투입인원을 토대로 진행 가능한 금액을 제안해주세요.'),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            final skillField = DropdownButtonFormField<SkillType>(
              key: ValueKey('skill-${skillType.code}'),
              initialValue: skillType,
              decoration: const InputDecoration(labelText: '기술구분'),
              items: SkillType.values
                  .map(
                    (type) => DropdownMenuItem<SkillType>(
                      value: type,
                      child: Text(type.label),
                    ),
                  )
                  .toList(),
              onChanged: readOnly ? null : onSkillChanged,
            );
            final careerField = DropdownButtonFormField<CareerLevel>(
              key: ValueKey('career-${careerLevel.code}'),
              initialValue: careerLevel,
              decoration: const InputDecoration(labelText: '연차구분'),
              items: CareerLevel.values
                  .map(
                    (level) => DropdownMenuItem<CareerLevel>(
                      value: level,
                      child: Text(level.label),
                    ),
                  )
                  .toList(),
              onChanged: readOnly ? null : onCareerChanged,
            );
            final headcountField = TextFormField(
              controller: headcountController,
              readOnly: readOnly,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '인원 수',
                suffixText: '명',
              ),
              validator: _numberRequired,
            );
            final wageField = TextFormField(
              controller: wageController,
              readOnly: readOnly,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '임금',
                suffixText: '만원',
              ),
              validator: _numberRequired,
            );

            if (compact) {
              return Column(
                children: [
                  skillField,
                  const SizedBox(height: 10),
                  careerField,
                  const SizedBox(height: 10),
                  headcountField,
                  const SizedBox(height: 10),
                  wageField,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: skillField),
                const SizedBox(width: 10),
                Expanded(child: careerField),
                const SizedBox(width: 10),
                Expanded(child: headcountField),
                const SizedBox(width: 10),
                Expanded(child: wageField),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        const Text(
          '* 1인당 임금 기준으로 입력됩니다.',
          style: TextStyle(color: Color(0xFFE11D48)),
        ),
      ],
    );
  }
}

String? _numberRequired(String? value) {
  if (value == null || value.trim().isEmpty) {
    return '필수 입력 항목입니다.';
  }
  final number = int.tryParse(value.trim().replaceAll(',', ''));
  if (number == null || number <= 0) {
    return '0보다 큰 숫자를 입력해주세요.';
  }
  return null;
}
