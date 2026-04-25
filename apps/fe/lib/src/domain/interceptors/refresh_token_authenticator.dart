import 'dart:async';
import 'dart:io';
import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/domain/repositories/auth_repository.dart';

final class RefreshTokenAuthenticator implements Authenticator {
  final AuthRepository _authRepository;
  Completer<String>? _completer;
  final LoggerService _logger = LoggerService(name: 'RefreshTokenAuthenticator');

  RefreshTokenAuthenticator(AuthRepository authRepository) : _authRepository = authRepository;

  @override
  Future<Request?> authenticate(Request request, Response response, [Request? originalRequest]) async {
    if (response.statusCode == HttpStatus.unauthorized) {
      // Trying to update token only 1 time
      if (request.headers['Retry-Count'] != null) {
        _logger.logError(method: 'authenticate', message: 'Retry count exceeded while refreshing token');
        return null;
      }

      try {
        final newToken = await _refreshToken();
        _logger.logInfo(method: 'authenticate', message: 'Successfully refreshed access token');
        return applyHeaders(
          request,
          {
            HttpHeaders.authorizationHeader: 'Bearer $newToken',
            // Setting the retry count to not end up in an infinite loop
            // of unsuccessful updates
            'Retry-Count': '1',
          },
        );
      } catch (e) {
        _logger.logError(method: 'authenticate', message: 'Unable to refresh token: $e');
        return null;
      }
    }
    return null;
  }

  Future<String> _refreshToken() async {
    if (_completer != null && !_completer!.isCompleted) {
      return _completer!.future;
    }

    _completer = Completer<String>();
    try {
      final token = await _authRepository.refreshAccessToken();
      _completer!.complete(token);
    } catch (error) {
      _completer!.completeError(error);
    }
    return _completer!.future;
  }

  @override
  AuthenticationCallback? get onAuthenticationFailed => null;

  @override
  AuthenticationCallback? get onAuthenticationSuccessful => null;
}
