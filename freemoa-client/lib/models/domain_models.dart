import '../core/formatters.dart';

enum UserRole {
  client,
  developer;

  String get label => switch (this) {
    UserRole.client => '의뢰자',
    UserRole.developer => '개발자',
  };
}

enum EmploymentType {
  outsourcing,
  onsite;

  String get label => switch (this) {
    EmploymentType.outsourcing => '도급',
    EmploymentType.onsite => '상주',
  };

  String get detailLabel => switch (this) {
    EmploymentType.outsourcing => '도급외주',
    EmploymentType.onsite => '상주(기간제)',
  };

  String get code => switch (this) {
    EmploymentType.outsourcing => 'OUTSOURCING',
    EmploymentType.onsite => 'ONSITE',
  };
}

enum ProjectEmploymentFilter {
  all,
  outsourcing,
  onsite;

  String get label => switch (this) {
    ProjectEmploymentFilter.all => '전체',
    ProjectEmploymentFilter.outsourcing => '도급(원격)',
    ProjectEmploymentFilter.onsite => '상주',
  };

  bool matches(EmploymentType employmentType) => switch (this) {
    ProjectEmploymentFilter.all => true,
    ProjectEmploymentFilter.outsourcing =>
      employmentType == EmploymentType.outsourcing,
    ProjectEmploymentFilter.onsite => employmentType == EmploymentType.onsite,
  };
}

enum SupportField {
  development,
  design,
  planning;

  String get label => switch (this) {
    SupportField.development => '개발',
    SupportField.design => '디자인',
    SupportField.planning => '기획',
  };

  String get code => switch (this) {
    SupportField.development => 'DEVELOPMENT',
    SupportField.design => 'DESIGN',
    SupportField.planning => 'PLANNING',
  };
}

enum BusinessType {
  individualFreelancer,
  teamFreelancer,
  soleProprietor,
  corporation;

  String get label => switch (this) {
    BusinessType.individualFreelancer => '개인 프리랜서',
    BusinessType.teamFreelancer => '팀 프리랜서',
    BusinessType.soleProprietor => '개인사업자',
    BusinessType.corporation => '법인사업자',
  };
}

enum ProjectSort {
  latest,
  deadline,
  budgetHigh,
  budgetLow;

  String get label => switch (this) {
    ProjectSort.latest => '최신 등록순',
    ProjectSort.deadline => '마감 임박순',
    ProjectSort.budgetHigh => '금액 높은순',
    ProjectSort.budgetLow => '금액 낮은순',
  };
}

enum SkillType {
  developer,
  designer,
  planner,
  etc;

  String get label => switch (this) {
    SkillType.developer => '개발자',
    SkillType.designer => '디자이너',
    SkillType.planner => '기획자',
    SkillType.etc => '기타 포지션',
  };

  String get code => switch (this) {
    SkillType.developer => 'DEVELOPER',
    SkillType.designer => 'DESIGNER',
    SkillType.planner => 'PLANNER',
    SkillType.etc => 'ETC',
  };
}

enum CareerLevel {
  junior,
  mid,
  senior;

  String get label => switch (this) {
    CareerLevel.junior => '초급',
    CareerLevel.mid => '중급',
    CareerLevel.senior => '고급',
  };

  String get shortLabel => switch (this) {
    CareerLevel.junior => '초급',
    CareerLevel.mid => '중급',
    CareerLevel.senior => '고급',
  };

  String get code => switch (this) {
    CareerLevel.junior => 'JUNIOR',
    CareerLevel.mid => 'MID',
    CareerLevel.senior => 'SENIOR',
  };
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.regionName,
  });

  final int id;
  final String email;
  final String name;
  final UserRole role;
  final String regionName;

  UserAccount copyWith({
    int? id,
    String? email,
    String? name,
    UserRole? role,
    String? regionName,
  }) {
    return UserAccount(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      regionName: regionName ?? this.regionName,
    );
  }
}

class DeveloperProfile {
  const DeveloperProfile({
    required this.userId,
    required this.profileImageUrl,
    required this.regionName,
    required this.isAvailable,
    required this.isResidentAvailable,
    required this.businessType,
    required this.businessYear,
    required this.introduction,
    required this.supportFields,
    required this.searchTags,
  });

  final int userId;
  final String profileImageUrl;
  final String regionName;
  final bool isAvailable;
  final bool isResidentAvailable;
  final BusinessType businessType;
  final int businessYear;
  final String introduction;
  final Set<SupportField> supportFields;
  final List<String> searchTags;

