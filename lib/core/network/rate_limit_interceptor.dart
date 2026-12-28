import 'package:dio/dio.dart';
import '../exceptions/app_exceptions.dart';
import '../logger/app_logger.dart';

class RateLimitInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final remaining = response.headers.value('x-ratelimit-remaining');

    if (remaining != null) {
      final remainingCount = int.tryParse(remaining) ?? -1;
      if (remainingCount == 0) {
        // Don't fail an otherwise valid response; just warn that quota is exhausted.
        AppLogger.info('GitHub API rate limit exhausted (0 remaining).', tag: 'RateLimit');
      }
    }

    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 403) {
      final remaining = err.response?.headers.value('x-ratelimit-remaining');
      if (remaining == '0') {
        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            error: RateLimitException('Rate limit exceeded with 403 status.'),
          ),
        );
      }
    }
    return handler.next(err);
  }
}
