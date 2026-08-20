import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import 'api_exceptions.dart';

/// 认证成功后的用户信息
class AuthUser {
  final String userId;
  final String username;

  AuthUser({required this.userId, required this.username});

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
        userId: j['user_id'] as String,
        username: j['username'] as String,
      );
}

/// 后端返回的业务级认证错误（用户名已存在、密码错误等）
class AuthException extends ApiException {
  /// 业务错误码，如 username_taken / user_not_found / wrong_password 等
  final String code;

  AuthException(this.code, super.message, {super.statusCode});
}

/// 账号注册 / 登录接口，账号数据持久化在后端 users.json
class AuthApi {
  AuthApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<AuthUser> register(String username, String password) =>
      _post('/api/v1/auth/register', username, password);

  Future<AuthUser> login(String username, String password) =>
      _post('/api/v1/auth/login', username, password);

  Future<AuthUser> _post(String path, String username, String password) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    try {
      final res = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> json =
          res.body.isNotEmpty ? jsonDecode(res.body) as Map<String, dynamic> : {};

      if (res.statusCode == 200) {
        return AuthUser.fromJson(json);
      }

      // FastAPI 的错误体统一放在 detail 字段
      final detail = json['detail'];
      if (detail is Map<String, dynamic>) {
        throw AuthException(
          detail['code'] as String? ?? 'unknown',
          detail['message'] as String? ?? '操作失败',
          statusCode: res.statusCode,
        );
      }
      throw ServerException('服务器返回错误：${res.body}', statusCode: res.statusCode);
    } on SocketException {
      throw NetworkException('无法连接服务器，请确认后端已启动且网络正常');
    } on TimeoutException {
      throw TimeoutException('请求超时，请稍后重试');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('认证时发生未知错误：$e');
    }
  }
}
