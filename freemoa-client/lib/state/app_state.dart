import 'package:dio/dio.dart';
import 'package:riverpod/riverpod.dart';

import '../data/api_mappers.dart';
import '../data/freemoa_api_client.dart';
import '../models/domain_models.dart';

final appControllerProvider = NotifierProvider<AppController, AppState>(
  AppController.new,
);

class AppState {
  const AppState({
    required this.currentUser,
    required this.projects,
    required this.applications,
    required this.developerProfile,
    required this.projectSearchKeyword,
    required this.employmentFilter,
    required this.selectedFields,
    required this.projectSort,
    required this.projectPage,
    required this.projectSize,
    required this.projectTotalPages,
    required this.clientApplicationPageByProject,
    required this.clientApplicationHasNextByProject,
    required this.isLoading,
    required this.apiMessage,
  });

  final UserAccount currentUser;
  final List<Project> projects;
  final List<ProjectApplication> applications;
  final DeveloperProfile developerProfile;
  final String projectSearchKeyword;
  final ProjectEmploymentFilter employmentFilter;
  final Set<SupportField> selectedFields;
  final ProjectSort projectSort;
  final int projectPage;
  final int projectSize;
  final int projectTotalPages;
  final Map<int, int> clientApplicationPageByProject;
  final Map<int, bool> clientApplicationHasNextByProject;
  final bool isLoading;
  final String? apiMessage;

  bool get isDeveloper => currentUser.role == UserRole.developer;
  bool get isClient => currentUser.role == UserRole.client;
  bool get hasPreviousProjectPage => projectPage > 0;
  bool get hasNextProjectPage => projectPage + 1 < projectTotalPages;

  List<Project> get visibleProjects {
    final keyword = projectSearchKeyword.trim().toLowerCase();
    if (keyword.isEmpty) {
      return projects;
    }
    return projects.where((project) {
      final title = project.title.toLowerCase();
      final techStack = project.requiredTechStackTags
          .map((tag) => tag.toLowerCase())
          .join(' ');
      return title.contains(keyword) || techStack.contains(keyword);
    }).toList();
  }

  List<Project> get requestedProjects {
    return projects
        .where((project) => project.clientId == currentUser.id)
        .toList();
  }

  List<ProjectApplication> get myApplications {
    return applications
        .where((application) => application.developerId == currentUser.id)
        .toList();
  }

  Project? projectById(int? id) {
    if (id == null) {
      return null;
    }
    for (final project in projects) {
      if (project.id == id) {
        return project;
      }
    }
    return null;
  }

  ProjectApplication? myApplicationFor(int projectId) {
    for (final application in applications) {
      if (application.projectId == projectId &&
          application.developerId == currentUser.id) {
        return application;
      }
    }
    return null;
  }

  List<ProjectApplication> applicationsFor(int projectId) {
    return applications
        .where((application) => application.projectId == projectId)
        .toList();
  }

  bool hasNextApplicationsFor(int projectId) {
    return clientApplicationHasNextByProject[projectId] ?? false;
  }

  int applicationPageFor(int projectId) {
    return clientApplicationPageByProject[projectId] ?? 0;
  }

  AppState copyWith({
    UserAccount? currentUser,
    List<Project>? projects,
    List<ProjectApplication>? applications,
    DeveloperProfile? developerProfile,
    String? projectSearchKeyword,
    ProjectEmploymentFilter? employmentFilter,
    Set<SupportField>? selectedFields,
    ProjectSort? projectSort,
    int? projectPage,
    int? projectSize,
    int? projectTotalPages,
    Map<int, int>? clientApplicationPageByProject,
    Map<int, bool>? clientApplicationHasNextByProject,
    bool? isLoading,
    String? apiMessage,
    bool clearApiMessage = false,
  }) {
    return AppState(
      currentUser: currentUser ?? this.currentUser,
      projects: projects ?? this.projects,
      applications: applications ?? this.applications,
      developerProfile: developerProfile ?? this.developerProfile,
      projectSearchKeyword: projectSearchKeyword ?? this.projectSearchKeyword,
      employmentFilter: employmentFilter ?? this.employmentFilter,
      selectedFields: selectedFields ?? this.selectedFields,
      projectSort: projectSort ?? this.projectSort,
      projectPage: projectPage ?? this.projectPage,
      projectSize: projectSize ?? this.projectSize,
      projectTotalPages: projectTotalPages ?? this.projectTotalPages,
      clientApplicationPageByProject:
          clientApplicationPageByProject ?? this.clientApplicationPageByProject,
      clientApplicationHasNextByProject:
          clientApplicationHasNextByProject ??
          this.clientApplicationHasNextByProject,
      isLoading: isLoading ?? this.isLoading,
      apiMessage: clearApiMessage ? null : apiMessage ?? this.apiMessage,
    );
  }
}

