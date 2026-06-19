import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/domain_models.dart';
import '../state/app_scope.dart';
import '../widgets/page_frame.dart';

class ProjectRequestPage extends StatefulWidget {
  const ProjectRequestPage({super.key});

  @override
  State<ProjectRequestPage> createState() => _ProjectRequestPageState();
}

class _ProjectRequestPageState extends State<ProjectRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _budgetController = TextEditingController();
  final _expectedDaysController = TextEditingController(text: '60');
  final _techStackController = TextEditingController();
  final _progressCategoryController = TextEditingController(text: '신규제작');
  final _kickoffScheduleController = TextEditingController(text: '미팅 후');
  final _planningStatusController = TextEditingController();
  final _meetingRegionController = TextEditingController();
  final _descriptionController = TextEditingController();
  EmploymentType _employmentType = EmploymentType.outsourcing;
  DateTime _deadline = DateTime.now().add(const Duration(days: 14));
  final Set<SupportField> _fields = {SupportField.development};
  bool _showFieldError = false;

  @override
  void dispose() {
    _titleController.dispose();
    _budgetController.dispose();
    _expectedDaysController.dispose();
    _techStackController.dispose();
    _progressCategoryController.dispose();
    _kickoffScheduleController.dispose();
    _planningStatusController.dispose();
    _meetingRegionController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.watch(context);

    return PageFrame(
      title: '프로젝트 의뢰서 작성',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: CenteredContent(
          maxWidth: 860,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '프로젝트 의뢰서',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: '프로젝트명',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 680;
                        final deadlineField = _DeadlineField(
                          deadline: _deadline,
                          onPressed: _pickDeadline,
                        );
                        final employmentField =
                            DropdownButtonFormField<EmploymentType>(
                              initialValue: _employmentType,
                              decoration: const InputDecoration(
                                labelText: '고용 형태',
                              ),
                              items: EmploymentType.values
                                  .map(
                                    (type) => DropdownMenuItem<EmploymentType>(
                                      value: type,
                                      child: Text(type.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _employmentType = value);
                                }
                              },
                            );

                        if (!wide) {
                          return Column(
                            children: [
                              deadlineField,
                              const SizedBox(height: 12),
                              employmentField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: deadlineField),
                            const SizedBox(width: 12),
                            Expanded(child: employmentField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '예상 금액(만원)',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: _numberRequired,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _expectedDaysController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '예상기간(일)',
                        prefixIcon: Icon(Icons.timelapse_outlined),
                      ),
                      validator: _numberRequired,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _techStackController,
                      decoration: const InputDecoration(
                        labelText: '관련기술',
                        hintText: '예: Flutter, API, 관리자웹',
                        prefixIcon: Icon(Icons.local_offer_outlined),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      '프로젝트 분야',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: SupportField.values.map((field) {
                        return FilterChip(
                          selected: _fields.contains(field),
                          label: Text(field.label),
                          avatar: Icon(
                            _fields.contains(field) ? Icons.check : Icons.add,
                          ),
                          onSelected: (_) {
                            setState(() {
                              if (_fields.contains(field)) {
                                _fields.remove(field);
                              } else {
                                _fields.add(field);
                              }
                              _showFieldError = _fields.isEmpty;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    if (_showFieldError)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          '프로젝트 분야를 하나 이상 선택해주세요.',
                          style: TextStyle(color: Color(0xFFB91C1C)),
                        ),
                      ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 680;
                        final progressField = TextFormField(
                          controller: _progressCategoryController,
                          decoration: const InputDecoration(
                            labelText: '진행 분류',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                        );
                        final kickoffField = TextFormField(
                          controller: _kickoffScheduleController,
                          decoration: const InputDecoration(
                            labelText: '예상 킥오프 일정',
                            prefixIcon: Icon(Icons.flag_outlined),
                          ),
                        );

                        if (!wide) {
                          return Column(
                            children: [
                              progressField,
                              const SizedBox(height: 12),
                              kickoffField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: progressField),
                            const SizedBox(width: 12),
                            Expanded(child: kickoffField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _planningStatusController,
                      decoration: const InputDecoration(
                        labelText: '기획 상태',
                        prefixIcon: Icon(Icons.fact_check_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _meetingRegionController,
                      decoration: const InputDecoration(
                        labelText: '미팅 지역',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 5,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        labelText: '업무 설명',
                        alignLabelWithHint: true,
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: state.isLoading ? null : _submit,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('의뢰서 등록'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _deadline = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _showFieldError = _fields.isEmpty);
    if (!_formKey.currentState!.validate() || _fields.isEmpty) {
      return;
    }

    final success = await AppScope.read(context).createProject(
      title: _titleController.text.trim(),
      recruitDeadline: _deadline,
      employmentType: _employmentType,
      budget: int.parse(_budgetController.text.trim().replaceAll(',', '')),
      requiredTechStackTags: _parseTags(_techStackController.text),
      progressCategory: _fallback(_progressCategoryController.text, '신규제작'),
      kickoffScheduleText: _fallback(_kickoffScheduleController.text, '미팅 후'),
      planningStatus: _planningStatusController.text.trim().isEmpty
          ? '기획 상태 미입력'
          : _planningStatusController.text.trim(),
      meetingRegionText: _meetingRegionController.text.trim().isEmpty
          ? '온라인 미팅'
          : _meetingRegionController.text.trim(),
      workDescription: _descriptionController.text.trim(),
      fields: _fields.toList(),
      expectedDays: int.parse(
        _expectedDaysController.text.trim().replaceAll(',', ''),
      ),
    );

    if (mounted && success) {
      context.go('/projects');
    }
  }
}

class _DeadlineField extends StatelessWidget {
  const _DeadlineField({required this.deadline, required this.onPressed});

  final DateTime deadline;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.calendar_month_outlined),
      label: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '모집 마감일  ${deadline.year}.${deadline.month}.${deadline.day}',
        ),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        alignment: Alignment.centerLeft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

String? _required(String? value) {
  if (value == null || value.trim().isEmpty) {
    return '필수 입력 항목입니다.';
  }
  return null;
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

List<String> _parseTags(String value) {
  final tags = value
      .split(',')
      .map((tag) => tag.trim())
      .where((tag) => tag.isNotEmpty)
      .toList();
  if (tags.isEmpty) {
    return const ['기술 협의'];
  }
  return tags;
}

String _fallback(String value, String fallback) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? fallback : trimmed;
}
