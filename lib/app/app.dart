import 'dart:async';

import 'package:finly/app/router/app_router.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FinalyApp extends ConsumerStatefulWidget {
  const FinalyApp({super.key});

  @override
  ConsumerState<FinalyApp> createState() => _FinalyAppState();
}

class _FinalyAppState extends ConsumerState<FinalyApp> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final sessionController = ref.read(authSessionControllerProvider);

      unawaited(sessionController.initialize());
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'FINLYY',
      routerConfig: router,
    );
  }
}