class AppController extends Notifier<AppState> {
  late final FreemoaApiClient _api = FreemoaApiClient.production();

  @override
  AppState build() {
    return _initialState();
  }

  Future<bool> login({required String email, required String password}) async {
    final requestEmail = email.trim();
    final requestPassword = password.trim();

    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.login(
        email: requestEmail,
        password: requestPassword,
      );
      final user = userFromJson(asMap(response.data));
      state = state.copyWith(
        currentUser: user,
        projects: const [],
        applications: const [],
        clientApplicationPageByProject: const {},
        clientApplicationHasNextByProject: const {},
        developerProfile: _emptyDeveloperProfile(userId: user.id),
        isLoading: false,
      );
      await refreshAfterLogin();
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
      return false;
    }
  }

  Future<void> refreshAfterLogin() async {
    await loadProjects();
    if (state.isDeveloper) {
      await loadDeveloperProfile();
      await loadDeveloperApplications();
    } else {
      await loadClientProjects();
    }
  }

  Future<void> refreshCurrentUser() async {
    try {
      final response = await _api.me();
      state = state.copyWith(
        currentUser: userFromJson(asMap(response.data)),
        clearApiMessage: true,
      );
    } catch (_) {
      // 세션이 없는 최초 진입은 조용히 유지한다.
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      await _api.logout();
    } catch (_) {
      // 서버 세션이 이미 만료되어도 프론트 상태는 초기화한다.
    }
    state = _initialState();
  }

  void setProjectSearchKeyword(String keyword) {
    state = state.copyWith(projectSearchKeyword: keyword);
  }

  void clearApiMessage() {
    state = state.copyWith(clearApiMessage: true);
  }

  Future<void> setEmploymentFilter(ProjectEmploymentFilter filter) async {
    state = state.copyWith(employmentFilter: filter, projectPage: 0);
    await loadProjects(page: 0);
  }

  Future<void> toggleProjectField(SupportField field) async {
    final next = {...state.selectedFields};
    if (next.contains(field)) {
      next.remove(field);
    } else {
      next.add(field);
    }
    state = state.copyWith(selectedFields: next);
  }

  Future<void> setProjectSort(ProjectSort sort) async {
    state = state.copyWith(projectSort: sort, projectPage: 0);
    await loadProjects(page: 0);
  }

  Future<void> loadProjects({int? page}) async {
    final targetPage = page ?? state.projectPage;
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.fetchProjects(
        type: _projectTypeParameter,
        sort: _projectSortParameter,
        page: targetPage,
        size: state.projectSize,
      );
      final projects = asMapList(response.data).map(projectFromJson).toList();
      final pageInfo = projectPageInfoFromJson(
        response.data,
        fallbackPage: targetPage,
        fallbackSize: state.projectSize,
      );
      state = state.copyWith(
        projects: projects,
        projectPage: pageInfo.page,
        projectSize: pageInfo.size,
        projectTotalPages: pageInfo.totalPages,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
    }
  }

  Future<void> setProjectPage(int page) async {
    if (page < 0 ||
        page >= state.projectTotalPages ||
        page == state.projectPage) {
      return;
    }
    await loadProjects(page: page);
  }

  Future<void> loadProject(int projectId) async {
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.fetchProject(projectId);
      final project = projectFromJson(asMap(response.data));
      state = state.copyWith(
        projects: _mergeProject(state.projects, project),
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
    }
  }

  Future<bool> createProject({
    required String title,
    required DateTime recruitDeadline,
    required EmploymentType employmentType,
    required int budget,
    required List<String> requiredTechStackTags,
    required String progressCategory,
    required String kickoffScheduleText,
    required String planningStatus,
    required String meetingRegionText,
    required String workDescription,
    required List<SupportField> fields,
    required int expectedDays,
  }) async {
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.createClientProject(
        projectCreatePayload(
          title: title,
          recruitDeadline: recruitDeadline,
          employmentType: employmentType,
          budgetManwon: budget,
          expectedDays: expectedDays,
          fields: fields,
          planningStatus: planningStatus,
          meetingRegionText: meetingRegionText,
          workDescription: workDescription,
          skills: requiredTechStackTags,
        ),
      );
      final responseBody = asMap(response.data);
      if (responseBody.isNotEmpty) {
        final project = projectFromJson(
          responseBody,
          fallbackClientId: state.isClient ? state.currentUser.id : 0,
        );
        state = state.copyWith(
          projects: _mergeProject(state.projects, project),
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
        await loadProjects();
      }
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
      return false;
    }
  }

  Future<bool> createApplication({
    required int projectId,
    required String applicationContent,
    required ApplicationDetail detail,
  }) async {
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.createApplication(
        projectId: projectId,
        payload: applicationPayload(
          applicationContent: applicationContent,
          detail: detail,
        ),
      );
      final responseBody = asMap(response.data);
      if (responseBody.isNotEmpty) {
        final application = applicationFromJson(
          responseBody,
          fallbackDeveloperId: state.currentUser.id,
          fallbackProjectId: projectId,
          fallbackEmploymentType: state.projectById(projectId)?.employmentType,
        );
        _upsertApplication(application, incrementProjectId: projectId);
      } else {
        state = state.copyWith(isLoading: false);
        await loadDeveloperApplications();
      }
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
      return false;
    }
  }

  Future<void> loadDeveloperProfile({
    bool bustProfileImageCache = false,
  }) async {
    if (!state.isDeveloper) {
      return;
    }
    try {
      final response = await _api.fetchDeveloperProfile();
      final profile = developerProfileFromJson(
        asMap(response.data),
        userId: state.currentUser.id,
        fallbackRegionName: state.currentUser.regionName,
      );
      state = state.copyWith(
        developerProfile: _withResolvedProfileImage(
          profile,
          bustCache: bustProfileImageCache,
        ),
        clearApiMessage: true,
      );
    } catch (error) {
      state = state.copyWith(apiMessage: apiErrorMessage(error));
    }
  }

  Future<bool> updateDeveloperProfile(DeveloperProfile profile) async {
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.updateDeveloperProfile(
        developerProfilePayload(profile, name: state.currentUser.name),
      );
      final responseProfile = asMap(response.data).isEmpty
          ? profile
          : developerProfileFromJson(
              asMap(response.data),
              userId: state.currentUser.id,
              fallbackRegionName: state.currentUser.regionName,
            );
      state = state.copyWith(
        developerProfile: _withResolvedProfileImage(responseProfile),
        isLoading: false,
      );
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
      return false;
    }
  }

  Future<bool> uploadDeveloperProfileImage({
    required List<int> bytes,
    required String filename,
  }) async {
    if (!state.isDeveloper) {
      return false;
    }

    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: filename),
      });
      await _api.uploadDeveloperProfileImage(formData);
      state = state.copyWith(isLoading: false);
      await loadDeveloperProfile(bustProfileImageCache: true);
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
      return false;
    }
  }

  Future<void> loadDeveloperApplications() async {
    if (!state.isDeveloper) {
      return;
    }
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.fetchDeveloperApplications();
      final rows = asMapList(response.data);
      final applications = <ProjectApplication>[];
      final projects = <Project>[];
      for (final row in rows) {
        final project = projectFromJson(row);
        final projectFallbackId = project.id == 0 ? null : project.id;
        if (project.id != 0 && _hasProjectPayload(row)) {
          projects.add(project);
        }
        applications.add(
          applicationFromJson(
            row,
            fallbackDeveloperId: state.currentUser.id,
            fallbackProjectId: projectFallbackId ?? 0,
            fallbackEmploymentType: project.id == 0
                ? null
                : project.employmentType,
          ),
        );
      }
      state = state.copyWith(
        applications: _mergeApplications(state.applications, applications),
        projects: _mergeProjects(state.projects, projects),
        isLoading: false,
      );
      await _loadMissingApplicationProjects(applications);
      await _loadMissingDeveloperApplicationDetails(applications);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
    }
  }

  Future<void> loadClientProjects() async {
    if (!state.isClient) {
      return;
    }
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.fetchClientProjects();
      final projects = asMapList(response.data)
          .map(
            (json) =>
                projectFromJson(json, fallbackClientId: state.currentUser.id),
          )
          .toList();
      state = state.copyWith(
        projects: _mergeProjects(state.projects, projects),
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
    }
  }

  Future<void> loadClientProjectApplications(
    int projectId, {
    bool append = false,
  }) async {
    if (!state.isClient) {
      return;
    }

    final nextPage = append ? state.applicationPageFor(projectId) + 1 : 0;
    state = state.copyWith(isLoading: true, clearApiMessage: true);
    try {
      final response = await _api.fetchClientProjectApplications(
        projectId: projectId,
        page: nextPage,
      );
      final responseBody = asMap(response.data);
      final rows = asMapList(response.data);
      final project = state.projectById(projectId);
      final applications = rows
          .map(
            (row) => applicationFromJson(
              row,
              fallbackProjectId: projectId,
              fallbackEmploymentType: project?.employmentType,
            ),
          )
          .toList();
      final responsePage =
          _intValue(
            _nestedValue(responseBody, const [
              'page',
              'number',
              'currentPage',
              'pageNumber',
            ]),
          ) ??
          nextPage;
      final hasNext =
          _boolValue(
            _nestedValue(responseBody, const ['hasNext', 'has_next']),
          ) ??
          false;

      final currentApplications = append
          ? state.applications
          : state.applications
                .where((application) => application.projectId != projectId)
                .toList();

      state = state.copyWith(
        applications: _mergeApplications(currentApplications, applications),
        clientApplicationPageByProject: {
          ...state.clientApplicationPageByProject,
          projectId: responsePage,
        },
        clientApplicationHasNextByProject: {
          ...state.clientApplicationHasNextByProject,
          projectId: hasNext,
        },
        isLoading: false,
      );
      await _loadMissingClientApplicationDetails(applications);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        apiMessage: apiErrorMessage(error),
      );
    }
  }

  Future<void> loadMoreClientProjectApplications(int projectId) async {
    if (!state.hasNextApplicationsFor(projectId)) {
      return;
    }
    await loadClientProjectApplications(projectId, append: true);
  }

  Future<void> loadClientApplication(int applicationId) async {
    if (!state.isClient) {
      return;
    }
    try {
      final existing = _applicationById(state.applications, applicationId);
      final project = state.projectById(existing?.projectId);
      final response = await _api.fetchClientApplication(applicationId);
      final application = applicationFromJson(
        asMap(response.data),
        fallbackProjectId: existing?.projectId ?? 0,
        fallbackEmploymentType: project?.employmentType,
      );
      state = state.copyWith(
        applications: _mergeApplications(state.applications, [application]),
        clearApiMessage: true,
      );
    } catch (error) {
      state = state.copyWith(apiMessage: apiErrorMessage(error));
    }
  }

  Future<void> loadDeveloperApplication(int applicationId) async {
    if (!state.isDeveloper) {
      return;
    }
    try {
      final existing = _applicationById(state.applications, applicationId);
      final project = state.projectById(existing?.projectId);
      final response = await _api.fetchDeveloperApplication(applicationId);
      final application = applicationFromJson(
        asMap(response.data),
        fallbackDeveloperId: state.currentUser.id,
        fallbackProjectId: existing?.projectId ?? 0,
        fallbackEmploymentType: project?.employmentType,
      );
      state = state.copyWith(
        applications: _mergeApplications(state.applications, [application]),
        clearApiMessage: true,
      );
    } catch (error) {
      state = state.copyWith(apiMessage: apiErrorMessage(error));
    }
  }

  String? get _projectTypeParameter {
    return switch (state.employmentFilter) {
      ProjectEmploymentFilter.all => null,
      ProjectEmploymentFilter.outsourcing => EmploymentType.outsourcing.code,
      ProjectEmploymentFilter.onsite => EmploymentType.onsite.code,
    };
  }

  String? get _projectSortParameter {
    return switch (state.projectSort) {
      ProjectSort.deadline => 'deadline',
      ProjectSort.budgetHigh => 'budgethigh',
      ProjectSort.budgetLow => 'budgetlow',
      ProjectSort.latest => 'lastest',
    };
  }

  DeveloperProfile _withResolvedProfileImage(
    DeveloperProfile profile, {
    bool bustCache = false,
  }) {
    final resolvedUrl = _api.resolveResourceUrl(
      profile.profileImageUrl,
      bustCache: bustCache,
    );
    if (resolvedUrl == profile.profileImageUrl) {
      return profile;
    }
    return profile.copyWith(profileImageUrl: resolvedUrl);
  }

  void _upsertApplication(
    ProjectApplication application, {
    required int incrementProjectId,
    String? apiMessage,
  }) {
    final existingIndex = state.applications.indexWhere(
      (item) =>
          item.projectId == application.projectId &&
          item.developerId == application.developerId,
    );
    final applications = [...state.applications];
    if (existingIndex >= 0) {
      applications[existingIndex] = _mergeApplicationData(
        applications[existingIndex],
        application,
      );
    } else {
      applications.add(application);
    }
    final projects = state.projects.map((project) {
      if (project.id != incrementProjectId || existingIndex >= 0) {
        return project;
      }
      return project.copyWith(
        applicantCount: project.applicantCount + 1,
        updatedAt: DateTime.now(),
      );
    }).toList();

    state = state.copyWith(
      applications: applications,
      projects: projects,
      isLoading: false,
      apiMessage: apiMessage,
    );
  }

  Future<void> _loadMissingApplicationProjects(
    List<ProjectApplication> applications,
  ) async {
    final knownProjectIds = state.projects.map((project) => project.id).toSet();
    final missingProjectIds = applications
        .map((application) => application.projectId)
        .where(
          (projectId) => projectId != 0 && !knownProjectIds.contains(projectId),
        )
        .toSet();

    for (final projectId in missingProjectIds) {
      await loadProject(projectId);
    }
  }

  Future<void> _loadMissingDeveloperApplicationDetails(
    List<ProjectApplication> applications,
  ) async {
    for (final application in applications) {
      if (application.id == 0 || _hasApplicationAmount(application)) {
        continue;
      }
      await loadDeveloperApplication(application.id);
    }
  }

  Future<void> _loadMissingClientApplicationDetails(
    List<ProjectApplication> applications,
  ) async {
    for (final application in applications) {
      if (application.id == 0 || _hasApplicationAmount(application)) {
        continue;
      }
      await loadClientApplication(application.id);
    }
  }
}

