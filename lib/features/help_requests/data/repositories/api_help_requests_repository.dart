import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/help_request_options.dart';
import '../../domain/repositories/help_requests_repository.dart';

/// The client help-requests API: the form's choices and sending a request.
class ApiHelpRequestsRepository implements HelpRequestsRepository {
  const ApiHelpRequestsRepository(this._api);
  final ApiConsumer _api;

  static const _invalid = Left<Failure, Never>(
    ServerFailure(message: 'help_request_invalid_response'),
  );

  @override
  Future<Either<Failure, HelpRequestOptions>> options(
    String workspaceId,
  ) async {
    final result = await _api.get<Object?>(
      '${_path(workspaceId)}/options',
      fromJson: (raw) => raw,
    );
    if (result.isError) return Left(result.getErrorOrThrow());
    final raw = result.getOrThrow();
    if (raw is! Map || raw['success'] != true || raw['data'] is! Map) {
      return _invalid;
    }
    final data = raw['data'] as Map;
    final types = data['help_types'];
    final defaults = data['defaults'] is Map ? data['defaults'] as Map : {};
    return Right(
      HelpRequestOptions(
        types: [
          if (types is List)
            for (final type in types)
              if (type is Map && _text(type['value']).isNotEmpty)
                HelpType(
                  value: _text(type['value']),
                  label: _text(type['label']),
                  // "Other" is the one the client has to explain.
                  needsDetails: type['value'] == 'other',
                ),
        ],
        contact: defaults['contact_method'] == 'whatsapp'
            ? HelpContact.whatsapp
            : HelpContact.email,
        email: _text(defaults['contact_email']),
      ),
    );
  }

  @override
  Future<Either<Failure, void>> send(
    String workspaceId,
    HelpRequestDraft request,
  ) async {
    final email = request.contact == HelpContact.email;
    final details = request.details.trim();
    final result = await _api.post<Object?>(
      _path(workspaceId),
      data: {
        'help_type': request.type,
        if (details.isNotEmpty) 'description': details,
        'contact_method': request.contact.name,
        if (email)
          'contact_email': request.email.trim()
        else ...{
          'contact_phone_country_code': request.phoneCode,
          'contact_phone_number': request.phoneNumber,
        },
      },
      contentType: 'application/json',
      fromJson: (raw) => raw,
    );
    return result.fold(
      Left.new,
      (raw) =>
          raw is Map && raw['success'] == true ? const Right(null) : _invalid,
    );
  }

  static String _path(String workspaceId) =>
      '/client/workspaces/${Uri.encodeComponent(workspaceId)}/help-requests';

  static String _text(Object? value) => value?.toString() ?? '';
}
