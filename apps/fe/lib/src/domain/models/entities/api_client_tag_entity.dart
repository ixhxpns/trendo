import 'package:trendo/src/enums/api_client_tag_enum.dart';

class ApiClientTagEntity {
  final ApiClientErrorHandling errorHandling;
  final ApiClientTokenType tokenType;

  const ApiClientTagEntity({
    this.errorHandling = ApiClientErrorHandling.interceptor,
    this.tokenType = ApiClientTokenType.auto,
  });
}