AppState _initialState() {
  return AppState(
    currentUser: const UserAccount(
      id: 0,
      email: '',
      name: '',
      role: UserRole.client,
      regionName: '',
    ),
    projects: const [],
    applications: const [],
    developerProfile: _emptyDeveloperProfile(),
    projectSearchKeyword: '',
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

int? _intValue(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value.trim());
  }
  return null;
}

bool? _boolValue(Object? value) {
  if (value is bool) {
    return value;
  }
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true') {
      return true;
    }
    if (normalized == 'false') {
      return false;
    }
  }
  return null;
}

Object? _nestedValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json.containsKey(key)) {
      return json[key];
    }
  }
  for (final key in const ['data', 'result', 'page']) {
    final nested = asMap(json[key]);
    if (nested.isEmpty) {
      continue;
    }
    final value = _nestedValue(nested, keys);
    if (value != null) {
      return value;
    }
  }
  return null;
}

ProjectApplication? _applicationById(
  List<ProjectApplication> applications,
  int applicationId,
) {
  for (final application in applications) {
    if (application.id == applicationId) {
      return application;
    }
  }
  return null;
}

bool _hasProjectPayload(Map<String, dynamic> json) {
  if (asMap(json['project']).isNotEmpty) {
    return true;
  }
  for (final key in const [
    'title',
    'projectTitle',
    'project_title',
    'recruitDeadline',
    'recruit_deadline',
    'employmentType',
    'employment_type',
    'workDescription',
    'work_description',
  ]) {
    if (json.containsKey(key) && json[key] != null) {
      return true;
    }
  }
  return false;
}

