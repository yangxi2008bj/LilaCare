import 'dart:io';

import 'package:flutter/foundation.dart';

/// API 与运行环境配置。真机调试时请改为电脑局域网 IP。
class AppConfig {
  AppConfig._();

  /// 后端基地址（无尾部斜杠）
  static String get apiBaseUrl {
    if (kIsWeb) {
      return const String.fromEnvironment(
        'API_BASE',
        defaultValue: 'http://localhost:8000',
      );
    }
    if (Platform.isAndroid) {
      return const String.fromEnvironment(
        'API_BASE',
        defaultValue: 'http://10.0.2.2:8000',
      );
    }
    return const String.fromEnvironment(
      'API_BASE',
      defaultValue: 'http://localhost:8000',
    );
  }
}
