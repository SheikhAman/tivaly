import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['User-Agent'] = 'iptv_stream_app/1.0';

    if (kDebugMode) {
      developer.log(
        '--> ${options.method.toUpperCase()} ${options.baseUrl}${options.path}',
        name: 'DioClient',
      );
      if (options.queryParameters.isNotEmpty) {
        developer.log('Query: ${options.queryParameters}', name: 'DioClient');
      }
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '<-- ${response.statusCode} ${response.requestOptions.method.toUpperCase()} ${response.requestOptions.path}',
      name: 'DioClient',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '<-- ERROR ${err.response?.statusCode} ${err.requestOptions.method.toUpperCase()} ${err.requestOptions.path}: ${err.message}',
      name: 'DioClient',
    );
    handler.next(err);
  }
}