DeveloperProfile _emptyDeveloperProfile({int userId = 0}) {
  return DeveloperProfile(
    userId: userId,
    profileImageUrl: '',
    regionName: '',
    isAvailable: false,
    isResidentAvailable: false,
    businessType: BusinessType.individualFreelancer,
    businessYear: 0,
    introduction: '',
    supportFields: const {},
    searchTags: const [],
  );
}

List<Project> _mergeProject(List<Project> projects, Project project) {
  final index = projects.indexWhere((item) => item.id == project.id);
  if (index < 0) {
    return [project, ...projects];
  }
  final next = [...projects];
  next[index] = _mergeProjectData(next[index], project);
  return next;
}

List<Project> _mergeProjects(List<Project> current, List<Project> incoming) {
  var next = [...current];
  for (final project in incoming) {
    next = _mergeProject(next, project);
  }
  return next;
}

List<ProjectApplication> _mergeApplications(
  List<ProjectApplication> current,
  List<ProjectApplication> incoming,
) {
  final next = [...current];
  for (final application in incoming) {
    final index = next.indexWhere((item) {
      if (application.id != 0 && item.id == application.id) {
        return true;
      }
      return application.id == 0 &&
          item.projectId == application.projectId &&
          item.developerId == application.developerId;
    });
    if (index < 0) {
      next.add(application);
    } else {
      next[index] = _mergeApplicationData(next[index], application);
    }
  }
  return next;
}

