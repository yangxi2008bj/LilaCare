import 'package:flutter/material.dart';

import 'router/app_router.dart';

/// 应用根组件
class LilaCareApp extends StatelessWidget {
  const LilaCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LilaCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pinkAccent),
        useMaterial3: true,
      ),
      routerConfig: createAppRouter(),
    );
  }
}
