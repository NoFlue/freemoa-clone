import 'package:dio/dio.dart';

import '../models/domain_models.dart';

const _workDurationKeys = [
  'workDurationDays',
  'work_duration_days',
  'durationDays',
  'duration_days',
  'workPeriod',
  'work_period',
];

const _headcountKeys = [
  'headcount',
  'headCount',
  'head_count',
  'personCount',
  'person_count',
  'peopleCount',
  'people_count',
];

const _applicationAmountKeys = [
  'proposedAmount',
  'proposed_amount',
  'applicationAmount',
  'application_amount',
  'expectedAmount',
  'expected_amount',
  'estimatedAmount',
  'estimated_amount',
  'estimateAmount',
  'estimate_amount',
  'bidAmount',
  'bid_amount',
  'totalAmount',
  'total_amount',
  'totalWage',
  'total_wage',
  'price',
  'amount',
];

const _wagePerPersonKeys = [
  'wagePerPerson',
  'wage_per_person',
  'unitWage',
  'unit_wage',
  'unitPrice',
  'unit_price',
  'perPersonAmount',
  'per_person_amount',
  'amountPerPerson',
  'amount_per_person',
  'wage',
];

Map<String, dynamic> asMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, value) => MapEntry('$key', value));
  }
  return const {};
}

List<Map<String, dynamic>> asMapList(Object? value) {
  final rawList = switch (value) {
    List() => value,
    Map() => _listFromMap(value) ?? const [],
    _ => const [],
  };

  return rawList.map(asMap).where((item) => item.isNotEmpty).toList();
}

class ProjectPageInfo {
  const ProjectPageInfo({
    required this.page,
    required this.size,
    required this.totalPages,
  });

  final int page;
  final int size;
  final int totalPages;
}

ProjectPageInfo projectPageInfoFromJson(
  Object? value, {
  required int fallbackPage,
  required int fallbackSize,
}) {
  final json = _pageInfoMap(value);
  final totalPages =
      _int(json, ['totalPages', 'total_pages', 'totalPage']) ?? 1;
  final page = _int(json, ['number', 'page', 'currentPage', 'pageNumber']);
  final size = _int(json, ['size', 'pageSize']);

  return ProjectPageInfo(
    page: page ?? fallbackPage,
    size: size ?? fallbackSize,
    totalPages: totalPages < 1 ? 1 : totalPages,
  );
}

List? _listFromMap(Map<dynamic, dynamic> json) {
  for (final key in const [
    'content',
    'data',
    'items',
    'projects',
    'applications',
  ]) {
    final value = json[key];
    if (value is List) {
      return value;
    }
    if (value is Map) {
      final nested = _listFromMap(value);
      if (nested != null) {
        return nested;
      }
    }
  }
  return null;
}

Map<String, dynamic> _pageInfoMap(Object? value) {
  final root = asMap(value);
  if (_hasPageInfo(root)) {
    return root;
  }

  for (final key in const ['data', 'result', 'page']) {
    final nested = asMap(root[key]);
    if (_hasPageInfo(nested)) {
      return nested;
    }
  }
  return root;
}

bool _hasPageInfo(Map<String, dynamic> json) {
  return _int(json, ['totalPages', 'total_pages', 'totalPage']) != null ||
      _int(json, ['size', 'pageSize']) != null ||
      _int(json, ['number', 'page', 'currentPage', 'pageNumber']) != null;
}

UserAccount userFromJson(Map<String, dynamic> json) {
  final roleCode = _string(json, ['roleCode', 'role_code', 'role']) ?? 'CLIENT';
  final role = roleCode.toUpperCase() == 'DEVELOPER'
      ? UserRole.developer
      : UserRole.client;

  return UserAccount(
    id: _int(json, ['id', 'userId', 'user_id']) ?? 0,
    email: _string(json, ['email']) ?? '',
    name: _string(json, ['name', 'roleName']) ?? role.label,
    role: role,
    regionName:
        _string(json, ['regionName', 'region', 'meetingRegionText']) ?? '',
  );
}

