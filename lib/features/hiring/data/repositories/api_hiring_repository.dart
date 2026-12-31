import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/hiring_follow_up.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/entities/hiring_request.dart';
import '../../domain/entities/hiring_team.dart';
import '../../domain/repositories/hiring_repository.dart';
import 'hiring_follow_up_json.dart';
import 'hiring_json.dart';
import 'hiring_team_json.dart';

/// The client hiring-requests API: the requests, their talents and what the
/// client can do to one, replacements and hired talents, the squad and
/// creating a request.
class ApiHiringRepository implements HiringRepository {
  const ApiHiringRepository(this._api);
  final ApiConsumer _api;

  static const _invalid = Left<Failure, Never>(
    ServerFailure(message: 'hiring_invalid_response'),
  );

  /// The list is short: one page holds a workspace's requests.
  static const _perPage = 100;

  static String _requests(String workspaceId) =>
      '${_workspace(workspaceId)}/hiring-requests';

  /// The squad is short: one page holds it.
  @override
  Future<Either<Failure, HiringTeam>> team(String workspaceId) async {
    final data = await _get(_team(workspaceId), query: const {'per_page': 50});
    return data.fold(Left.new, (data) {
      final team = HiringTeamJson.team(data);
      return team == null ? _invalid : Right(team);
    });
  }

  @override
  Future<Either<Failure, void>> removeFromTeam(
    String workspaceId,
    String talentId,
  ) async {
    final result = await _api.delete<Object?>(
      '${_team(workspaceId)}/${Uri.encodeComponent(talentId)}',
      fromJson: (raw) => raw,
    );
    return result.fold(
      Left.new,
      (raw) =>
          raw is Map && raw['success'] == true ? const Right(null) : _invalid,
    );
  }

  @override
  Future<Either<Failure, String?>> createRequest(
    String workspaceId,
    List<HiringDraftItem> items,
  ) async {
    final body = <Map<String, dynamic>>[];
    for (final item in items) {
      final id = int.tryParse(item.talentId);
      if (id == null) return _invalid;
      body.add({
        'talent_id': id,
        'contract_type': item.contractType,
        'interview_required': item.interview,
        'salary_amount': item.salary,
      });
    }
    final result = await _api.post<Object?>(
      _requests(workspaceId),
      data: {'items': body},
      contentType: 'application/json',
      fromJson: (raw) => raw,
    );
    return result.fold(Left.new, (raw) {
      if (raw is! Map || raw['success'] != true) return _invalid;
      // Apidog has no response example: the id is used only when present.
      final data = raw['data'];
      final id = data is Map ? data['id'] : null;
      return Right(id == null || '$id'.isEmpty ? null : '$id');
    });
  }

  @override
  Future<Either<Failure, HiringRequestList>> requests(
    String workspaceId, {
    String search = '',
    HiringRequestStatus? status,
    DateTime? from,
    DateTime? to,
  }) async {
    final text = search.trim();
    final data = await _get(
      _requests(workspaceId),
      query: {
        'per_page': _perPage,
        // The API takes up to 100 characters.
        if (text.isNotEmpty)
          'search': text.length > 100 ? text.substring(0, 100) : text,
        if (status != null) 'status': status.name,
        if (from != null) 'date_from': _day(from),
        if (to != null) 'date_to': _day(to),
      },
    );
    return data.fold(Left.new, (data) {
      final list = HiringJson.list(data);
      return list == null ? _invalid : Right(list);
    });
  }

  @override
  Future<Either<Failure, HiringRequest>> request(
    String workspaceId,
    String requestId,
  ) async {
    final data = await _get(_request(workspaceId, requestId));
    return data.fold(Left.new, (data) {
      final request = HiringJson.request(data);
      return request == null ? _invalid : Right(request);
    });
  }