Project _mergeProjectData(Project current, Project incoming) {
  return Project(
    id: incoming.id != 0 ? incoming.id : current.id,
    clientId: incoming.clientId != 0 ? incoming.clientId : current.clientId,
    clientMaskedName: _preferText(
      incoming.clientMaskedName,
      current.clientMaskedName,
      fallback: 'client***',
    ),
    clientRegionName: _preferText(
      incoming.clientRegionName,
      current.clientRegionName,
    ),
    title: _preferText(incoming.title, current.title, fallback: '제목 없음'),
    recruitDeadline: incoming.recruitDeadline,
    employmentType: incoming.employmentType,
    budget: incoming.budget != 0 ? incoming.budget : current.budget,
    requiredTechStackTags:
        _hasMeaningfulTechTags(incoming.requiredTechStackTags)
        ? incoming.requiredTechStackTags
        : current.requiredTechStackTags,
    progressCategory: _preferText(
      incoming.progressCategory,
      current.progressCategory,
      fallback: '신규제작',
    ),
    kickoffScheduleText: _preferText(
      incoming.kickoffScheduleText,
      current.kickoffScheduleText,
      fallback: '미팅 후',
    ),
    planningStatus: _preferText(
      incoming.planningStatus,
      current.planningStatus,
      fallback: '기획 상태 미입력',
    ),
    meetingRegionText: _preferText(
      incoming.meetingRegionText,
      current.meetingRegionText,
      fallback: '온라인',
    ),
    workDescription: _preferText(
      incoming.workDescription,
      current.workDescription,
    ),
    fields: _hasMeaningfulFields(incoming.fields, current.fields)
        ? incoming.fields
        : current.fields,
    applicantCount: incoming.applicantCount != 0
        ? incoming.applicantCount
        : current.applicantCount,
    expectedDays: incoming.expectedDays != 0
        ? incoming.expectedDays
        : current.expectedDays,
    createdAt: incoming.createdAt,
    updatedAt: incoming.updatedAt,
  );
}