DeveloperProfile developerProfileFromJson(
  Map<String, dynamic> json, {
  required int userId,
  String fallbackRegionName = '',
}) {
  return DeveloperProfile(
    userId: _int(json, ['userId', 'user_id', 'id']) ?? userId,
    profileImageUrl:
        _string(json, ['profileImageUrl', 'profile_image_url']) ?? '',
    regionName:
        _string(json, ['regionName', 'region', 'regionText']) ??
        fallbackRegionName,
    isAvailable: _bool(json, ['isAvailable', 'available']) ?? false,
    isResidentAvailable:
        _bool(json, ['isResidentAvailable', 'residentAvailable']) ?? false,
    businessType: businessTypeFromCode(
      _string(json, ['businessType', 'business_type']),
    ),
    businessYear: _int(json, ['businessYear', 'business_year']) ?? 0,
    introduction: _string(json, ['introduction']) ?? '',
    supportFields: supportFieldsFromJson(
      json['supportFields'] ?? json['developerSupportFields'] ?? json['fields'],
    ).toSet(),
    searchTags: stringList(json['searchTags'] ?? json['tags']),
  );
}

Project projectFromJson(Map<String, dynamic> json, {int fallbackClientId = 0}) {
  final source = _projectSource(json);
  final client = _nestedMap(source, const ['client', 'clientUser', 'user']);
  final createdAt = _dateTime(source, ['createdAt', 'created_at']);
  final updatedAt = _dateTime(source, ['updatedAt', 'updated_at']);
  final fields = supportFieldsFromJson(
    source['projectFields'] ?? source['fields'] ?? source['fieldNames'],
  );
  final skills = stringList(
    source['skills'] ??
        source['requiredTechStackTags'] ??
        source['required_tech_stack_tags'] ??
        source['techStackTags'] ??
        source['tech_stack_tags'],
  );
  final projectId =
      _int(source, ['projectId', 'project_id']) ??
      (_looksLikeProject(source) ? _int(source, ['id']) : null);

  return Project(
    id: projectId ?? 0,
    clientId:
        _int(source, ['clientId', 'client_id']) ??
        _int(client, ['id', 'userId', 'user_id', 'clientId', 'client_id']) ??
        fallbackClientId,
    clientMaskedName:
        _string(source, ['clientMaskedName', 'clientName', 'client_name']) ??
        _string(client, ['maskedName', 'name', 'clientName']) ??
        'client***',
    clientRegionName:
        _string(source, ['clientRegionName', 'clientRegion', 'regionName']) ??
        _string(client, ['regionName', 'region']) ??
        '',
    title:
        _string(source, ['title', 'projectTitle', 'project_title']) ?? '제목 없음',
    recruitDeadline:
        _date(source, [
          'recruitDeadline',
          'recruit_deadline',
          'deadline',
          'recruitDeadlineDate',
          'recruit_deadline_date',
        ]) ??
        DateTime.now(),
    employmentType: employmentTypeFromCode(
      _string(source, ['employmentType', 'employment_type']),
    ),
    budget: wonToManwon(_int(source, ['budget']) ?? 0),
    requiredTechStackTags: skills.isEmpty ? const ['기술 협의'] : skills,
    progressCategory:
        _string(source, ['progressCategory', 'progress_category']) ?? '신규제작',
    kickoffScheduleText:
        _string(source, ['kickoffScheduleText', 'kickoffSchedule']) ?? '미팅 후',
    planningStatus:
        _string(source, ['planningStatus', 'planning_status']) ?? '기획 상태 미입력',
    meetingRegionText:
        _string(source, ['meetingRegionText', 'meeting_region_text']) ?? '온라인',
    workDescription:
        _string(source, [
          'workDescription',
          'work_description',
          'description',
        ]) ??
        '',
    fields: fields.isEmpty ? const [SupportField.development] : fields,
    applicantCount:
        _int(source, ['applicantCount', 'applicationCount', 'applicants']) ?? 0,
    expectedDays: _int(source, ['expectedDays', 'expected_days']) ?? 0,
    createdAt: createdAt ?? DateTime.now(),
    updatedAt: updatedAt ?? createdAt ?? DateTime.now(),
  );
}

