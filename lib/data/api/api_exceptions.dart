class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() {
    return 'ApiException: $message (Status Code: $statusCode)';
  }
}

/// 当设备没有网络连接时抛出
class NetworkException extends ApiException {
  NetworkException(super.message);
}

/// 当服务器返回非 200 的状态码时抛出
class ServerException extends ApiException {
  ServerException(super.message, {required super.statusCode});
}

/// 当请求超时时抛出
class TimeoutException extends ApiException {
  TimeoutException(super.message) : super(statusCode: 408);
}