  DeveloperProfile copyWith({
    String? profileImageUrl,
    String? regionName,
    bool? isAvailable,
    bool? isResidentAvailable,
    BusinessType? businessType,
    int? businessYear,
    String? introduction,
    Set<SupportField>? supportFields,
    List<String>? searchTags,
  }) {
    return DeveloperProfile(
      userId: userId,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      regionName: regionName ?? this.regionName,
      isAvailable: isAvailable ?? this.isAvailable,
      isResidentAvailable: isResidentAvailable ?? this.isResidentAvailable,
      businessType: businessType ?? this.businessType,
      businessYear: businessYear ?? this.businessYear,
      introduction: introduction ?? this.introduction,
      supportFields: supportFields ?? this.supportFields,
      searchTags: searchTags ?? this.searchTags,
    );
  }
}

class Project {
  const Project({
    required this.id,
    required this.clientId,
    required this.clientMaskedName,
    required this.clientRegionName,
    required this.title,
    required this.recruitDeadline,
    required this.employmentType,
    required this.budget,
    required this.requiredTechStackTags,
    required this.progressCategory,
    required this.kickoffScheduleText,
    required this.planningStatus,
    required this.meetingRegionText,
    required this.workDescription,
    required this.fields,
    required this.applicantCount,
    required this.expectedDays,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int clientId;
  final String clientMaskedName;
  final String clientRegionName;
  final String title;
  final DateTime recruitDeadline;
  final EmploymentType employmentType;
  final int budget;
  final List<String> requiredTechStackTags;
  final String progressCategory;
  final String kickoffScheduleText;
  final String planningStatus;
  final String meetingRegionText;
  final String workDescription;
  final List<SupportField> fields;
  final int applicantCount;
  final int expectedDays;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get dDay {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final deadlineOnly = DateTime(
      recruitDeadline.year,
      recruitDeadline.month,
      recruitDeadline.day,
    );
    return deadlineOnly.difference(todayOnly).inDays;
  }

  String get dDayLabel => formatDday(recruitDeadline);
  String get deadlineLabel => '${formatDate(recruitDeadline)} $dDayLabel';
  String get formattedBudget => formatManwon(budget);
  String get fieldLabel => fields.map((field) => field.label).join(', ');
  String get techStackLabel => requiredTechStackTags.join(', ');

  Project copyWith({int? applicantCount, DateTime? updatedAt}) {
    return Project(
      id: id,
      clientId: clientId,
      clientMaskedName: clientMaskedName,
      clientRegionName: clientRegionName,
      title: title,
      recruitDeadline: recruitDeadline,
      employmentType: employmentType,
      budget: budget,
      requiredTechStackTags: requiredTechStackTags,
      progressCategory: progressCategory,
      kickoffScheduleText: kickoffScheduleText,
      planningStatus: planningStatus,
      meetingRegionText: meetingRegionText,
      workDescription: workDescription,
      fields: fields,
      applicantCount: applicantCount ?? this.applicantCount,
      expectedDays: expectedDays,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

sealed class ApplicationDetail {
  const ApplicationDetail();

  EmploymentType get employmentType;
  int get proposedAmount;
  String get amountLabel => formatManwon(proposedAmount);
}

class OnsiteApplicationDetail extends ApplicationDetail {
  const OnsiteApplicationDetail({
    required this.workDurationDays,
    required this.proposedAmount,
  });

  final int workDurationDays;
  @override
  final int proposedAmount;

  @override
  EmploymentType get employmentType => EmploymentType.onsite;
}

class OutsourcingApplicationDetail extends ApplicationDetail {
  const OutsourcingApplicationDetail({
    required this.skillType,
    required this.careerLevel,
    required this.headcount,
    required this.wagePerPerson,
    this.totalProposedAmount,
  });

  final SkillType skillType;
  final CareerLevel careerLevel;
  final int headcount;
  final int wagePerPerson;
  final int? totalProposedAmount;

  @override
  EmploymentType get employmentType => EmploymentType.outsourcing;

  @override
  int get proposedAmount => totalProposedAmount ?? headcount * wagePerPerson;
}

class ProjectApplication {
  const ProjectApplication({
    required this.id,
    required this.projectId,
    required this.developerId,
    required this.developerName,
    required this.applicationContent,
    required this.detail,
    required this.appliedAt,
    required this.updatedAt,
  });

  final int id;
  final int projectId;
  final int developerId;
  final String developerName;
  final String applicationContent;
  final ApplicationDetail detail;
  final DateTime appliedAt;
  final DateTime updatedAt;

  String get proposedAmountLabel => detail.amountLabel;

  String get workPeriodLabel => switch (detail) {
    OnsiteApplicationDetail(:final workDurationDays) => '$workDurationDays일',
    OutsourcingApplicationDetail(:final headcount) => '$headcount명',
  };

  String get contractLabel => detail.employmentType.label;
}
