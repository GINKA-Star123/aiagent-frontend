import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_client/api/api_client.dart';
import 'package:flutter_client/identity/user_identity.dart';

void main() {
  test('classifies unreachable servers separately from credential errors', () {
    final request = RequestOptions(path: '/auth/login');

    final connectionError = DioException(
      requestOptions: request,
      type: DioExceptionType.connectionError,
    );
    expect(ApiClient.isConnectionFailure(connectionError), isTrue);
    expect(ApiClient.isNetworkFailure(connectionError), isTrue);

    final serverError = DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response<void>(requestOptions: request, statusCode: 503),
    );
    expect(ApiClient.isConnectionFailure(serverError), isTrue);

    final credentialError = DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response<void>(requestOptions: request, statusCode: 401),
    );
    expect(ApiClient.isConnectionFailure(credentialError), isFalse);
    expect(ApiClient.isAuthFailure(credentialError), isTrue);
  });

  test('local guest identity is not an authenticated server identity', () {
    final identity = UserIdentity.localGuest(deviceId: 'device-test');
    expect(identity.isLocalGuest, isTrue);
    expect(identity.isAuthenticated, isFalse);
    expect(identity.accessToken, isEmpty);
    expect(identity.userId, startsWith('local-'));

    final restored = UserIdentity.fromJson(identity.toJson());
    expect(restored.isLocalGuest, isTrue);
    expect(restored.userId, identity.userId);
  });
}
