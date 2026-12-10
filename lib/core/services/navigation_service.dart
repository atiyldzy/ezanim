import 'package:flutter/material.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static BuildContext? get currentContext => navigatorKey.currentContext;

  static Future<T?>? push<T>(Widget page) {
    if (navigatorKey.currentState != null) {
      return navigatorKey.currentState!.push<T>(
        MaterialPageRoute(builder: (_) => page),
      );
    }
    return null;
  }

  static void pop<T>([T? result]) {
    if (navigatorKey.currentState != null && navigatorKey.currentState!.canPop()) {
      navigatorKey.currentState!.pop<T>(result);
    }
  }
}