ProjectApplication _mergeApplicationData(
  ProjectApplication current,
  ProjectApplication incoming,
) {
  return ProjectApplication(
    id: incoming.id != 0 ? incoming.id : current.id,
    projectId: incoming.projectId != 0 ? incoming.projectId : current.projectId,
    developerId: incoming.developerId != 0
        ? incoming.developerId
        : current.developerId,
    developerName: _preferText(
      incoming.developerName,
      current.developerName,
      fallback: '지원자',
    ),
    applicationContent: _preferText(
      incoming.applicationContent,
      current.applicationContent,
    ),
    detail: _mergeApplicationDetail(current.detail, incoming.detail),
    appliedAt: incoming.appliedAt,
    updatedAt: incoming.updatedAt,
  );
}

ApplicationDetail _mergeApplicationDetail(
  ApplicationDetail current,
  ApplicationDetail incoming,
) {
  if (current is OnsiteApplicationDetail &&
      incoming is OnsiteApplicationDetail) {
    return OnsiteApplicationDetail(
      workDurationDays: incoming.workDurationDays != 0
          ? incoming.workDurationDays
          : current.workDurationDays,
      proposedAmount: incoming.proposedAmount != 0
          ? incoming.proposedAmount
          : current.proposedAmount,
    );
  }

  if (current is OutsourcingApplicationDetail &&
      incoming is OutsourcingApplicationDetail) {
    return OutsourcingApplicationDetail(
      skillType: incoming.skillType,
      careerLevel: incoming.careerLevel,
      headcount: incoming.headcount != 1
          ? incoming.headcount
          : current.headcount,
      wagePerPerson: incoming.wagePerPerson != 0
          ? incoming.wagePerPerson
          : current.wagePerPerson,
      totalProposedAmount:
          incoming.totalProposedAmount ?? current.totalProposedAmount,
    );
  }

  return _hasMeaningfulApplicationDetail(incoming) ? incoming : current;
}