ProjectApplication applicationFromJson(
  Map<String, dynamic> json, {
  int fallbackDeveloperId = 0,
  int fallbackProjectId = 0,
  EmploymentType? fallbackEmploymentType,
}) {
  final source = _applicationSource(json);
  final project = _projectSource(json);
  final developer = _developerSource(source, json);
  final developerUser = _nestedMap(developer, const ['user', 'account']);
  final projectId =
      _int(source, ['projectId', 'project_id']) ??
      _int(project, ['projectId', 'project_id', 'id']) ??
      fallbackProjectId;
  final employmentType =
      _employmentTypeFromJson(project) ??
      _employmentTypeFromJson(source) ??
      fallbackEmploymentType;

  return ProjectApplication(
    id: _int(source, ['id', 'applicationId', 'application_id']) ?? 0,
    projectId: projectId,
    developerId:
        _int(source, ['developerId', 'developer_id']) ??
        _int(developer, [
          'id',
          'userId',
          'user_id',
          'developerId',
          'developer_id',
        ]) ??
        _int(developerUser, ['id', 'userId', 'user_id']) ??
        fallbackDeveloperId,
    developerName:
        _string(source, ['developerName', 'developer_name']) ??
        _string(developer, ['name', 'developerName', 'developer_name']) ??
        _string(developerUser, ['name']) ??
        _string(source, ['applicantName', 'applicant_name', 'name']) ??
        '지원자',
    applicationContent:
        _string(source, [
          'applicationContent',
          'application_content',
          'message',
          'content',
        ]) ??
        '',
    detail: applicationDetailFromJson(
      source,
      fallbackEmploymentType: employmentType,
    ),
    appliedAt: _dateTime(source, ['appliedAt', 'applied_at']) ?? DateTime.now(),
    updatedAt: _dateTime(source, ['updatedAt', 'updated_at']) ?? DateTime.now(),
  );
}

