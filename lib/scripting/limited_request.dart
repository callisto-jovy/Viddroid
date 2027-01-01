import 'package:dio/dio.dart';
import 'package:viddroid/constants.dart';

/// Responses for scripts are held in memory, in contrast to videos.
const int _maxResponseBytes = 32 * 1024 * 1024;

/// A request with the app's [dio] which fails if the response is too large.
Future<Response<T>> limitedRequest<T>(String method, String url,
    {Object? body,
    Map<String, String>? headers,
    required ResponseType responseType}) {
  final CancelToken cancelToken = CancelToken();
  return dio.request<T>(url, data: body, cancelToken: cancelToken,
      onReceiveProgress: (received, _) {
    if (received > _maxResponseBytes) {
      cancelToken.cancel('The response is too large');
    }
  },
      options: Options(
          method: method, headers: headers, responseType: responseType));
}
