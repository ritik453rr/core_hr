import 'dart:convert';
import 'dart:io';
import 'package:core_hr/core/constants/app_keys.dart';
import 'package:dio/dio.dart';
import 'api_interceptor.dart';
import 'api_response_model.dart';

class ApiService {
  ApiService._() {
    dio.interceptors.add(ApiInterceptor());
  }

  static final _instance = ApiService._();

  factory ApiService() => _instance;

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppKeys.apiBaseUrl,
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    ),
  );

  ApiResponseModel _handleResponse(Response response, dynamic model) {
    final responseData = response.data;
    final statusCode = response.statusCode;
    final isSuccess = statusCode == 200 || statusCode == 201;
    final responseMsg = responseData is Map
        ? responseData["message"] ?? ""
        : "";
    if (isSuccess) {
      return ApiResponseModel(
        status: true,
        message: responseMsg,
        data: model != null ? model(jsonEncode(responseData)) : responseData,
      );
    } else {
      return ApiResponseModel(message: responseMsg);
    }
  }

  ApiResponseModel _handleDioException(DioException e) {
    final String errorMsg;
    if (e.response != null) {
      final responseData = e.response!.data;
      errorMsg = responseData is Map
          ? responseData["message"] ?? ""
          : e.message ?? "";
      return ApiResponseModel(message: errorMsg);
    } else {
      switch (e.type) {
        case DioExceptionType.connectionError:
          errorMsg = "Check internet connection";
        default:
          errorMsg = "Something went wrong";
      }
      return ApiResponseModel(message: errorMsg);
    }
  }

  Future<ApiResponseModel> postRequest({
    required String endpoint,
    Map<String, dynamic>? queryParams,
    dynamic body,
    dynamic model,
    File? file,
    String fileKey = "",
  }) async {
    try {
      if (file != null) {
        body ??= {};
        final String fileName = file.path.split('/').last;
        body[fileKey] = await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        );
        body = FormData.fromMap(body);
      }
      final response = await dio.post(
        endpoint,
        queryParameters: queryParams,
        data: body,
      );
      return _handleResponse(response, model);
    } on DioException catch (e) {
      return _handleDioException(e);
    } catch (e) {
      return ApiResponseModel(message: e.toString());
    }
  }

  Future<ApiResponseModel> getRequest({
    required String endpoint,
    Map<String, dynamic>? queryParam,
    dynamic model,
  }) async {
    try {
      final response = await dio.get(endpoint, queryParameters: queryParam);
      return _handleResponse(response, model);
    } on DioException catch (e) {
      return _handleDioException(e);
    } catch (e) {
      return ApiResponseModel(message: e.toString());
    }
  }
}