  @override
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String requestId,
    String itemId,
  ) async {
    final data = await _get(_request(workspaceId, requestId));
    return data.fold(Left.new, (data) {
      final item = HiringJson.item(data, itemId);
      return item == null
          ? const Left(ServerFailure(message: 'hiring_not_found'))
          : Right(item);
    });
  }

  @override
  Future<Either<Failure, void>> hold(
    String workspaceId,
    String itemId, {
    String? reason,
  }) => _post(_item(workspaceId, itemId, 'hold'), _reason(reason));

  @override
  Future<Either<Failure, void>> resume(String workspaceId, String itemId) =>
      _post(_item(workspaceId, itemId, 'resume'), null);

  @override
  Future<Either<Failure, void>> cancel(
    String workspaceId,
    String itemId, {
    String? reason,
  }) => _post(_item(workspaceId, itemId, 'cancel'), _reason(reason));

  @override
  Future<Either<Failure, void>> decide(
    String workspaceId,
    String itemId, {
    required bool proceed,
    String? reason,
  }) => _post(_item(workspaceId, itemId, 'decision'), {
    'decision': proceed ? 'proceed' : 'reject',
    ...?_reason(reason),
  });

  @override
  Future<Either<Failure, void>> acceptInterviewTime(
    String workspaceId,
    String interviewId,
  ) => _post(_interview(workspaceId, interviewId, 'accept-schedule'), null);

  @override
  Future<Either<Failure, void>> requestNewInterviewTime(
    String workspaceId,
    String interviewId, {
    String? reason,
  }) => _post(
    _interview(workspaceId, interviewId, 'request-schedule-change'),
    _reason(reason),
  );

  @override
  Future<Either<Failure, List<ReplacementSuggestion>>> suggestedReplacements(
    String workspaceId,
    String itemId,
  ) async {
    final data = await _get(
      _item(workspaceId, itemId, 'suggested-replacements'),
    );
    return data.fold(Left.new, (data) {
      final list = HiringFollowUpJson.suggestions(data);
      return list == null ? _invalid : Right(list);
    });
  }

  @override
  Future<Either<Failure, HiredTalent?>> hiredTalent(
    String workspaceId,
    String itemId,
  ) async {
    final data = await _get(
      '${_workspace(workspaceId)}/hired-talents/${Uri.encodeComponent(itemId)}',
    );
    return data.fold(
      // 404 until the item is accepted and its request completed.
      (failure) =>
          failure.statusCode == 404 ? const Right(null) : Left(failure),
      (data) => Right(HiringFollowUpJson.hired(data)),
    );
  }

  /// `YYYY-MM-DD`, as the API reads dates.
  static String _day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String _workspace(String workspaceId) =>
      '/client/workspaces/${Uri.encodeComponent(workspaceId)}';

  static String _item(String workspaceId, String itemId, String action) =>
      '${_workspace(workspaceId)}/hiring-request-items/'
      '${Uri.encodeComponent(itemId)}/$action';

  static String _interview(String workspaceId, String id, String action) =>
      '${_workspace(workspaceId)}/hiring-interviews/'
      '${Uri.encodeComponent(id)}/$action';

  /// An empty reason is left out: the API takes it as optional.
  static Map<String, dynamic>? _reason(String? reason) {
    final text = reason?.trim() ?? '';
    return text.isEmpty ? null : {'reason': text};
  }

  Future<Either<Failure, void>> _post(
    String path,
    Map<String, dynamic>? data,
  ) async {
    final result = await _api.post<Object?>(
      path,
      data: data,
      contentType: data == null ? null : 'application/json',
      fromJson: (raw) => raw,
    );
    return result.fold(
      Left.new,
      (raw) =>
          raw is Map && raw['success'] == true ? const Right(null) : _invalid,
    );
  }

  static String _team(String workspaceId) =>
      '${_workspace(workspaceId)}/talent-selections';

  static String _request(String workspaceId, String requestId) =>
      '${_requests(workspaceId)}/${Uri.encodeComponent(requestId)}';

  Future<Either<Failure, Object?>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final result = await _api.get<Object?>(
      path,
      queryParameters: query,
      fromJson: (raw) => raw,
    );
    return result.fold(
      Left.new,
      (raw) =>
          raw is Map && raw['success'] == true ? Right(raw['data']) : _invalid,
    );
  }
}