ApplicationDetail applicationDetailFromJson(
  Map<String, dynamic> json, {
  EmploymentType? fallbackEmploymentType,
}) {
  final onsite = _applicationDetailSource(json, const [
    'onsiteApplicationDetail',
    'onsite_application_detail',
    'onsiteApplicationDetails',
    'onsite_application_details',
    'onsiteDetail',
    'onsite_detail',
  ]);
  final outsourcing = _applicationDetailSource(json, const [
    'outsourcingApplicationDetail',
    'outsourcing_application_detail',
    'outsourcingApplicationDetails',
    'outsourcing_application_details',
    'outsourcingDetail',
    'outsourcing_detail',
  ]);
  final commonDetail = _nestedMap(json, const ['detail', 'applicationDetail']);

  final onsiteSource = onsite.isNotEmpty ? onsite : commonDetail;
  final outsourcingSource = outsourcing.isNotEmpty ? outsourcing : commonDetail;
  final hasOnsiteFields =
      onsite.isNotEmpty ||
      _hasAny(onsiteSource, _workDurationKeys) ||
      _hasAny(json, _workDurationKeys) ||
      (fallbackEmploymentType == EmploymentType.onsite &&
          (_hasAny(onsiteSource, _applicationAmountKeys) ||
              _hasAny(json, _applicationAmountKeys)));
  final hasOutsourcingFields =
      outsourcing.isNotEmpty ||
      _hasAny(outsourcingSource, const [
        'skillType',
        'skill_type',
        'careerLevel',
        'career_level',
        ..._headcountKeys,
        ..._wagePerPersonKeys,
      ]) ||
      _hasAny(json, const [
        'skillType',
        'skill_type',
        'careerLevel',
        'career_level',
        ..._headcountKeys,
        ..._wagePerPersonKeys,
      ]) ||
      (fallbackEmploymentType == EmploymentType.outsourcing &&
          (_hasAny(outsourcingSource, _applicationAmountKeys) ||
              _hasAny(json, _applicationAmountKeys)));

  if (hasOnsiteFields ||
      (fallbackEmploymentType == EmploymentType.onsite &&
          !hasOutsourcingFields)) {
    final source = hasOnsiteFields && onsiteSource.isNotEmpty
        ? onsiteSource
        : json;
    return OnsiteApplicationDetail(
      workDurationDays:
          _int(source, _workDurationKeys) ?? _int(json, _workDurationKeys) ?? 0,
      proposedAmount: wonToManwon(
        _int(source, _applicationAmountKeys) ??
            _int(json, _applicationAmountKeys) ??
            0,
      ),
    );
  }

  final source = hasOutsourcingFields && outsourcingSource.isNotEmpty
      ? outsourcingSource
      : json;
  final headcount =
      _int(source, _headcountKeys) ?? _int(json, _headcountKeys) ?? 1;
  final wagePerPerson =
      _int(source, _wagePerPersonKeys) ?? _int(json, _wagePerPersonKeys);
  final totalAmount =
      _int(source, _applicationAmountKeys) ??
      _int(json, _applicationAmountKeys);
  final totalAmountManwon = totalAmount == null
      ? null
      : wonToManwon(totalAmount);
  final fallbackWagePerPerson = totalAmountManwon == null || headcount <= 0
      ? 0
      : totalAmountManwon ~/ headcount;

  return OutsourcingApplicationDetail(
    skillType: skillTypeFromCode(
      _string(source, ['skillType', 'skill_type']) ??
          _string(json, ['skillType', 'skill_type']),
    ),
    careerLevel: careerLevelFromCode(
      _string(source, ['careerLevel', 'career_level']) ??
          _string(json, ['careerLevel', 'career_level']),
    ),
    headcount: headcount,
    wagePerPerson: wagePerPerson == null
        ? fallbackWagePerPerson
        : wonToManwon(wagePerPerson),
    totalProposedAmount: totalAmountManwon,
  );
}

Map<String, dynamic> projectCreatePayload({
  required String title,
  required DateTime recruitDeadline,
  required EmploymentType employmentType,
  required int budgetManwon,
  required int expectedDays,
  required List<SupportField> fields,
  required String planningStatus,
  required String meetingRegionText,
  required String workDescription,
  required List<String> skills,
}) {
  return {
    'title': title,
    'recruitDeadline':
        '${recruitDeadline.year.toString().padLeft(4, '0')}-${recruitDeadline.month.toString().padLeft(2, '0')}-${recruitDeadline.day.toString().padLeft(2, '0')}',
    'employmentType': employmentType.code,
    'budget': manwonToWon(budgetManwon),
    'expectedDays': expectedDays,
    'projectFields': fields.map((field) => field.label).toList(),
    'planningStatus': planningStatus,
    'meetingRegionText': meetingRegionText,
    'workDescription': workDescription,
    'skills': skills,
  };
}

Map<String, dynamic> applicationPayload({
  required String applicationContent,
  required ApplicationDetail detail,
}) {
  final payload = <String, dynamic>{'applicationContent': applicationContent};
  switch (detail) {
    case OnsiteApplicationDetail(
      :final workDurationDays,
      :final proposedAmount,
    ):
      payload.addAll({
        'workDurationDays': workDurationDays,
        'proposedAmount': manwonToWon(proposedAmount),
      });
    case OutsourcingApplicationDetail(
      :final skillType,
      :final careerLevel,
      :final headcount,
      :final wagePerPerson,
    ):
      payload.addAll({
        'skillType': skillType.code,
        'careerLevel': careerLevel.code,
        'headcount': headcount,
        'wagePerPerson': manwonToWon(wagePerPerson),
      });
  }
  return payload;
}

