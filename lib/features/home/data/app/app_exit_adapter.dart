import 'dart:io';

import 'package:flutter/services.dart';
import 'package:idle_laboratory/features/home/domain/ports/app_exit_port.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppExitPort)
class AppExitAdapter implements AppExitPort {
  @override
  Future<void> exitApp() async {
    if (Platform.isAndroid) {
      await SystemNavigator.pop();
      return;
    }
    // Desktop + iOS simulator / macOS: terminate the process after flush.
    exit(0);
  }
}
