import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;
  final bool isSessionExpired;
  final bool isUpdateRequired;

  ApiException({
    required this.message,
    this.statusCode,
    this.details,
    this.isSessionExpired = false,
    this.isUpdateRequired = false,
  });

  factory ApiException.fromDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        message: 'Connection timed out. Server temporarily unreachable.',
        statusCode: 408,
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'No Internet Connection. Operations will continue offline.',
        statusCode: 0,
      );
    }

    final response = error.response;
    if (response != null) {
      final statusCode = response.statusCode;
      final data = response.data;
      String serverMsg = '';

      if (data is Map) {
        if (data['message'] != null) {
          serverMsg = data['message'].toString();
        } else if (data['msg'] != null) {
          serverMsg = data['msg'].toString();
        } else if (data['error_description'] != null) {
          serverMsg = data['error_description'].toString();
        } else if (data['error'] != null) {
          serverMsg = data['error'].toString();
        }
      }

      // 400 Bad Request
      if (statusCode == 400) {
        return ApiException(
          message: serverMsg.isNotEmpty ? serverMsg : 'Invalid request or credentials.',
          statusCode: 400,
        );
      }

      // 401 Unauthorized / Session Expired
      if (statusCode == 401) {
        return ApiException(
          message: 'Session Expired. This device has been signed out.',
          statusCode: 401,
          isSessionExpired: true,
        );
      }

      // 426 Upgrade Required / Version Mismatch
      if (statusCode == 426 || serverMsg.contains('Update Required') || serverMsg.contains('incompatible')) {
        return ApiException(
          message: 'Application Update Required. Please update the app to proceed.',
          statusCode: 426,
          isUpdateRequired: true,
        );
      }

      // 403 Forbidden / Device Invalidation
      if (statusCode == 403) {
        return ApiException(
          message: serverMsg.isNotEmpty ? serverMsg : 'Access denied for this device.',
          statusCode: 403,
        );
      }

      // 404 Not Found
      if (statusCode == 404) {
        return ApiException(
          message: serverMsg.isNotEmpty ? serverMsg : 'Requested resource not found.',
          statusCode: 404,
        );
      }

      // 500+ Server Errors
      if (statusCode != null && statusCode >= 500) {
        return ApiException(
          message: 'Server Temporarily Unavailable. Please retry later.',
          statusCode: statusCode,
        );
      }

      return ApiException(
        message: serverMsg.isNotEmpty ? serverMsg : 'Server returned an error (Code: ${response.statusCode}).',
        statusCode: response.statusCode,
        details: response.data,
      );
    }

    return ApiException(
      message: 'Network request failed. Please check your internet connection.',
      statusCode: null,
    );
  }

  @override
  String toString() => message;
}
