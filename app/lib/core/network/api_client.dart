import 'package:dio/dio.dart';

import '../utils/constants.dart';
import '../utils/json.dart';
import 'api_exception.dart';

class ApiClient {
  const ApiClient(this.dio);
  final Dio dio;

  Future<Json> get(String path) => _request(() => dio.get<Object?>(path));
  Future<Json> post(String path, Json body, {Duration? receiveTimeout}) => _request(
    () => dio.post<Object?>(
      path,
      data: body,
      options: Options(receiveTimeout: receiveTimeout),
    ),
  );
  Future<Json> patch(String path, Json body) =>
      _request(() => dio.patch<Object?>(path, data: body));

  Future<List<T>> getList<T>(String path, T Function(Json) parse) => _send(() async {
    final response = await dio.get<Object?>(path);
    return parseList(response.data, parse);
  });

  Future<void> delete(String path) => _send(() async {
    await dio.delete<void>(path, data: <String, Object?>{});
  });

  Future<Json> _request(Future<Response<Object?>> Function() send) => _send(() async {
    final response = await send();
    if (response.data is! Json) {
      throw const ApiException('The server sent an unexpected response.');
    }
    return response.data! as Json;
  });

  Future<T> _send<T>(Future<T> Function() send) async {
    try {
      return await send();
    } on DioException catch (error) {
      throw _apiError(error);
    }
  }

  ApiException _apiError(DioException error) {
    final body = error.response?.data;
    final detail = body is Json ? body['error'] : null;
    final message = detail is Json ? detail['message'] : null;
    final code = detail is Json ? detail['code'] : null;
    final showServerMessage = serverMessageStatusCodes.contains(error.response?.statusCode);
    return ApiException(
      showServerMessage && message is String ? message : genericApiErrorMessage,
      code: code is String ? code : null,
      statusCode: error.response?.statusCode,
    );
  }
}