String _preferText(String incoming, String current, {String fallback = ''}) {
  final normalized = incoming.trim();
  if (normalized.isNotEmpty && normalized != fallback) {
    return incoming;
  }
  return current;
}

bool _hasMeaningfulTechTags(List<String> tags) {
  return tags.any((tag) {
    final normalized = tag.trim();
    return normalized.isNotEmpty && normalized != '기술 협의';
  });
}

bool _hasMeaningfulFields(
  List<SupportField> incoming,
  List<SupportField> current,
) {
  if (incoming.isEmpty) {
    return false;
  }
  if (incoming.length == 1 &&
      incoming.first == SupportField.development &&
      current.length > 1) {
    return false;
  }
  return true;
}

bool _hasMeaningfulApplicationDetail(ApplicationDetail detail) {
  return switch (detail) {
    OnsiteApplicationDetail(:final workDurationDays, :final proposedAmount) =>
      workDurationDays > 0 || proposedAmount > 0,
    OutsourcingApplicationDetail(
      :final skillType,
      :final careerLevel,
      :final headcount,
      :final wagePerPerson,
    ) =>
      detail.proposedAmount > 0 ||
          wagePerPerson > 0 ||
          headcount != 1 ||
          skillType != SkillType.developer ||
          careerLevel != CareerLevel.junior,
  };
}

bool _hasApplicationAmount(ProjectApplication application) {
  return application.detail.proposedAmount > 0;
}
