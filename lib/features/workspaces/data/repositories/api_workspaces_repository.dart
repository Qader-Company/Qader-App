import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/workspace.dart';
import '../../domain/entities/workspace_dashboard.dart';
import '../../domain/entities/workspace_draft.dart';
import '../../domain/entities/workspace_lookup.dart';
import '../../domain/repositories/workspaces_repository.dart';

class ApiWorkspacesRepository implements WorkspacesRepository {
  const ApiWorkspacesRepository(this._api);
  final ApiConsumer _api;
  static const path = '/client/workspaces';
  static const masterDataPath = '/client/master-data';
  static const _invalid = Left<Failure, Never>(
    ServerFailure(message: 'workspace_invalid_response'),
  );

  @override
  Future<Either<Failure, List<Workspace>>> workspaces() =>
      _list(path, Workspace.fromJson);

  @override
  Future<Either<Failure, WorkspaceDashboard>> dashboard(
    String workspaceId,
  ) async {
    final data = await _get(
      '$path/${Uri.encodeComponent(workspaceId)}/dashboard',
    );
    return data.fold(
      Left.new,
      (data) => data is Map
          ? Right(WorkspaceDashboard.fromJson(Map<String, dynamic>.from(data)))
          : _invalid,
    );
  }

  @override
  Future<Either<Failure, WorkspaceOptions>> options() async {
    final data = await _get('$path/options');
    return data.fold(Left.new, (data) {
      if (data is! Map) return _invalid;
      final bands = data['size_bands'];
      final platforms = data['social_platforms'];
      // The team size is required: no form without its choices.
      if (bands is! List || platforms is! List) return _invalid;
      return Right(
        WorkspaceOptions(
          sizeBands: bands.whereType<String>().toList(),
          socialPlatforms: platforms.whereType<String>().toList(),
        ),
      );
    });
  }

  @override
  Future<Either<Failure, List<WorkspaceLookup>>> industries() =>
      _list('$masterDataPath/industries', WorkspaceLookup.fromJson);

  @override
  Future<Either<Failure, List<WorkspaceLookup>>> professionalFields() =>
      _list('$masterDataPath/professional-fields', WorkspaceLookup.fromJson);

  @override
  Future<Either<Failure, List<WorkspaceLookup>>> countries() =>
      _list('$masterDataPath/countries', WorkspaceLookup.fromJson);

  @override
  Future<Either<Failure, List<WorkspaceLookup>>> cities(int countryId) => _list(
    '$masterDataPath/cities',
    WorkspaceLookup.fromJson,
    query: {'country_id': countryId},
  );

  @override
  Future<Either<Failure, void>> create(WorkspaceDraft draft) async {
    final FormData form;
    try {
      form = await _form(draft);
    } on FileSystemException {
      return const Left(CacheFailure(message: 'workspace_file_unreadable'));
    }
    final result = await _api.post<Object?>(
      path,
      data: form,
      fromJson: (raw) => raw,
    );
    if (result.isError) return Left(result.getErrorOrThrow());
    final raw = result.getOrThrow();
    return raw is Map && raw['success'] == true ? const Right(null) : _invalid;
  }

  /// Multipart has no booleans or lists: Laravel reads `1`/`0` and indexed
  /// keys.
  Future<FormData> _form(WorkspaceDraft draft) async {
    final form = FormData();
    void add(String key, Object? value) {
      if (value != null) form.fields.add(MapEntry(key, '$value'));
    }

    add('name', draft.name);
    add('description', draft.description);
    add('is_company', draft.isCompany ? 1 : 0);
    add('cr_number', draft.crNumber);
    add('country_id', draft.countryId);
    add('city_id', draft.cityId);
    add('size_band', draft.sizeBand);
    add('website_url', draft.websiteUrl);
    for (final (i, id) in draft.industryIds.indexed) {
      add('industry_ids[$i]', id);
    }
    for (final (i, id) in draft.professionalFieldIds.indexed) {
      add('professional_field_ids[$i]', id);
    }
    for (final (i, link) in draft.socialLinks.indexed) {
      add('social_links[$i][platform]', link.platform);
      add('social_links[$i][url]', link.url);
    }
    for (final (key, file) in [
      ('logo', draft.logo),
      ('tax_card', draft.taxCard),
    ]) {
      if (file == null) continue;
      form.files.add(
        MapEntry(
          key,
          await MultipartFile.fromFile(file.path, filename: file.name),
        ),
      );
    }
    return form;
  }

  Future<Either<Failure, List<T>>> _list<T extends Object>(
    String path,
    T? Function(Object? json) parse, {
    Map<String, dynamic>? query,
  }) async {
    final data = await _get(path, query: query);
    return data.fold(
      Left.new,
      (data) => data is List
          ? Right(data.map(parse).whereType<T>().toList())
          : _invalid,
    );
  }

  /// The `data` of a successful answer.
  Future<Either<Failure, Object?>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final result = await _api.get<Object?>(
      path,
      queryParameters: query,
      fromJson: (raw) => raw,
    );
    if (result.isError) return Left(result.getErrorOrThrow());
    final raw = result.getOrThrow();
    return raw is Map && raw['success'] == true ? Right(raw['data']) : _invalid;
  }
}
