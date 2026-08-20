import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import 'api_exceptions.dart';

/// 用户业务数据文档读写接口，数据持久化在后端 user_data/{userId}.json
class UserDataApi {
  UserDataApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String userId) =>
      Uri.parse('${AppConfig.apiBaseUrl}/api/v1/data/$userId');

  /// 读取该用户的完整数据文档；不存在时返回空 map
  Future<Map<String, dynamic>> fetch(String userId) async {
    try {
      final res = await _client
          .get(_uri(userId))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        if (res.body.isEmpty) return {};
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
      throw ServerException('读取数据失败：${res.body}', statusCode: res.statusCode);
    } on SocketException {
      throw NetworkException('无法连接服务器');
    } on TimeoutException {
      throw TimeoutException('读取数据超时');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('读取数据时发生未知错误：$e');
    }
  }

  /// 整份覆盖保存该用户的数据文档
  Future<void> save(String userId, Map<String, dynamic> data) async {
    try {
      final res = await _client
          .put(
            _uri(userId),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) return;
      throw ServerException('保存数据失败：${res.body}', statusCode: res.statusCode);
    } on SocketException {
      throw NetworkException('无法连接服务器');
    } on TimeoutException {
      throw TimeoutException('保存数据超时');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('保存数据时发生未知错误：$e');
    }
  }
}
