import 'package:flutter_test/flutter_test.dart';
import 'package:web_server_project/models/domain_models.dart';
import 'package:web_server_project/state/app_state.dart';

void main() {
  group('AppState.visibleProjects', () {
    test('filters fetched projects by title and tech stack keyword', () {
      final state = _state(
        projectSearchKeyword: 'flutter',
        projects: [
          _project(
            id: 1,
            title: '관리자 페이지 구축',
            tags: const ['Spring', 'Flutter'],
          ),
          _project(id: 2, title: 'Flutter 앱 리뉴얼', tags: const ['Dart']),
          _project(id: 3, title: 'ERP 고도화', tags: const ['Java']),
        ],
      );

      expect(state.visibleProjects.map((project) => project.id), [1, 2]);
    });

    test('returns fetched projects unchanged when keyword is empty', () {
      final state = _state(
        projects: [
          _project(id: 1, title: 'A', tags: const ['Flutter']),
          _project(id: 2, title: 'B', tags: const ['Spring']),
        ],
      );

      expect(state.visibleProjects.map((project) => project.id), [1, 2]);
    });
  });
}

AppState _state({
  String projectSearchKeyword = '',
  required List<Project> projects,
}) {
  return AppState(
    currentUser: const UserAccount(
      id: 1,
      email: 'developer@test.com',
      name: '개발자',
      role: UserRole.developer,
      regionName: '서울',
    ),
    projects: projects,
    applications: const [],
    developerProfile: const DeveloperProfile(
      userId: 1,
      profileImageUrl: '',
      regionName: '서울',
      isAvailable: true,
      isResidentAvailable: false,
      businessType: BusinessType.individualFreelancer,
      businessYear: 3,
      introduction: '',
      supportFields: {SupportField.development},
      searchTags: [],
    ),
    projectSearchKeyword: projectSearchKeyword,
    employmentFilter: ProjectEmploymentFilter.all,
    selectedFields: const {},
    projectSort: ProjectSort.latest,
    projectPage: 0,
    projectSize: 4,
    projectTotalPages: 1,
    clientApplicationPageByProject: const {},
    clientApplicationHasNextByProject: const {},
    isLoading: false,
    apiMessage: null,
  );
}

Project _project({
  required int id,
  required String title,
  required List<String> tags,
}) {
  return Project(
    id: id,
    clientId: 2,
    clientMaskedName: 'client***',
    clientRegionName: '서울',
    title: title,
    recruitDeadline: DateTime(2026, 12, 31),
    employmentType: EmploymentType.outsourcing,
    budget: 1000,
    requiredTechStackTags: tags,
    progressCategory: '신규제작',
    kickoffScheduleText: '미팅 후',
    planningStatus: '기획 완료',
    meetingRegionText: '온라인',
    workDescription: '업무 내용',
    fields: const [SupportField.development],
    applicantCount: 0,
    expectedDays: 30,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );
}
