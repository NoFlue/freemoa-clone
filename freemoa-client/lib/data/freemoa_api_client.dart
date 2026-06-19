import 'package:dio/dio.dart';

class FreemoaApiClient {
  FreemoaApiClient(this._dio, {required this.resourceBaseUrl});

  factory FreemoaApiClient.production({
    String baseUrl = const String.fromEnvironment(
      'FREEMOA_API_BASE_URL',
      defaultValue: 'http://localhost:8080',
    ),
  }) {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return FreemoaApiClient(
      Dio(
        BaseOptions(
          baseUrl: '$normalizedBaseUrl/api',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: const {'Content-Type': 'application/json'},
        ),
      ),
      resourceBaseUrl: normalizedBaseUrl,
    );
  }

  final Dio _dio;
  final String resourceBaseUrl;

  Options get _withSession {
    return Options(extra: const {'withCredentials': true});
  }

  String resolveResourceUrl(String value, {bool bustCache = false}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final parsed = Uri.tryParse(trimmed);
    final resolved = parsed != null && parsed.hasScheme
        ? parsed
        : Uri.parse(
            resourceBaseUrl,
          ).resolve(trimmed.startsWith('/') ? trimmed : '/$trimmed');

    if (!bustCache) {
      return resolved.toString();
    }

    return resolved
        .replace(
          queryParameters: {
            ...resolved.queryParameters,
            'v': DateTime.now().millisecondsSinceEpoch.toString(),
          },
        )
        .toString();
  }

  Future<Response<dynamic>> login({
    required String email,
    required String password,
  }) {
    return _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
      options: _withSession,
    );
  }

  Future<Response<dynamic>> me() {
    return _dio.get('/auth/me', options: _withSession);
  }

  Future<Response<dynamic>> logout() {
    return _dio.post('/auth/logout', options: _withSession);
  }

  Future<Response<dynamic>> fetchProjects({
    String? type,
    String? sort,
    int page = 0,
    int size = 4,
  }) {
    final queryParameters = <String, dynamic>{'page': page, 'size': size};
    if (type != null) {
      queryParameters['type'] = type;
    }
    if (sort != null) {
      queryParameters['sort'] = sort;
    }

    return _dio.get(
      '/projects',
      queryParameters: queryParameters,
      options: _withSession,
    );
  }

  Future<Response<dynamic>> fetchProject(int projectId) {
    return _dio.get('/projects/$projectId', options: _withSession);
  }

  Future<Response<dynamic>> fetchDeveloperProfile() {
    return _dio.get('/developer/profile', options: _withSession);
  }

  Future<Response<dynamic>> updateDeveloperProfile(
    Map<String, dynamic> payload,
  ) {
    return _dio.put('/developer/profile', data: payload, options: _withSession);
  }

  Future<Response<dynamic>> uploadDeveloperProfileImage(FormData formData) {
    return _dio.post(
      '/developer/profile/image',
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
        extra: const {'withCredentials': true},
      ),
    );
  }

  Future<Response<dynamic>> createApplication({
    required int projectId,
    required Map<String, dynamic> payload,
  }) {
    return _dio.post(
      '/projects/$projectId/applications',
      data: payload,
      options: _withSession,
    );
  }

  Future<Response<dynamic>> fetchDeveloperApplications() {
    return _dio.get('/developer/applications', options: _withSession);
  }

  Future<Response<dynamic>> fetchDeveloperApplication(int applicationId) {
    return _dio.get(
      '/developer/applications/$applicationId',
      options: _withSession,
    );
  }

  Future<Response<dynamic>> createClientProject(Map<String, dynamic> payload) {
    return _dio.post('/client/projects', data: payload, options: _withSession);
  }

  Future<Response<dynamic>> fetchClientProjects() {
    return _dio.get('/client/projects', options: _withSession);
  }

  Future<Response<dynamic>> fetchClientProject(int projectId) {
    return _dio.get('/client/projects/$projectId', options: _withSession);
  }

  Future<Response<dynamic>> fetchClientProjectApplications({
    required int projectId,
    int page = 0,
  }) {
    return _dio.get(
      '/client/projects/$projectId/applications',
      queryParameters: {'page': page},
      options: _withSession,
    );
  }

  Future<Response<dynamic>> fetchClientApplication(int applicationId) {
    return _dio.get(
      '/client/projects/applications/$applicationId',
      options: _withSession,
    );
  }
}
