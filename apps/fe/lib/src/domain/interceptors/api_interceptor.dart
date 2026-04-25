import 'dart:async';
import 'dart:io';

import 'package:chopper/chopper.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/repositories/auth_repository.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/localizations/app_localisation_singleton.dart';
import 'package:trendo/src/navigation/router_config.dart';
import 'package:trendo/src/navigation/router_links.dart';

final class ApiInterceptor implements Interceptor {
  final AuthRepository _authRepository;
  final AuthCubit _authCubit;

  ApiInterceptor(AuthRepository authRepository, AuthCubit authCubit)
      : _authRepository = authRepository,
        _authCubit = authCubit;

  @override
  Future<Response<BodyType>> intercept<BodyType>(Chain<BodyType> chain) async {
    final ApiClientTagEntity tag = chain.request.tag as ApiClientTagEntity;
    final String? token = await _authRepository.getAccessToken(tokenType: tag.tokenType);
    final Map<String, String> headers = {HttpHeaders.authorizationHeader: 'Bearer $token', HttpHeaders.contentTypeHeader: 'application/json'};
    final request = applyHeaders(chain.request, headers, override: false);
    final response = await chain.proceed(request);

    // log('url ${request.url}\n request.body ${request.body}\n response.statusCode ${response.statusCode}\n response.bodyString ${response.bodyString}');
    if (response.error != null) {
      if (tag.errorHandling == ApiClientErrorHandling.interceptor) {
        final CustomHttpException exception;
        if (response.statusCode == HttpStatus.unauthorized) {
          exception = CustomHttpException(AppLocalisationSingleton.l10n?.yourSessionIsExpired);
          _authCubit.appAuthStatus = AuthStatus.unauthenticated;
          AppRouterConfig.goRouter.goNamed(AppRouterLinks.welcome.name);
        } else {
          exception = CustomHttpException(response.error);
        }
        OverlayService.dismissToastNotifications();
        _ToastDebouncer.showDebouncedToast(
          message: exception.details,
          type: ToastificationType.error,
        );
        throw exception;
      }
    }
    return response;
  }
}

final class _ToastDebouncer {
  static Timer? _debounceTimer;
  static String? _lastMessage;
  static ToastificationType? _lastType;

  static void showDebouncedToast({
    required String message,
    required ToastificationType type,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    _lastMessage = message;
    _lastType = type;

    _debounceTimer?.cancel();

    _debounceTimer = Timer(duration, () {
      OverlayService.showToastNotification(
        message: _lastMessage!,
        type: _lastType ?? ToastificationType.error,
      );
      _lastMessage = null;
      _lastType = null;
    });
  }
}
