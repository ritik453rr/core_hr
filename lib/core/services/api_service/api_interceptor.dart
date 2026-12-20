import 'package:core_hr/core/storage/app_storage.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class ApiInterceptor extends Interceptor {
  final Logger logger = Logger(printer: PrettyPrinter(methodCount: 0));

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final String authToken = AppStorage.getAuthToken();

    if (authToken.isNotEmpty) {
      options.headers["Authorization"] = "Bearer $authToken";
    }

    logger.i(
      "Request"
      "\nMethod:${options.method}"
      "\nUrl:${options.uri}"
      "\nHeaders:${options.headers}"
      "\nParams:${options.queryParameters}"
      "\nBody:${options.data}",
    );

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    logger.i(
      "Response"
      "\nStatus Code:${response.statusCode}"
      "\nUrl:${response.requestOptions.uri}"
      "\nResponse Data:${response.data}",
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger.e(
      "Error"
      "\nStatus Code:${err.response?.statusCode}"
      "\nUrl:${err.requestOptions.uri}"
      "\nError Data:${err.response?.data}",
    );
    handler.next(err);
  }
}