Map<String, dynamic> developerProfilePayload(
  DeveloperProfile profile, {
  required String name,
}) {
  return {
    'name': name,
    'isAvailable': profile.isAvailable,
    'isResidentAvailable': profile.isResidentAvailable,
    'businessType': switch (profile.businessType) {
      BusinessType.individualFreelancer => 'INDIVIDUAL_FREELANCER',
      BusinessType.teamFreelancer => 'TEAM_FREELANCER',
      BusinessType.soleProprietor => 'SOLE_PROPRIETOR',
      BusinessType.corporation => 'CORPORATION',
    },
    'businessYear': profile.businessYear,
    'introduction': profile.introduction,
    'searchTags': profile.searchTags.take(5).toList(),
  };
}

EmploymentType employmentTypeFromCode(String? code) {
  return code?.toUpperCase() == 'ONSITE'
      ? EmploymentType.onsite
      : EmploymentType.outsourcing;
}

BusinessType businessTypeFromCode(String? code) {
  return switch (code?.toUpperCase()) {
    'TEAM_FREELANCER' => BusinessType.teamFreelancer,
    'SOLE_PROPRIETOR' => BusinessType.soleProprietor,
    'CORPORATION' => BusinessType.corporation,
    _ => BusinessType.individualFreelancer,
  };
}

SkillType skillTypeFromCode(String? code) {
  return switch (code?.toUpperCase()) {
    'DESIGNER' => SkillType.designer,
    'PLANNER' => SkillType.planner,
    'ETC' => SkillType.etc,
    _ => SkillType.developer,
  };
}

CareerLevel careerLevelFromCode(String? code) {
  return switch (code?.toUpperCase()) {
    'MID' => CareerLevel.mid,
    'SENIOR' => CareerLevel.senior,
    _ => CareerLevel.junior,
  };
}

List<SupportField> supportFieldsFromJson(Object? value) {
  return stringList(value)
      .map((field) {
        return switch (field.toUpperCase()) {
          'DEVELOPMENT' || '개발' => SupportField.development,
          'DESIGN' || '디자인' => SupportField.design,
          'PLANNING' || '기획' => SupportField.planning,
          _ => null,
        };
      })
      .whereType<SupportField>()
      .toList();
}

List<String> stringList(Object? value) {
  if (value == null) {
    return const [];
  }
  if (value is String) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }
  if (value is List) {
    return value
        .map((item) {
          if (item is Map) {
            return item['name'] ??
                item['tag'] ??
                item['skillName'] ??
                item['skill_name'] ??
                item['techStackName'] ??
                item['tech_stack_name'] ??
                item['fieldName'] ??
                item['field_name'] ??
                item['label'] ??
                item['value'] ??
                item['code'];
          }
          return item;
        })
        .map((item) => '$item'.trim())
        .where((item) => item.isNotEmpty && item != 'null')
        .toList();
  }
  return const [];
}

int manwonToWon(int value) => value * 10000;

int wonToManwon(int value) {
  if (value == 0) {
    return 0;
  }
  if (value % 10000 == 0) {
    return value ~/ 10000;
  }
  return value;
}

String apiErrorMessage(Object error) {
  if (error is DioException) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 401) {
      return '로그인이 필요합니다.';
    }
    if (statusCode == 403) {
      return '접근 권한이 없습니다.';
    }
    if (error.response == null) {
      return '백엔드 서버에 연결할 수 없습니다. 서버 상태를 확인해주세요.';
    }

    final responseMessage = _string(asMap(error.response?.data), [
      'message',
      'error',
      'detail',
    ]);
    if (responseMessage != null) {
      return responseMessage;
    }
  }

  final message = '$error';
  if (message.contains('401')) {
    return '로그인이 필요합니다.';
  }
  if (message.contains('403')) {
    return '접근 권한이 없습니다.';
  }
  if (message.contains('Connection')) {
    return '백엔드 서버에 연결할 수 없습니다. 서버 상태를 확인해주세요.';
  }
  return 'API 요청 중 오류가 발생했습니다.';
}

