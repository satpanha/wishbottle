import 'package:dio/dio.dart';

import '../utils/json.dart';
import 'api_exception.dart';

class ApiClient {
  const ApiClient(this.dio);
  final Dio dio;

  Future<Json> get(String path) => _request(() => dio.get<Object?>(path));
  Future<Json> post(String path, Json body) => _request(() => dio.post<Object?>(path, data: body));

  Future<Json> _request(Future<Response<Object?>> Function() send) async {
    try {
      final response = await send();
      if (response.data is! Json) {
        throw const ApiException('The server sent an unexpected response.');
      }
      return response.data! as Json;
    } on DioException catch (error) {
      throw _apiError(error);
    }
  }

  ApiException _apiError(DioException error) {
    final body = error.response?.data;
    final detail = body is Json ? body['error'] : null;
    final message = detail is Json ? detail['message'] : null;
    final code = detail is Json ? detail['code'] : null;
    return ApiException(
      message is String ? message : 'Unable to connect. Please try again.',
      code: code is String ? code : null,
      statusCode: error.response?.statusCode,
    );
  }
}