Map<String, dynamic> _projectSource(Map<String, dynamic> json) {
  const projectKeys = ['project', 'projectDto', 'projectResponse'];
  final nested = _nestedMap(json, projectKeys);
  if (nested.isNotEmpty) {
    final merged = {...json, ...nested};
    for (final key in projectKeys) {
      merged.remove(key);
    }
    return merged;
  }
  if (_looksLikeProject(json)) {
    return json;
  }
  final wrapped = _nestedMap(json, const ['data', 'result', 'item']);
  if (wrapped.isNotEmpty) {
    return _projectSource(wrapped);
  }
  return json;
}

Map<String, dynamic> _applicationSource(Map<String, dynamic> json) {
  final nested = _nestedMap(json, const [
    'application',
    'projectApplication',
    'project_application',
    'applicationResponse',
  ]);
  if (nested.isNotEmpty) {
    return {...json, ...nested};
  }
  if (_looksLikeApplication(json)) {
    return json;
  }
  final wrapped = _nestedMap(json, const ['data', 'result', 'item']);
  if (wrapped.isNotEmpty) {
    return _applicationSource(wrapped);
  }
  return json;
}

Map<String, dynamic> _developerSource(
  Map<String, dynamic> source,
  Map<String, dynamic> root,
) {
  for (final json in [source, root]) {
    final nested = _nestedMap(json, const [
      'developer',
      'developerProfile',
      'developer_profile',
      'applicant',
      'user',
    ]);
    if (nested.isNotEmpty) {
      return nested;
    }
  }
  return const {};
}

Map<String, dynamic> _applicationDetailSource(
  Map<String, dynamic> json,
  List<String> keys,
) {
  final nested = _nestedMap(json, keys);
  if (nested.isNotEmpty) {
    return nested;
  }
  final detail = _nestedMap(json, const ['detail', 'applicationDetail']);
  if (detail.isEmpty) {
    return const {};
  }
  return _nestedMap(detail, keys).isNotEmpty
      ? _nestedMap(detail, keys)
      : detail;
}

Map<String, dynamic> _nestedMap(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    final map = asMap(value);
    if (map.isNotEmpty) {
      return map;
    }
  }
  return const {};
}

bool _looksLikeProject(Map<String, dynamic> json) {
  return _hasAny(json, const [
    'projectId',
    'project_id',
    'projectTitle',
    'project_title',
    'title',
    'recruitDeadline',
    'recruit_deadline',
    'employmentType',
    'employment_type',
    'clientId',
    'client_id',
    'workDescription',
    'work_description',
  ]);
}

bool _looksLikeApplication(Map<String, dynamic> json) {
  return _hasAny(json, const [
    'applicationId',
    'application_id',
    'applicationContent',
    'application_content',
    'projectId',
    'project_id',
    'developerId',
    'developer_id',
    'appliedAt',
    'applied_at',
  ]);
}

bool _hasAny(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json.containsKey(key) && json[key] != null) {
      return true;
    }
  }
  return false;
}

EmploymentType? _employmentTypeFromJson(Map<String, dynamic> json) {
  final code = _string(json, ['employmentType', 'employment_type']);
  if (code == null) {
    return null;
  }
  return employmentTypeFromCode(code);
}

String? _string(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value != null && '$value'.trim().isNotEmpty) {
      return '$value';
    }
  }
  return null;
}

int? _int(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value.replaceAll(',', '').trim());
      if (parsed != null) {
        return parsed;
      }
    }
  }
  return null;
}

bool? _bool(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is bool) {
      return value;
    }
    if (value is String) {
      return value.toLowerCase() == 'true';
    }
  }
  return null;
}

DateTime? _date(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
  }
  return null;
}

DateTime? _dateTime(Map<String, dynamic> json, List<String> keys) {
  return _date(json, keys);
}
